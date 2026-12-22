import copy
import json
import unittest
from datetime import timedelta

import showcase
from base import SAMPLE_NUTRITION as N, ShowcaseTestCase, jpeg, sample_payload

VALID = sample_payload()


def ingredient(**over) -> dict:
    return {"ingredients": [{**VALID["ingredients"][0], **over}]}


def apply(base, change):
    if not isinstance(change, dict):
        return change
    out = copy.deepcopy(base)
    out.update(copy.deepcopy(change))
    return out


REJECTED = {
    "title 81": {"title": "x" * 81}, "empty title": {"title": " "}, "caption 601": {"caption": "x" * 601},
    "51 ingredients": {"ingredients": [VALID["ingredients"][0]] * 51}, "no ingredients": {"ingredients": []},
    "ingredient name 101": ingredient(name="x" * 101), "empty ingredient name": ingredient(name=" "),
    "servings 0.4": {"servings": 0.4}, "servings 101": {"servings": 101},
    "negative amount": ingredient(amount=-1), "nan": ingredient(amount=float("nan")),
    "infinite": {"servings": float("inf")}, "bool as number": ingredient(amount=True),
    "string number": ingredient(amount="5"), "negative nutrition": ingredient(nutrition={**N, "fat": -1}),
    "901 kcal per 100": ingredient(nutrition={**N, "calories": 901}),
    "20001 kcal recipe": {"nutrition": {**N, "calories": 20001}},
    "unknown nutrition key": {"nutrition": {**N, "iron": 1}},
    "unit 21": ingredient(unit="x" * 21), "barcode letters": ingredient(barcode="12ab"),
    "barcode 33 digits": ingredient(barcode="1" * 33), "barcode number": ingredient(barcode=123),
    "category unknown": {"category": "brunch"},
    "url": {"caption": "see https://x.example"}, "www": {"title": "www.x.de"},
    "bare domain": {"caption": "visit example.com now"}, "email": {"title": "mail me a@b.de"},
    "phone": {"caption": "call +49 170 1234567"}, "phone in brackets": {"caption": "(0170) 123-4567"},
    "zero width": {"title": "Da\u200bl"}, "bidi": {"caption": "a\u202eb"},
    "soft hyphen": {"title": "Da\u00adl"}, "newline in title": {"title": "a\nb"},
    "lone zwj": {"title": "\u200d"}, "leading zwj": {"title": "\u200dPasta"},
    "trailing zwj": {"caption": "Pasta\u200d"}, "lone vs16": {"title": "\ufe0f"},
    "amount 100001": ingredient(amount=100001), "amount 1e308": ingredient(amount=1e308),
    "protein per 100 101": ingredient(nutrition={**N, "protein": 101}),
    "sugar per 100 101": ingredient(nutrition={**N, "sugar": 101}),
    "sodium per 100 101": ingredient(nutrition={**N, "sodium": 101}),
    "recipe protein 5001": {"nutrition": {**N, "protein": 5001}},
    "recipe fiber 5001": {"nutrition": {**N, "fiber": 5001}},
    "recipe sodium 1001": {"nutrition": {**N, "sodium": 1001}},
    "wrong version": {"v": 2}, "bool version": {"v": True}, "unknown lang": {"lang": "fr"},
    "extra key": {"diary_id": 7}, "extra ingredient key": ingredient(meal_type="lunch"),
    "not a dict": "x", "list": [VALID],
}


