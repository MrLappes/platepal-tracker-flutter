import json
from datetime import timedelta

from tests.base import ShowcaseTestCase


def error_code(body):
    return body["error"]["code"]


class PublicShowcaseCase(ShowcaseTestCase):
    def clone_published(self, post_id, count):
        """Copy a published post ``count`` times (same photo and author) with ids p00, p01, ..."""
        with self.app._connect() as conn:
            row = dict(conn.execute("SELECT * FROM posts WHERE id=?", (post_id,)).fetchone())
            for index in range(count):
                row["id"] = f"p{index:02d}"
                row["dish_ref"] = None
                conn.execute(f"INSERT INTO posts({', '.join(row)}) VALUES ({', '.join('?' * len(row))})",
                             list(row.values()))
            conn.commit()


class FeedTests(PublicShowcaseCase):
    def test_only_published_posts_are_listed(self):
        bearer, admin_token, published = self.published_post()
        rejected = self.submit(bearer)["id"]
        self.assertEqual(self.decide(admin_token, rejected, "reject", reason_code="not_food")[0], 200)
        removed = self.submit(bearer)["id"]
        self.approve(admin_token, removed)
        self.assertEqual(self.decide(admin_token, removed, "remove", reason_code="spam_or_ads")[0], 200)
        self.now += timedelta(days=1, hours=1)  # the daily post limit resets
        self.submit(bearer)  # stays in review
        self.assertEqual([post["id"] for post in self.feed()["posts"]], [published])

    def test_public_object_has_exactly_the_documented_keys(self):
        self.published_post()
        post = self.feed()["posts"][0]
        self.assertEqual(set(post), {"id", "origin", "lang", "title", "caption", "servings", "category",
                                     "ingredients", "nutrition", "author", "image", "published_at",
                                     "stats", "can"})
        self.assertEqual(post["author"], {"public_id": "mike", "name": "Mike", "avatar": "tilli-1",
                                          "kind": "tracker"})
        self.assertEqual((post["stats"], post["can"], post["origin"]), ({"imports": 0}, [], "tracker"))
        self.assertEqual(set(post["image"]), {"card", "full", "og", "width", "height", "colour"})
        self.assertRegex(post["image"]["card"], r"^https://tracker\.plate-pal\.de/v1/media/[\w-]{22}/card$")
        text = json.dumps(post)
        for secret in ("dish_ref", "@example.com", "content_hash", "scan", "user_id"):
            self.assertNotIn(secret, text)

    def test_pending_name_is_not_public(self):
        bearer, _admin, _post = self.published_post()
        self.join(bearer, handle="mike", name="Mikey")
        self.assertEqual(self.feed()["posts"][0]["author"]["name"], "Mike")

    def test_paging_24_and_cursor(self):
        _bearer, _admin, post = self.published_post()
        self.clone_published(post, 24)  # 25 in all
        first = self.feed()
        self.assertEqual(len(first["posts"]), 24)
        self.assertTrue(first["next_cursor"])
        second = self.feed("cursor=" + first["next_cursor"])
        self.assertEqual((len(second["posts"]), second["next_cursor"]), (1, None))
        ids = [p["id"] for p in first["posts"] + second["posts"]]
        self.assertEqual(len(set(ids)), 25)
        self.assertEqual(self.feed("cursor=%21%21%21", expect=400)["error"]["code"], "platepal_bad_request")

    def test_newest_first(self):
        bearer, admin_token, first = self.published_post()
        self.now += timedelta(minutes=10)
        second = self.submit(bearer)["id"]
        self.approve(admin_token, second)
        self.assertEqual([p["id"] for p in self.feed()["posts"]], [second, first])

    def test_origin_and_lang_filters(self):
        self.published_post()  # a German tracker post
        self.assertEqual(self.feed("origin=platepal")["posts"], [])
        self.assertEqual(len(self.feed("origin=tracker")["posts"]), 1)
        self.assertEqual(self.feed("origin=x", expect=400)["error"]["code"], "platepal_bad_request")
        self.assertEqual(len(self.feed("lang=de")["posts"]), 1)
        self.assertEqual(self.feed("lang=en")["posts"], [])
        self.assertEqual(self.feed("lang=zz", expect=400)["error"]["code"], "platepal_bad_request")

    def test_cache_headers_and_vary(self):
        _bearer, _admin, post = self.published_post()
        for path in ("/v1/showcase/posts", f"/v1/showcase/posts/{post}", "/v1/showcase/authors/mike",
                     "/v1/showcase/transparency"):
            status, headers, _ = self.raw("GET", path)
            self.assertEqual(status, 200, path)
            self.assertEqual(headers["Cache-Control"], "public, max-age=60", path)
            self.assertEqual(headers["Vary"], "Origin", path)

    def test_vary_origin_with_site_and_foreign_origin(self):
        self.published_post()
        _, headers, _ = self.raw("GET", "/v1/showcase/posts", headers={"Origin": "https://plate-pal.de"})
        self.assertEqual(headers["Access-Control-Allow-Origin"], "https://plate-pal.de")
        self.assertEqual(headers["Vary"], "Origin")
        _, headers, _ = self.raw("GET", "/v1/showcase/posts", headers={"Origin": "https://evil.example"})
        self.assertNotIn("Access-Control-Allow-Origin", headers)
        self.assertEqual(headers["Vary"], "Origin")

    def test_media_answer_varies_on_origin_too(self):
        _bearer, _admin, _post = self.published_post()
        card = self.feed()["posts"][0]["image"]["card"].replace("https://tracker.plate-pal.de", "")
        _, headers, _ = self.raw("GET", card)
        self.assertEqual(headers["Vary"], "Origin")

    def test_feed_rate_limit(self):
        for _ in range(120):
            self.feed(ip="198.51.100.7")
        body = self.feed(ip="198.51.100.7", expect=429)
        self.assertEqual(error_code(body), "platepal_showcase_rate_limit")
        self.feed(ip="198.51.100.8")  # another address is unaffected
        self.now += timedelta(minutes=11)
        self.feed(ip="198.51.100.7")


