import json
import os
import tempfile
import unittest

from base import ShowcaseTestCase, make_app

SHELL = '<!doctype html><html><head><title>PlatePal</title></head><body><div id="app"></div></body></html>'
OFF = (503, "platepal_showcase_off")
OTHER_ORIGIN = {"Origin": "https://plate-pal.de"}


class PreviewConfigTests(unittest.TestCase):
    def test_unset_and_empty_mean_public(self):
        self.assertIsNone(make_app({"PLATEPAL_TRACKER_SOCIAL": "showcase",
                                    "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS": "admin"}).showcase_preview)
        app = make_app({"PLATEPAL_TRACKER_SOCIAL": "showcase", "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS": "admin",
                        "PLATEPAL_TRACKER_SHOWCASE_PREVIEW": " "})
        self.assertIsNone(app.showcase_preview)

    def test_admin_turns_it_on_and_anything_else_stops_start_up(self):
        base = {"PLATEPAL_TRACKER_SOCIAL": "showcase", "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS": "admin"}
        self.assertEqual(make_app({**base, "PLATEPAL_TRACKER_SHOWCASE_PREVIEW": "Admin"}).showcase_preview,
                         "admin")
        for bad in ("on", "all", "1", "public"):
            with self.assertRaises(Exception, msg=bad) as caught:
                make_app({**base, "PLATEPAL_TRACKER_SHOWCASE_PREVIEW": bad})
            self.assertIn("PLATEPAL_TRACKER_SHOWCASE_PREVIEW", str(caught.exception))


class PreviewCase(ShowcaseTestCase):
    ENV_EXTRA = {**ShowcaseTestCase.ENV_EXTRA, "PLATEPAL_TRACKER_SHOWCASE_PREVIEW": "admin"}

    def setUp(self):
        super().setUp()
        self.bearer, self.admin_token, self.post = self.published_post()
        self.other = self.register_account("other@example.com")
        handle, self.shell = tempfile.mkstemp(suffix=".html")
        with os.fdopen(handle, "w") as out:
            out.write(SHELL)
        self.addCleanup(os.unlink, self.shell)
        self.app.site_index = self.shell

    def gated(self):
        return [("GET", "/v1/showcase/posts"), ("GET", f"/v1/showcase/posts/{self.post}"),
                ("GET", "/v1/showcase/authors/mike"), ("GET", "/v1/showcase/transparency"),
                ("POST", f"/v1/showcase/posts/{self.post}/imported")]

    def assertOff(self, status, body):
        self.assertEqual((status, body["error"]["code"]), OFF, body)


class GatedReadTests(PreviewCase):
    def test_anonymous_gets_the_feature_off_answer(self):
        for method, path in self.gated():
            self.assertOff(*self.req(method, path))

    def test_answer_is_identical_to_the_one_with_the_showcase_off(self):
        anonymous = self.req("GET", "/v1/showcase/posts")
        self.app.showcase_preview = None
        self.app.showcase_on = False
        self.assertEqual(self.req("GET", "/v1/showcase/posts"), anonymous)

    def test_admin_web_token_sees_the_data(self):
        for method, path in self.gated():
            status, body = self.req(method, path, token=self.admin_token)
            self.assertEqual(status, 200, (path, body))
        self.assertEqual(self.req("GET", "/v1/showcase/posts", token=self.admin_token)[1]["posts"][0]["id"],
                         self.post)

    def test_admin_linked_app_session_sees_the_data(self):
        for method, path in self.gated():
            status, body = self.req(method, path, token=self.bearer)
            self.assertEqual(status, 200, (path, body))

    def test_another_accounts_session_gets_the_feature_off_answer(self):
        for method, path in self.gated():
            self.assertOff(*self.req(method, path, token=self.other))

    def test_garbage_and_expired_tokens_get_the_feature_off_answer(self):
        for token in ("pptr_" + "x" * 30, "ppad_" + "x" * 43, "nonsense"):
            self.assertOff(*self.req("GET", "/v1/showcase/posts", token=token))

    def test_non_admin_cannot_use_imported_counter(self):
        self.req("POST", f"/v1/showcase/posts/{self.post}/imported", token=self.other)
        with self.app._connect() as conn:
            self.assertEqual(conn.execute("SELECT imports FROM posts WHERE id=?", (self.post,)).fetchone()[0], 0)

    def test_reports_and_notices_stay_open(self):
        status, _headers, _body = self.raw("POST", "/v1/reports", data=b"{}",
                                           headers={"Content-Type": "application/json"})
        self.assertNotEqual(status, 503)
        status, body = self.req("GET", "/v1/social/posts/mine", token=self.bearer)
        self.assertEqual(status, 200, body)