class CleanPayloadTests(unittest.TestCase):
    def test_valid_payload_round_trips(self):
        self.assertEqual(showcase.clean_payload(VALID, True), VALID)

    def test_rejections(self):
        for name, change in REJECTED.items():
            with self.subTest(name), self.assertRaises(showcase.PostRejected):
                showcase.clean_payload(apply(VALID, change), True)

    def test_plain_text_and_edges_are_accepted(self):
        ok = apply(VALID, {"title": "x" * 80, "caption": "Line one\nLine two. Serves 2, ready in 20 min.",
                           "servings": 0.5, "category": None, "ingredients": [
                               {"name": "Ei", "amount": 0, "unit": "", "barcode": "4" * 32}] * 50})
        cleaned = showcase.clean_payload(ok, True)
        self.assertEqual(len(cleaned["ingredients"]), 50)
        self.assertIsNone(cleaned["category"])

    def test_emoji_sequences_are_kept(self):
        ok = apply(VALID, {"title": "\U0001f468\u200d\U0001f373 Pasta \u2764\ufe0f",
                           "caption": "Sch\u00f6n \U0001f469\U0001f3fd\u200d\U0001f373\nZeile\tzwei"})
        self.assertEqual(showcase.clean_payload(ok, True)["title"], ok["title"])

    def test_ceilings_are_inclusive_and_negative_zero_is_zero(self):
        top = {"calories": 900, "protein": 100, "carbs": 100, "fat": 100, "fiber": 100,
               "sugar": 100, "sodium": 100}
        recipe = {"calories": 20000, "protein": 5000, "carbs": 5000, "fat": 5000, "fiber": 5000,
                  "sugar": 5000, "sodium": 1000}
        ok = apply(VALID, {**ingredient(amount=100000, nutrition=top), "nutrition": recipe})
        showcase.clean_payload(ok, True)
        zero = showcase.clean_payload(apply(VALID, {"servings": 1, **ingredient(amount=-0.0)}), True)
        self.assertEqual(str(zero["ingredients"][0]["amount"]), "0")

    def test_payload_over_32_kib_is_refused(self):
        row = {"name": "\U0001f35d" * 100, "amount": 1, "unit": "\U0001f35d" * 20,
               "nutrition": dict(N), "barcode": "1" * 32}
        big = apply(VALID, {"title": "\U0001f35d" * 80, "caption": "\U0001f35d" * 600,
                            "ingredients": [row] * 50})
        raw = json.dumps(big, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode()
        self.assertGreater(len(raw), 32 * 1024)
        with self.assertRaisesRegex(showcase.PostRejected, "32 KiB"):
            showcase.clean_payload(big, True)

    def test_nutrition_is_dropped_everywhere_without_opt_in(self):
        cleaned = showcase.clean_payload(VALID, False)
        self.assertNotIn("nutrition", json.dumps(cleaned))
        self.assertEqual(cleaned["ingredients"][0]["name"], "Rote Linsen")

    def test_hash_ignores_key_order_and_changes_with_content(self):
        shuffled = dict(reversed(list(VALID.items())))
        self.assertEqual(showcase.content_hash(VALID, "ab"), showcase.content_hash(shuffled, "ab"))
        self.assertNotEqual(showcase.content_hash(VALID, "ab"), showcase.content_hash(VALID, "cd"))
        self.assertNotEqual(showcase.content_hash(VALID, "ab"),
                            showcase.content_hash(apply(VALID, {"title": "Other"}), "ab"))
        self.assertRegex(showcase.content_hash(VALID, "ab"), r"^[0-9a-f]{64}$")


class SubmitTests(ShowcaseTestCase):
    def setUp(self):
        super().setUp()
        self.token, _admin = self.make_admin()
        self.join(self.token)

    def row(self, post_id):
        with self.app._connect() as conn:
            return conn.execute("SELECT * FROM posts WHERE id=?", (post_id,)).fetchone()

    def test_submit_stores_an_unreadable_payload_and_one_event(self):
        answer = self.submit(self.token, dish_ref="dish-1")
        self.assertEqual(set(answer), {"id", "status", "scan", "content_hash"})
        self.assertEqual((answer["status"], answer["scan"]), ("in_review", "queued"))
        self.assertRegex(answer["id"], r"^[A-Za-z0-9_-]{12}$")
        row = self.row(answer["id"])
        self.assertTrue(row["payload"].startswith("enc:v2:"))
        self.assertNotIn("Linsen", row["payload"])
        self.assertIsNone(row["title"])
        self.assertIsNone(row["lang"])
        self.assertEqual((row["origin"], row["audience"], row["content_hash"]),
                         ("tracker", "everyone", answer["content_hash"]))
        self.assertEqual(self.app._post_payload(row), VALID)
        with self.app._connect() as conn:
            events = conn.execute("SELECT * FROM moderation_events").fetchall()
            media = conn.execute("SELECT post_id FROM post_media").fetchall()
        self.assertEqual([(e["action"], e["actor"], e["post_id"], e["content_hash"]) for e in events],
                         [("submitted", "author", answer["id"], answer["content_hash"])])
        self.assertEqual([m["post_id"] for m in media], [answer["id"]])

    def test_hash_covers_payload_and_photo(self):
        first = self.submit(self.token)
        with self.app._connect() as conn:
            sha = conn.execute("SELECT sha256 FROM post_media").fetchone()[0]
        self.assertEqual(first["content_hash"], showcase.content_hash(VALID, sha))

    def test_friends_audience_is_not_available_yet(self):
        for audience in ("friends", "nobody", None):
            status, body = self.submit(self.token, expect=None, audience=audience)
            self.assertEqual((status, body["error"]["code"]), (400, "platepal_audience_unavailable"))

    def test_bad_payload_is_a_400_and_costs_nothing(self):
        status, body = self.submit(self.token, expect=None, payload={"caption": "see example.com"})
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_post"))
        status, body = self.submit(self.token, expect=None, payload="x")
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_post"))
        self.assertEqual(self.count("posts"), 0)
        for _ in range(3):  # no quota was used
            self.submit(self.token)

    def test_needs_photo_and_rights_box(self):
        mine = self.upload_image(self.token)
        other, _ = self.make_admin("second@example.com")
        self.join(other, "other", "Other")
        theirs = self.upload_image(other)
        cases = {"no media": {"media_id": None}, "unknown media": {"media_id": "x" * 22},
                 "someone else's media": {"media_id": theirs}, "media is a number": {"media_id": 5},
                 "rights false": {"media_id": mine, "rights_confirmed": False},
                 "rights yes": {"media_id": mine, "rights_confirmed": "yes"},
                 "rights missing": {"media_id": mine, "rights_confirmed": None},
                 "nutrition flag not bool": {"media_id": mine, "include_nutrition": "yes"},
                 "dish_ref not text": {"media_id": mine, "dish_ref": 5}}
        for name, over in cases.items():
            with self.subTest(name):
                status, body = self.submit(self.token, expect=None, **over)
                self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_post"))
        self.assertEqual(self.count("posts"), 0)
        self.submit(self.token, media_id=mine)  # the failed attempts did not use it up

    def test_body_must_be_an_object(self):
        status, body = self.req("POST", "/v1/social/posts", [1], token=self.token)
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_post"))

    def test_a_media_id_is_used_once(self):
        media = self.upload_image(self.token)
        self.submit(self.token, media_id=media)
        status, body = self.submit(self.token, expect=None, media_id=media)
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_post"))

    def test_same_dish_ref_twice(self):
        self.submit(self.token, dish_ref="d1")
        status, body = self.submit(self.token, expect=None, dish_ref="d1")
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_post_exists"))
        self.submit(self.token, dish_ref="d2")
        self.submit(self.token)  # no ref: no conflict

    def test_a_rejected_dish_can_be_posted_again(self):
        first = self.submit(self.token, dish_ref="d1")
        for status in ("in_review", "published", "live_friends"):
            with self.app._connect() as conn:
                conn.execute("UPDATE posts SET status=?", (status,))
                conn.commit()
            code = self.submit(self.token, expect=None, dish_ref="d1")[1]["error"]["code"]
            self.assertEqual(code, "platepal_post_exists", status)
        for status in ("rejected", "removed", "withdrawn"):
            with self.app._connect() as conn:
                conn.execute("UPDATE posts SET status=? WHERE id=?", (status, first["id"]))
                conn.commit()
            again = self.submit(self.token, dish_ref="d1")
            with self.app._connect() as conn:
                conn.execute("UPDATE posts SET status='rejected' WHERE id=?", (again["id"],))
                conn.commit()
            self.now += timedelta(days=1, seconds=1)

    def test_old_unique_index_is_replaced(self):
        with self.app._connect() as conn:
            conn.execute("DROP INDEX idx_posts_author_dish_open")
            conn.execute("CREATE UNIQUE INDEX idx_posts_author_dish ON posts(author_id, dish_ref) "
                         "WHERE dish_ref IS NOT NULL")
            conn.commit()
            import social_schema
            social_schema.init_schema(conn)
            sql = conn.execute("SELECT sql FROM sqlite_master WHERE name='idx_posts_author_dish_open'").fetchone()[0]
        self.assertIn("in_review", sql)

    def test_three_a_day(self):
        for _ in range(3):
            self.submit(self.token)
        status, body = self.submit(self.token, expect=None)
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_post_limit"))
        self.now += timedelta(days=1, seconds=1)
        self.submit(self.token)

    def test_five_in_review(self):
        for _ in range(3):
            self.submit(self.token)
        self.now += timedelta(days=1, seconds=1)
        for _ in range(2):
            self.submit(self.token)
        status, body = self.submit(self.token, expect=None)
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_review_queue_full"))
        with self.app._connect() as conn:
            conn.execute("UPDATE posts SET status='rejected' WHERE rowid=1")
            conn.commit()
        self.submit(self.token)

    def test_three_hundred_stored(self):
        with self.app._connect() as conn:
            author = conn.execute("SELECT id FROM authors").fetchone()[0]
            conn.executemany(
                "INSERT INTO posts(id, author_id, origin, audience, status, payload, content_hash, "
                "created_at) VALUES (?,?, 'tracker','everyone','rejected','x','h','2026-12-01T00:00:00Z')",
                [(f"old{i:09d}", author) for i in range(300)])
            conn.commit()
        status, body = self.submit(self.token, expect=None)
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_post_limit"))

    def test_include_nutrition_false_stores_no_numbers(self):
        answer = self.submit(self.token, include_nutrition=False)
        status, body = self.req("GET", "/v1/social/posts/" + answer["id"], token=self.token)
        self.assertEqual(status, 200, body)
        self.assertNotIn("nutrition", json.dumps(body))
        self.assertEqual(body["payload"]["title"], VALID["title"])
        self.assertNotIn("nutrition", json.dumps(self.app._post_payload(self.row(answer["id"]))))

    def test_mine_lists_and_delete_removes_content_and_files(self):
        first = self.submit(self.token)
        second = self.submit(self.token, payload={"title": "Zweiter"})
        status, mine = self.req("GET", "/v1/social/posts/mine", token=self.token)
        self.assertEqual(status, 200, mine)
        self.assertEqual({p["id"] for p in mine["posts"]}, {first["id"], second["id"]})
        entry = next(p for p in mine["posts"] if p["id"] == second["id"])
        self.assertEqual((entry["status"], entry["scan"], entry["title"], entry["statement"]),
                         ("in_review", "queued", "Zweiter", None))
        self.assertIn("created_at", entry)
        self.assertIsNone(entry["published_at"])
        with self.app._connect() as conn:
            media_id = conn.execute("SELECT media_id FROM posts WHERE id=?", (first["id"],)).fetchone()[0]
        self.assertTrue(list(self.app.media_dir.rglob(media_id + "_*")))
        status, body = self.req("DELETE", "/v1/social/posts/" + first["id"], token=self.token)
        self.assertEqual(status, 200, body)
        self.assertEqual(self.count("posts", f"id='{first['id']}'"), 0)
        self.assertEqual(self.count("post_media", f"id='{media_id}'"), 0)
        self.assertEqual(list(self.app.media_dir.rglob(media_id + "_*")), [])
        with self.app._connect() as conn:
            events = conn.execute("SELECT * FROM moderation_events WHERE post_id=? ORDER BY id",
                                  (first["id"],)).fetchall()
        self.assertEqual([e["action"] for e in events], ["submitted", "withdrawn"])
        self.assertIsNone(events[1]["note"])
        self.assertEqual(self.req("GET", "/v1/social/posts/" + first["id"], token=self.token)[0], 404)
        self.assertEqual(self.req("DELETE", "/v1/social/posts/" + first["id"], token=self.token)[0], 404)
        status, mine = self.req("GET", "/v1/social/posts/mine", token=self.token)
        self.assertEqual([p["id"] for p in mine["posts"]], [second["id"]])

    def test_mine_shows_the_statement_of_reasons(self):
        answer = self.submit(self.token)
        with self.app._connect() as conn:
            event = conn.execute("SELECT id FROM moderation_events").fetchone()[0]
            conn.execute("UPDATE posts SET status='rejected' WHERE id=?", (answer["id"],))
            conn.execute("INSERT INTO statements(event_id, author_id, post_id, restriction, ground, "
                         "clause, facts, redress_until) VALUES (?,1,?, 'not_published','terms','4.2',"
                         "'Not a photo of food','2027-06-22T00:00:00Z')", (event, answer["id"]))
            conn.commit()
        _status, mine = self.req("GET", "/v1/social/posts/mine", token=self.token)
        statement = mine["posts"][0]["statement"]
        self.assertEqual((statement["restriction"], statement["ground"], statement["facts"]),
                         ("not_published", "terms", "Not a photo of food"))
        self.assertIs(statement["automated_detection"], False)
        self.assertIs(statement["automated_decision"], False)

    def test_statement_tells_whether_automated_means_were_used(self):
        answer = self.submit(self.token)
        with self.app._connect() as conn:
            event = conn.execute("SELECT id FROM moderation_events").fetchone()[0]
            conn.execute("UPDATE posts SET status='rejected' WHERE id=?", (answer["id"],))
            conn.execute("INSERT INTO statements(event_id, author_id, post_id, restriction, ground, "
                         "clause, facts, redress_until, automated_detection, automated_decision) "
                         "VALUES (?,1,?, 'not_published','terms','4.2','x','2027-06-22T00:00:00Z',1,0)",
                         (event, answer["id"]))
            conn.commit()
        _status, mine = self.req("GET", "/v1/social/posts/mine", token=self.token)
        statement = mine["posts"][0]["statement"]
        self.assertIs(statement["automated_detection"], True)
        self.assertIs(statement["automated_decision"], False)

    def test_strangers_and_anonymous_cannot_read_an_unpublished_post(self):
        answer = self.submit(self.token)
        other, _ = self.make_admin("second@example.com")
        self.join(other, "other", "Other")
        for token in (other, self.register_account("plain@example.com")):
            self.assertEqual(self.req("GET", "/v1/social/posts/" + answer["id"], token=token)[0], 404)
        self.assertEqual(self.req("DELETE", "/v1/social/posts/" + answer["id"], token=other)[0], 404)
        status, body = self.req("GET", "/v1/social/posts/" + answer["id"])
        self.assertEqual((status, body["error"]["code"]), (401, "platepal_login_required"))
        self.assertEqual(self.req("GET", "/v1/social/posts/mine")[0], 401)
        self.assertEqual(self.status_of(answer["id"]), "in_review")

    def test_without_a_profile_or_the_right_to_submit(self):
        plain = self.register_account("plain@example.com")
        status, body = self.req("POST", "/v1/social/posts", {}, token=plain)
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_profile_required"))
        self.assertEqual(self.req("GET", "/v1/social/posts/mine", token=plain)[0], 403)
        with self.app._connect() as conn:  # a profile exists, but the admin right is gone
            conn.execute("DELETE FROM admin_accounts")
            conn.commit()
        status, body = self.submit(self.token, expect=None)
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_showcase_paused"))

    def test_a_suspended_author_cannot_submit(self):
        with self.app._connect() as conn:
            conn.execute("UPDATE authors SET suspended_until=?", (self.app._iso(self.now + timedelta(days=3)),))
            conn.commit()
        status, body = self.submit(self.token, expect=None)
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_showcase_paused"))
        self.now += timedelta(days=4)
        self.submit(self.token)

    def test_post_routes_are_off_without_the_showcase(self):
        self.app.social_mode = "off"
        self.assertEqual(self.req("GET", "/v1/social/posts/mine", token=self.token)[0], 404)

    def test_play_integrity_guards_profile_media_and_post(self):
        from integrity import IntegrityError

        class Deny:
            seen = []

            def verify(self, token, user_id=None, request_hash=None):
                Deny.seen.append((token, user_id, request_hash))
                raise IntegrityError(403, "no", "platepal_integrity_failed")

        media = self.upload_image(self.token)
        self.app.integrity = Deny()
        profile = {"handle": "mike", "display_name": "Mike", "avatar": "tilli-1"}
        calls = [self.req("PUT", "/v1/social/profile", profile, token=self.token),
                 (lambda r: (r[0], json.loads(r[2])))(self.raw(
                     "POST", "/v1/social/media", data=jpeg(), headers={"Content-Type": "image/jpeg"},
                     token=self.token)),
                 self.submit(self.token, expect=None, media_id=media)]
        for status, body in calls:
            self.assertEqual((status, body["error"]["code"]), (403, "platepal_integrity_failed"))
        self.assertTrue(all(user_id for _t, user_id, _h in Deny.seen))
        self.assertEqual(self.count("posts"), 0)


if __name__ == "__main__":
    unittest.main()