class PostTests(PublicShowcaseCase):
    def test_published_post_by_id(self):
        _bearer, _admin, post = self.published_post()
        status, body = self.req("GET", f"/v1/showcase/posts/{post}")
        self.assertEqual((status, body["id"], body["title"]), (200, post, "Linsen-Dal mit Reis"))
        self.assertEqual(body, self.feed()["posts"][0])

    def test_removed_is_410_and_unknown_is_404(self):
        bearer, admin_token, post = self.published_post()
        self.assertEqual(self.decide(admin_token, post, "remove", reason_code="not_food")[0], 200)
        status, body = self.req("GET", f"/v1/showcase/posts/{post}")
        self.assertEqual((status, error_code(body)), (410, "platepal_post_gone"))
        withdrawn = self.submit(bearer)["id"]
        self.approve(admin_token, withdrawn)
        self.assertEqual(self.req("DELETE", f"/v1/social/posts/{withdrawn}", token=bearer)[0], 200)
        status, body = self.req("GET", f"/v1/showcase/posts/{withdrawn}")
        self.assertEqual((status, error_code(body)), (410, "platepal_post_gone"))
        for unknown in ("nope", "x" * 65, "..%2f"):
            status, _ = self.req("GET", f"/v1/showcase/posts/{unknown}")
            self.assertEqual(status, 404, unknown)

    def test_never_public_is_404_even_when_withdrawn(self):
        bearer, admin_token = self.make_admin()
        self.join(bearer)
        in_review = self.submit(bearer)["id"]
        rejected = self.submit(bearer)["id"]
        self.decide(admin_token, rejected, "reject", reason_code="not_food")
        withdrawn = self.submit(bearer)["id"]
        self.assertEqual(self.req("DELETE", f"/v1/social/posts/{withdrawn}", token=bearer)[0], 200)
        for post in (in_review, rejected, withdrawn):
            status, body = self.req("GET", f"/v1/showcase/posts/{post}")
            self.assertEqual((status, error_code(body)), (404, "platepal_post_not_found"), post)

    def test_restored_post_is_public_again(self):
        _bearer, admin_token, post = self.published_post()
        self.decide(admin_token, post, "remove", reason_code="not_food")
        self.assertEqual(self.decide(admin_token, post, "restore")[0], 200)
        self.assertEqual(self.req("GET", f"/v1/showcase/posts/{post}")[0], 200)

    def test_media_of_a_published_post_is_public(self):
        _bearer, _admin, _post = self.published_post()
        card = self.feed()["posts"][0]["image"]["card"].replace("https://tracker.plate-pal.de", "")
        status, headers, body = self.raw("GET", card)
        self.assertEqual(status, 200)
        self.assertEqual(headers["Cache-Control"], "public, max-age=3600")
        self.assertEqual(headers["X-Content-Type-Options"], "nosniff")
        self.assertEqual(body[:4], b"RIFF")


