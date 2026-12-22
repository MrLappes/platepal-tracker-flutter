import json
import os
import re
import unittest

import showcase_page
from base import ShowcaseTestCase, public_post

INDEX = ('<!doctype html><html><head><title>PlatePal</title><meta name="description" content="old">'
         '<meta property="og:title" content="old"></head><body><div id="app"></div></body></html>')
SITE = "https://plate-pal.de"
COOK = "\U0001F468\u200D\U0001F373"            # man cook, a ZWJ sequence of three code points
FLAG = "\U0001F1E9\U0001F1EA"                  # regional indicators D and E


def description_of(html: str) -> str:
    import html as html_lib
    return html_lib.unescape(re.search(r'property="og:description" content="([^"]*)"', html).group(1))


class InjectHeadTests(unittest.TestCase):
    def head(self, **over):
        return showcase_page.inject_head(INDEX, public_post(**over), SITE)

    def test_tags(self):
        html = self.head()
        for needle in ('<title>Linsen-Dal mit Reis \u2013 PlatePal</title>',
                       'property="og:type" content="article"',
                       'property="og:url" content="https://plate-pal.de/recipes/p/abcdefghijkl"',
                       '<link rel="canonical" href="https://plate-pal.de/recipes/p/abcdefghijkl">',
                       'name="twitter:card" content="summary_large_image"', "/v1/media/",
                       '"@type":"Recipe"'):
            self.assertIn(needle, html)
        self.assertEqual(html.count("<title>"), 1)
        self.assertNotIn('content="old"', html)
        self.assertIn('<div id="app"></div>', html)

    def test_description_is_cut_to_200(self):
        description = description_of(self.head(caption="word " * 100))
        self.assertLessEqual(len(description), 200)
        self.assertTrue(description.endswith("\u2026"))

    def test_hostile_title_cannot_leave_its_tag(self):
        html = self.head(title='</title><script>alert(1)</script>', caption='"><img src=x onerror=1>')
        self.assertNotIn("<script>alert", html)
        self.assertNotIn('"><img', html)

    def test_quotes_and_script_in_every_attribute(self):
        title = '"><script>alert(1)</script> it\'s'
        html = self.head(title=title, caption="\"><script>x</script> it's")
        self.assertNotIn("<script>alert", html)
        self.assertNotIn("<script>x", html)
        self.assertEqual(html.count("<script"), 1)       # only the JSON-LD block
        self.assertNotIn("\"><script", html)
        self.assertIn("it&#x27;s", html)
        for match in re.findall(r'content="([^"]*)"', html):
            self.assertNotIn("<", match)

    def test_json_ld_escapes_script_end(self):
        html = self.head(title="</script><script>x")
        block = html.split('<script type="application/ld+json">')[1].split("</script>")[0]
        self.assertNotIn("<", block)
        self.assertEqual(json.loads(block)["name"], "</script><script>x")

    def test_json_ld_escapes_line_separators(self):
        html = self.head(title="a\u2028b\u2029c")
        block = html.split('<script type="application/ld+json">')[1].split("</script>")[0]
        self.assertNotIn("\u2028", block)
        self.assertNotIn("\u2029", block)
        self.assertEqual(json.loads(block)["name"], "a\u2028b\u2029c")

    def test_head_survives_emoji_and_quotes(self):       # Review Focus 4
        html = self.head(title='Mamas "K\u00e4se" & Brot \U0001F9C0', caption="\U0001F9C0" * 300)
        self.assertIn("Mamas &quot;K\u00e4se&quot; &amp; Brot \U0001F9C0", html)
        description = description_of(html)
        self.assertLessEqual(len(description), 200)
        description.encode("utf-8")

    def test_cut_never_splits_a_grapheme(self):
        for unit in (COOK, FLAG, "e\u0301", "\U0001F44D\U0001F3FD", "1\uFE0F\u20E3"):
            for pad in range(0, 4):
                text = "a" * pad + unit * 300
                cut = showcase_page.cut_text(text, 200)
                self.assertLessEqual(len(cut), 200)
                self.assertTrue(cut.endswith("\u2026"))
                body = cut[:-1]
                self.assertEqual(body, "a" * pad + unit * ((len(body) - pad) // len(unit)),
                                 f"split {unit!r} with pad {pad}")
                body.encode("utf-8")

    def test_short_text_is_untouched_and_whitespace_collapses(self):
        self.assertEqual(showcase_page.cut_text("a  b\n c", 200), "a b c")

    def test_zwj_emoji_in_description(self):
        description = description_of(self.head(caption=COOK * 100))
        self.assertLessEqual(len(description), 200)
        self.assertEqual(description[:-1], COOK * (len(description[:-1]) // 3))

    def test_nutrition_only_when_shared(self):
        with_values = self.head()
        block = with_values.split('<script type="application/ld+json">')[1].split("</script>")[0]
        self.assertIn("nutrition", json.loads(block))
        post = public_post()
        post.pop("nutrition")
        html = showcase_page.inject_head(INDEX, post, SITE)
        block = html.split('<script type="application/ld+json">')[1].split("</script>")[0]
        self.assertNotIn("nutrition", json.loads(block))

    def test_json_ld_content(self):
        block = self.head().split('<script type="application/ld+json">')[1].split("</script>")[0]
        data = json.loads(block)
        self.assertEqual(data["recipeIngredient"], ["160 g Rote Linsen"])
        self.assertEqual(data["author"], {"@type": "Person", "name": public_post()["author"]["public_id"]})
        self.assertEqual(data["recipeYield"], "2")

    def test_gone_head_is_noindex(self):
        html = showcase_page.gone_head(INDEX)
        self.assertIn('<meta name="robots" content="noindex">', html)
        self.assertIn('<div id="app"></div>', html)

    def test_sitemap_escapes_and_lists(self):
        xml = showcase_page.sitemap_xml([("abc", "2026-12-22T12:00:00Z")], SITE).decode("utf-8")
        self.assertIn("<loc>https://plate-pal.de/recipes/p/abc</loc>", xml)
        self.assertIn("<lastmod>2026-12-22T12:00:00Z</lastmod>", xml)
        xml = showcase_page.sitemap_xml([("a&b", "x")], SITE).decode("utf-8")
        self.assertIn("a&amp;b", xml)


class PageRouteTests(ShowcaseTestCase):
    def setUp(self):
        super().setUp()
        self.index = os.path.join(self.tmp.name, "index.html")
        with open(self.index, "w", encoding="utf-8") as handle:
            handle.write(INDEX)
        self.app.site_index = self.index

    def page(self, post_id):
        return self.raw("GET", f"/v1/showcase/page/{post_id}")

    def test_published_removed_unknown(self):
        bearer, admin, post = self.published_post()
        status, headers, body = self.page(post)
        self.assertEqual(status, 200)
        self.assertTrue(headers["Content-Type"].startswith("text/html"))
        self.assertIn(f"/recipes/p/{post}".encode(), body)
        self.assertIn(b'<div id="app">', body)
        self.assertEqual(self.decide(admin, post, "remove", reason_code="not_food")[0], 200)
        status, headers, body = self.page(post)
        self.assertEqual(status, 410)
        self.assertEqual(headers["X-Robots-Tag"], "noindex")
        self.assertIn(b'content="noindex"', body)
        self.assertIn(b'<div id="app">', body)
        status, headers, body = self.page("zzzzzzzzzzzz")
        self.assertEqual(status, 404)
        self.assertNotIn("X-Robots-Tag", headers)
        self.assertEqual(body, INDEX.encode())

    def test_never_public_post_is_404(self):
        bearer, admin = self.make_admin()
        self.join(bearer)
        post = self.submit(bearer)["id"]
        self.assertEqual(self.page(post)[0], 404)

    def test_rate_limited_read_is_429_with_the_shell(self):
        for _ in range(120):
            self.page("zzzzzzzzzzzz")
        status, headers, body = self.page("zzzzzzzzzzzz")
        self.assertEqual(status, 429)
        self.assertTrue(headers["Content-Type"].startswith("text/html"))
        self.assertEqual(headers["Cache-Control"], "no-store")
        self.assertIn("Retry-After", headers)
        self.assertEqual(body, INDEX.encode())

    def test_social_off_is_404_with_the_shell(self):
        self.app.social_mode = "off"
        status, headers, body = self.page("abcdefghijkl")
        self.assertEqual(status, 404)
        self.assertTrue(headers["Content-Type"].startswith("text/html"))
        self.assertEqual(headers["Cache-Control"], "no-store")
        self.assertEqual(body, INDEX.encode())

    def test_unexpected_error_is_500_with_the_shell(self):
        def boom(*_args):
            raise RuntimeError("x")
        self.app.showcase_post = boom
        status, headers, body = self.page("abcdefghijkl")
        self.assertEqual(status, 500)
        self.assertTrue(headers["Content-Type"].startswith("text/html"))
        self.assertEqual(body, INDEX.encode())

    def test_missing_index_file_is_503(self):
        os.remove(self.index)
        self.assertEqual(self.page("abcdefghijkl")[0], 503)

    def test_unset_index_is_503(self):
        self.app.site_index = ""
        self.assertEqual(self.page("abcdefghijkl")[0], 503)

    def test_index_is_reread_when_it_changes(self):
        self.assertEqual(self.page("zzzzzzzzzzzz")[2], INDEX.encode())
        with open(self.index, "w", encoding="utf-8") as handle:
            handle.write(INDEX.replace("PlatePal", "PlatePal2"))
        stat = os.stat(self.index)
        os.utime(self.index, ns=(stat.st_atime_ns, stat.st_mtime_ns + 5_000_000_000))
        self.assertIn(b"PlatePal2", self.page("zzzzzzzzzzzz")[2])

    def test_sitemap_lists_published_posts_only(self):
        bearer, admin, post = self.published_post()
        status, headers, body = self.raw("GET", "/v1/showcase/sitemap.xml")
        self.assertEqual(status, 200)
        self.assertIn("xml", headers["Content-Type"])
        xml = body.decode()
        self.assertIn(f"<loc>https://plate-pal.de/recipes/p/{post}</loc>", xml)
        self.assertIn("<lastmod>", xml)
        self.assertNotIn("/recipes/u/", xml)
        self.decide(admin, post, "remove", reason_code="not_food")
        self.assertNotIn(post, self.raw("GET", "/v1/showcase/sitemap.xml")[2].decode())


if __name__ == "__main__":
    unittest.main()