class PageAndSitemapTests(PreviewCase):
    def test_page_without_viewer_is_the_plain_shell_and_noindex(self):
        status, headers, body = self.raw("GET", f"/v1/showcase/page/{self.post}")
        self.assertEqual(body.decode(), SHELL)
        self.assertEqual(headers["X-Robots-Tag"], "noindex")
        self.assertNotIn("og:title", body.decode())
        self.assertEqual(status, 200)
        status, headers, body = self.raw("GET", f"/v1/showcase/page/{self.post}", token=self.other)
        self.assertEqual(body.decode(), SHELL)
        self.assertEqual(headers["X-Robots-Tag"], "noindex")

    def test_page_with_viewer_has_the_post_head(self):
        for token in (self.admin_token, self.bearer):
            status, headers, body = self.raw("GET", f"/v1/showcase/page/{self.post}", token=token)
            self.assertEqual(status, 200)
            self.assertIn("og:title", body.decode())
            self.assertEqual(headers["Cache-Control"], "private, no-store")

    def test_sitemap_is_404_without_a_viewer_and_xml_with_one(self):
        self.assertEqual(self.raw("GET", "/v1/showcase/sitemap.xml")[0], 404)
        self.assertEqual(self.raw("GET", "/v1/showcase/sitemap.xml", token=self.other)[0], 404)
        status, headers, body = self.raw("GET", "/v1/showcase/sitemap.xml", token=self.admin_token)
        self.assertEqual(status, 200)
        self.assertIn(self.post.encode(), body)
        self.assertEqual(headers["Cache-Control"], "private, no-store")


class CacheAndCorsTests(PreviewCase):
    def test_gated_answers_are_private_no_store(self):
        for token in (self.admin_token, self.bearer):
            for _method, path in self.gated()[:4]:
                _status, headers, _body = self.raw("GET", path, token=token)
                self.assertEqual(headers["Cache-Control"], "private, no-store", path)

    def test_preflight_allows_the_authorization_header_without_credentials(self):
        _status, headers, _body = self.raw("OPTIONS", "/v1/showcase/posts", headers={
            **OTHER_ORIGIN, "Access-Control-Request-Method": "GET",
            "Access-Control-Request-Headers": "authorization"})
        self.assertEqual(headers["Access-Control-Allow-Origin"], "https://plate-pal.de")
        self.assertIn("Authorization", headers["Access-Control-Allow-Headers"])
        self.assertNotIn("Access-Control-Allow-Credentials", headers)


class MeFieldTests(PreviewCase):
    def test_fields_in_preview(self):
        me = self.req("GET", "/v1/social/me", token=self.bearer)[1]
        self.assertEqual((me["showcase_preview"], me["can_view_showcase"]), (True, True))
        me = self.req("GET", "/v1/social/me", token=self.other)[1]
        self.assertEqual((me["showcase_preview"], me["can_view_showcase"]), (True, False))


class PublicUnchangedTests(ShowcaseTestCase):
    def test_without_the_env_everything_is_public_and_cacheable(self):
        bearer, _admin, post = self.published_post()
        status, headers, _body = self.raw("GET", "/v1/showcase/posts")
        self.assertEqual(status, 200)
        self.assertTrue(headers["Cache-Control"].startswith("public"))
        other = self.register_account("other@example.com")
        me = self.req("GET", "/v1/social/me", token=other)[1]
        self.assertEqual((me["showcase_preview"], me["can_view_showcase"]), (False, True))
        self.assertEqual(self.raw("GET", "/v1/showcase/sitemap.xml")[0], 200)


if __name__ == "__main__":
    unittest.main()