class AuthorTests(PublicShowcaseCase):
    def test_author_page(self):
        bearer, admin_token, post = self.published_post()
        status, body = self.req("GET", "/v1/showcase/authors/mike")
        self.assertEqual(status, 200)
        self.assertEqual(body["author"], {"public_id": "mike", "name": "Mike", "avatar": "tilli-1",
                                          "kind": "tracker"})
        self.assertEqual((body["count"], len(body["posts"]), body["next_cursor"]), (1, 1, None))
        self.assertNotIn("created_at", json.dumps(body))
        self.assertNotIn("@example.com", json.dumps(body))
        self.decide(admin_token, post, "remove", reason_code="not_food")
        self.assertEqual(self.req("GET", "/v1/showcase/authors/mike")[0], 404)

    def test_author_paging(self):
        _bearer, _admin, post = self.published_post()
        self.clone_published(post, 24)
        status, body = self.req("GET", "/v1/showcase/authors/mike")
        self.assertEqual((body["count"], len(body["posts"])), (25, 24))
        status, rest = self.req("GET", "/v1/showcase/authors/mike?cursor=" + body["next_cursor"])
        self.assertEqual((len(rest["posts"]), rest["next_cursor"]), (1, None))

    def test_suspended_author_with_public_posts_stays_visible(self):
        _bearer, _admin, post = self.published_post()
        with self.app._connect() as conn:
            conn.execute("UPDATE authors SET suspended_until='2999-01-01T00:00:00Z' WHERE public_id='mike'")
            conn.commit()
        status, body = self.req("GET", "/v1/showcase/authors/mike")
        self.assertEqual((status, body["count"]), (200, 1))

    def test_unknown_and_postless_handles_answer_identically(self):
        self.published_post()
        with self.app._connect() as conn:  # an author who has nothing public
            conn.execute(
                "INSERT INTO authors(kind, public_id, display_name, avatar, public_name, public_avatar, "
                "created_at) VALUES ('tracker','otto','Otto','tilli-2','Otto','tilli-2',"
                "'2026-12-22T12:00:00Z')")
            conn.commit()
        answers = {self.raw("GET", f"/v1/showcase/authors/{handle}")[::2]
                   for handle in ("nobody", "otto", "o" * 20)}
        self.assertEqual({status for status, _ in answers}, {404})
        self.assertEqual({json.loads(body)["error"]["code"] for _, body in answers},
                         {"platepal_not_found"})
        self.assertEqual(len({body for _status, body in answers}), 1)
        status, _headers, body = self.raw("GET", "/v1/showcase/authors/" + "x" * 65)
        self.assertEqual((status, body), next(iter(answers)))


class CounterTests(PublicShowcaseCase):
    def imported(self, post, ip):
        return self.req("POST", f"/v1/showcase/posts/{post}/imported", headers={"X-Forwarded-For": ip})

    def test_import_counter_once_per_ip_and_day(self):
        _bearer, _admin, post = self.published_post()
        self.assertEqual(self.imported(post, "198.51.100.1"), (200, {"imports": 1}))
        self.assertEqual(self.imported(post, "198.51.100.1"), (200, {"imports": 1}))
        self.assertEqual(self.imported(post, "198.51.100.2"), (200, {"imports": 2}))
        self.now += timedelta(days=1)
        self.assertEqual(self.imported(post, "198.51.100.1"), (200, {"imports": 3}))
        self.assertEqual(self.feed()["posts"][0]["stats"], {"imports": 3})

    def test_import_counter_needs_a_public_post(self):
        bearer, admin_token = self.make_admin()
        self.join(bearer)
        post = self.submit(bearer)["id"]
        self.assertEqual(self.imported(post, "198.51.100.1")[0], 404)

    def test_visits_are_counted_once_per_ip_bucket_and_month(self):
        self.published_post()
        self.feed(ip="198.51.100.1")
        self.feed(ip="198.51.100.1")
        self.assertEqual(self.count("showcase_visits"), 1)
        self.feed(ip="198.51.100.2")
        self.assertEqual(self.count("showcase_visits"), 2)
        self.now += timedelta(days=31)
        self.feed(ip="198.51.100.1")
        self.assertEqual(self.count("showcase_visits"), 3)
        with self.app._connect() as conn:
            keys = [r[0] for r in conn.execute("SELECT visitor_key FROM showcase_visits")]
        self.assertTrue(all("198.51.100" not in key for key in keys))


class TransparencyTests(PublicShowcaseCase):
    def test_transparency_counts(self):
        bearer, admin_token, _post = self.published_post()
        rejected = self.submit(bearer)["id"]
        self.decide(admin_token, rejected, "reject", reason_code="prank_or_nonsense")
        status, body = self.req("GET", "/v1/showcase/transparency")
        self.assertEqual(status, 200)
        self.assertEqual(body["period"], "2026-12")
        self.assertEqual(body["published"], 1)
        self.assertEqual(body["decisions"], {"prank_or_nonsense": 1})
        self.assertEqual(body["own_initiative"], 1)
        self.assertEqual(body["notices"], {})
        self.assertIsNone(body["median_notice_hours"])
        self.assertEqual(body["complaints"], {"open": 0, "upheld": 0, "reversed": 0})
        self.assertEqual(set(body["automated"]), {"screened", "held_then_approved", "clear_then_rejected"})
        self.assertEqual(body["automated"]["clear_then_rejected"], 1)
        self.assertIn("recipients_monthly_avg", body)
