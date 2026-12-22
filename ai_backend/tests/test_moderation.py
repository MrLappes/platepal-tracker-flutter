import json
import re
from datetime import timedelta
from pathlib import Path

import admin
import media
import routes
from base import ShowcaseTestCase, sample_payload


class InvariantTests(ShowcaseTestCase):
    def test_only_one_statement_in_the_code_base_publishes(self):
        sources = "".join(p.read_text() for p in Path(self.root).glob("*.py"))
        self.assertEqual(len(re.findall(r"SET\s+status\s*=\s*'published'", sources)), 1)
        self.assertEqual(re.findall(r"SET\s+status\s*=\s*\?", sources), [])      # no status write through a parameter
        # every write to posts.status, however built (parameter, CASE, expression), is a plain literal
        joined = re.sub(r"[\"']\s*\n\s*f?[\"']", "", sources)
        clauses = [re.split(r"\bWHERE\b", clause)[0] for clause in
                   re.findall(r"UPDATE\s+posts\s+SET\s+([^\"]*)", joined)]
        writes = [w for clause in clauses for w in re.findall(r"(?<![\w.])status\s*=\s*(\S+)", clause)]
        self.assertTrue(writes)
        self.assertTrue(all(re.fullmatch(r"'[a-z_]+'[,)]?", w) for w in writes), writes)
        self.assertEqual(sum(w.startswith("'published'") for w in writes), 1)
        self.assertEqual(sources.count("def _set_published"), 1)

    def test_no_route_publishes_without_an_admin_session(self):
        bearer, admin_token = self.make_admin()
        self.join(bearer)
        other = self.register_account("b@example.com")
        waiting = self.submit(bearer)["id"]
        closed = self.submit(bearer, dish_ref="closed")["id"]
        self.decide(admin_token, closed, "reject", reason_code="not_food")
        # each body is complete (real hash, reason, facts): only the missing session may stop it
        bodies = {waiting: {"action": "approve", "scope": "showcase", "reason_code": "not_food",
                            "facts": "x", "content_hash": self.hash_of(waiting)},
                  closed: {"action": "restore", "scope": "showcase", "reason_code": "not_food",
                           "facts": "x", "content_hash": self.hash_of(closed)}}
        for post, body in bodies.items():
            data = json.dumps(body).encode()
            for method, template in routes.all_routes():
                path = routes.fill(template, id=post, variant="card", public_id="mike")
                for token in (None, bearer, other, "ppad_" + "x" * 43):
                    if method == "DELETE" and token == bearer:
                        continue  # withdrawing is the author's right and ends the test
                    self.raw(method, path, data=data, token=token,
                             headers={"Content-Type": "application/json"})
        self.app.moderation_run_once()
        self.assertEqual(self.status_of(waiting), "in_review")
        self.assertEqual(self.status_of(closed), "rejected")
        self.assertEqual(self.count("moderation_events", "action IN ('approved','restored')"), 0)
        for post, body in bodies.items():  # the same bodies work with the session: the walk is live
            status, answer = self.req("POST", f"/v1/admin/posts/{post}/decision", body, token=admin_token)
            self.assertEqual((status, answer), (200, {"status": "published"}))

    def hash_of(self, post):
        with self.app._connect() as conn:
            return conn.execute("SELECT content_hash FROM posts WHERE id=?", (post,)).fetchone()[0]

    def test_admin_constants_match_the_media_module(self):
        self.assertEqual((admin.VARIANTS, admin.CONTENT_TYPES), (media.VARIANTS, media.CONTENT_TYPES))


class DecisionTests(ShowcaseTestCase):
    def setUp(self):
        super().setUp()
        self.bearer, self.admin_token = self.make_admin()
        self.join(self.bearer)

    def row(self, post_id):
        with self.app._connect() as conn:
            return conn.execute("SELECT * FROM posts WHERE id=?", (post_id,)).fetchone()

    def events(self, post_id):
        with self.app._connect() as conn:
            return conn.execute("SELECT * FROM moderation_events WHERE post_id=? ORDER BY id",
                                (post_id,)).fetchall()

    def media_files(self, post_id, sealed):
        media_id = self.row(post_id)["media_id"]
        return [p for p in self.app.media_dir.rglob(media_id + "_*")
                if p.name.endswith(".enc") == sealed]

    def test_approve_publishes_with_one_event_and_approves_the_name(self):
        post = self.submit(self.bearer)["id"]
        self.assertEqual(self.count("authors", "public_name IS NULL"), 1)
        self.approve(self.admin_token, post)
        row = self.row(post)
        self.assertEqual(row["status"], "published")
        self.assertFalse(row["payload"].startswith(self.app._enc_prefix))
        self.assertEqual(json.loads(row["payload"])["title"], "Linsen-Dal mit Reis")
        self.assertEqual((row["title"], row["lang"]), ("Linsen-Dal mit Reis", "de"))
        self.assertEqual(row["published_at"], self.app._iso(self.now))
        with self.app._connect() as conn:
            author = conn.execute("SELECT * FROM authors").fetchone()
        self.assertEqual((author["public_name"], author["public_avatar"]),
                         (author["display_name"], author["avatar"]))
        approved = [e for e in self.events(post) if e["action"] == "approved"]
        self.assertEqual(len(approved), 1)
        self.assertEqual(approved[0]["content_hash"], row["content_hash"])
        self.assertEqual(approved[0]["actor"], "admin")
        self.assertIsNotNone(approved[0]["admin_id"])
        self.assertEqual(len(self.media_files(post, sealed=False)), 3)

    def test_stale_hash_is_refused(self):
        post = self.submit(self.bearer)["id"]
        status, body = self.decide(self.admin_token, post, "approve", content_hash="0" * 64)
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_stale_content"))
        self.assertEqual(self.status_of(post), "in_review")
        self.assertEqual(self.count("moderation_events", "action='approved'"), 0)
        status, body = self.decide(self.admin_token, post, "approve", content_hash=None)
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_decision"))

    def test_other_actions_need_the_right_status(self):
        post = self.submit(self.bearer)["id"]
        for action in ("remove", "restore"):
            status, body = self.decide(self.admin_token, post, action, reason_code="not_food")
            self.assertEqual((status, body["error"]["code"]), (409, "platepal_already_decided"))
        self.approve(self.admin_token, post)
        status, body = self.decide(self.admin_token, post, "reject", reason_code="not_food")
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_already_decided"))
        self.assertEqual(self.status_of(post), "published")

    def test_unknown_post_and_missing_session(self):
        status, body = self.req("POST", "/v1/admin/posts/nosuchpost/decision",
                                {"action": "approve", "content_hash": "x"}, token=self.admin_token)
        self.assertEqual((status, body["error"]["code"]), (404, "platepal_post_not_found"))
        post = self.submit(self.bearer)["id"]
        status, _ = self.req("POST", f"/v1/admin/posts/{post}/decision", {"action": "approve"},
                             token=self.bearer)
        self.assertEqual(status, 401)
        self.assertEqual(self.status_of(post), "in_review")

    def test_held_post_needs_a_human_reject(self):
        self.app.moderation = None  # re-use the worker with a held verdict
        post = self.submit(self.bearer)["id"]
        with self.app._connect() as conn:
            conn.execute("UPDATE posts SET scan='held', scan_categories='[\"hate_or_harassment\"]' WHERE id=?",
                         (post,))
            conn.commit()
        for _ in range(10):
            self.app.moderation_run_once()
        self.assertEqual(self.status_of(post), "in_review")
        status, body = self.decide(self.admin_token, post, "reject", reason_code="hate_or_harassment")
        self.assertEqual(status, 200, body)
        self.assertEqual(self.status_of(post), "rejected")

    def test_reject_writes_a_complete_statement(self):
        post = self.submit(self.bearer)["id"]
        with self.app._connect() as conn:
            conn.execute("UPDATE posts SET scan='flagged' WHERE id=?", (post,))
            conn.commit()
        status, body = self.decide(self.admin_token, post, "reject", reason_code="not_food",
                                   facts="The photo shows a cat")
        self.assertEqual((status, body), (200, {"status": "rejected"}))
        with self.app._connect() as conn:
            statement = conn.execute("SELECT * FROM statements").fetchone()
            event = conn.execute("SELECT * FROM moderation_events WHERE action='rejected'").fetchone()
        self.assertEqual((statement["restriction"], statement["ground"], statement["clause"],
                          statement["facts"]), ("not_published", "terms", "not_food", "The photo shows a cat"))
        self.assertEqual((statement["automated_detection"], statement["automated_decision"]), (1, 0))
        self.assertEqual(statement["redress_until"], "2027-06-22T12:00:00Z")
        self.assertIsNone(statement["delivered_via"])
        self.assertEqual((statement["event_id"], statement["post_id"]), (event["id"], post))
        self.assertEqual((event["reason_code"], event["scope"], event["automated_detection"]),
                         ("not_food", "showcase", 1))
        self.assertEqual(self.row(post)["friends_visible"], 1)
        self.assertEqual(self.media_files(post, sealed=False), [])

    def test_illegal_content_is_a_legal_ground(self):
        post = self.submit(self.bearer)["id"]
        self.decide(self.admin_token, post, "reject", reason_code="illegal_content")
        with self.app._connect() as conn:
            self.assertEqual(conn.execute("SELECT ground, automated_detection FROM statements").fetchone()[:],
                             ("law", 0))

    def test_reject_everywhere_hides_from_friends_too(self):
        post = self.submit(self.bearer)["id"]
        self.decide(self.admin_token, post, "reject", scope="everywhere", reason_code="spam_or_ads")
        self.assertEqual(self.row(post)["friends_visible"], 0)
        with self.app._connect() as conn:
            self.assertEqual(conn.execute("SELECT restriction FROM statements").fetchone()[0],
                             "removed_everywhere")

    def test_reason_code_rules(self):
        post = self.submit(self.bearer)["id"]
        for over in ({"reason_code": "bogus"}, {}, {"reason_code": "other"},
                     {"reason_code": "other", "facts": "  "}, {"reason_code": "not_food", "scope": "mars"},
                     {"reason_code": "not_food", "facts": "x" * 1001}, {"reason_code": ["not_food"]}):
            status, body = self.decide(self.admin_token, post, "reject", **over)
            self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_decision"), over)
        self.assertEqual(self.decide(self.admin_token, post, "explode")[0], 400)
        self.assertEqual(self.status_of(post), "in_review")
        self.assertEqual(self.count("statements"), 0)
        status, _ = self.decide(self.admin_token, post, "reject", reason_code="other", facts="Why")
        self.assertEqual(status, 200)

    def test_remove_hides_and_restore_brings_back(self):
        post = self.submit(self.bearer)["id"]
        self.approve(self.admin_token, post)
        status, body = self.decide(self.admin_token, post, "remove", reason_code="dangerous_advice",
                                   facts="Raw kidney beans")
        self.assertEqual((status, body), (200, {"status": "removed"}))
        row = self.row(post)
        self.assertTrue(row["payload"].startswith(self.app._enc_prefix))
        self.assertEqual(self.media_files(post, sealed=False), [])
        self.assertEqual(len(self.media_files(post, sealed=True)), 3)
        with self.app._connect() as conn:
            self.assertEqual(conn.execute("SELECT restriction FROM statements").fetchone()[0], "removed")
        _s, mine = self.req("GET", "/v1/social/posts/mine", token=self.bearer)
        self.assertEqual(mine["posts"][0]["statement"]["clause"], "dangerous_advice")
        status, body = self.decide(self.admin_token, post, "restore")
        self.assertEqual((status, body), (200, {"status": "published"}))
        row = self.row(post)
        self.assertFalse(row["payload"].startswith(self.app._enc_prefix))
        self.assertEqual(len(self.media_files(post, sealed=False)), 3)
        self.assertEqual([e["action"] for e in self.events(post)],
                         ["submitted", "approved", "removed", "restored"])
        _s, mine = self.req("GET", "/v1/social/posts/mine", token=self.bearer)
        self.assertIsNone(mine["posts"][0]["statement"])

    def test_a_rejected_post_can_be_restored(self):
        post = self.submit(self.bearer)["id"]
        self.decide(self.admin_token, post, "reject", reason_code="duplicate")
        self.assertEqual(self.decide(self.admin_token, post, "restore")[0], 200)
        self.assertEqual(self.status_of(post), "published")
        self.assertEqual(len(self.media_files(post, sealed=False)), 3)

    def test_restoring_a_post_whose_dish_was_posted_again_is_a_conflict(self):
        first = self.submit(self.bearer, dish_ref="same")["id"]
        self.decide(self.admin_token, first, "reject", reason_code="duplicate")
        self.submit(self.bearer, dish_ref="same")
        status, body = self.decide(self.admin_token, first, "restore")
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_post_exists"))
        self.assertEqual(self.status_of(first), "rejected")

    def test_every_state_change_has_exactly_one_event(self):
        post = self.submit(self.bearer)["id"]
        self.approve(self.admin_token, post)
        self.decide(self.admin_token, post, "remove", reason_code="not_food")
        self.decide(self.admin_token, post, "restore")
        self.assertEqual(self.req("DELETE", f"/v1/social/posts/{post}", token=self.bearer)[0], 200)
        self.assertEqual([e["action"] for e in self.events(post)],
                         ["submitted", "approved", "removed", "restored", "withdrawn"])

    def test_admins_own_post_still_needs_the_tap(self):
        post = self.submit(self.bearer)["id"]
        for _ in range(3):
            self.app.moderation_run_once()
        self.assertEqual(self.status_of(post), "in_review")
        self.assertEqual(self.count("moderation_events", "action='approved'"), 0)

    def test_rejected_authors_see_the_statement_in_mine(self):
        post = self.submit(self.bearer)["id"]
        self.decide(self.admin_token, post, "reject", reason_code="not_food", facts="A cat")
        _s, mine = self.req("GET", "/v1/social/posts/mine", token=self.bearer)
        entry = mine["posts"][0]
        self.assertEqual(entry["status"], "rejected")
        self.assertEqual((entry["statement"]["clause"], entry["statement"]["facts"]), ("not_food", "A cat"))

    def test_concurrent_decisions_publish_once(self):
        import threading
        post = self.submit(self.bearer)["id"]
        results = []

        def go():
            results.append(self.decide(self.admin_token, post, "approve")[0])
        threads = [threading.Thread(target=go) for _ in range(4)]
        [t.start() for t in threads]
        [t.join() for t in threads]
        self.assertEqual(sorted(results), [200, 409, 409, 409])
        self.assertEqual(self.count("moderation_events", "action='approved'"), 1)


class OnceDecidedTests(ShowcaseTestCase):
    def test_repeated_decision_is_refused_once_decided(self):
        _b, admin_token, post = self.published_post()
        status, body = self.decide(admin_token, post, "approve")
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_already_decided"))
        self.assertEqual(self.count("moderation_events", "action='approved'"), 1)
        self.assertEqual(self.count("posts", "status='published'"), 1)


class QueueTests(ShowcaseTestCase):
    def setUp(self):
        super().setUp()
        self.bearer, self.admin_token = self.make_admin()
        self.join(self.bearer)

    def queue(self, lane=None):
        path = "/v1/admin/queue" + (f"?lane={lane}" if lane else "")
        status, body = self.req("GET", path, token=self.admin_token)
        self.assertEqual(status, 200, body)
        return body

    def test_queue_lanes(self):
        ids = {}
        for index, scan in enumerate(("clear", "flagged", "held", "queued", "unavailable")):
            post = self.submit(self.bearer, payload={"title": f"T{index}"}, dish_ref=f"d{index}")["id"]
            ids[scan] = post
            with self.app._connect() as conn:
                conn.execute("UPDATE posts SET scan=? WHERE id=?", (scan, post))
                conn.commit()
            self.now += timedelta(minutes=1)
            if index == 2:
                self.now += timedelta(days=1)  # keep the daily post limit out of the way
                with self.app._connect() as conn:  # and the admin session alive
                    conn.execute("UPDATE admin_sessions SET created_at=?, last_seen_at=?",
                                 (self.app._iso(self.now),) * 2)
                    conn.commit()
        self.approve(self.admin_token, ids["clear"])
        review = self.queue()
        self.assertEqual({lane["id"]: lane["count"] for lane in review["lanes"]},
                         {"review": 1, "held": 1, "unscreened": 2, "published": 1})
        self.assertEqual([lane["id"] for lane in review["lanes"]], ["review", "held", "unscreened", "published"])
        self.assertEqual([p["id"] for p in review["posts"]], [ids["flagged"]])
        self.assertEqual([p["id"] for p in self.queue("held")["posts"]], [ids["held"]])
        self.assertEqual([p["id"] for p in self.queue("unscreened")["posts"]],
                         [ids["queued"], ids["unavailable"]])  # oldest first
        self.assertEqual([p["id"] for p in self.queue("published")["posts"]], [ids["clear"]])
        status, body = self.req("GET", "/v1/admin/queue?lane=nope", token=self.admin_token)
        self.assertEqual(status, 400)

    def test_published_lane_is_newest_first(self):
        first = self.submit(self.bearer, dish_ref="a")["id"]
        second = self.submit(self.bearer, dish_ref="b")["id"]
        self.approve(self.admin_token, first)
        self.now += timedelta(minutes=5)
        self.approve(self.admin_token, second)
        self.assertEqual([p["id"] for p in self.queue("published")["posts"]], [second, first])

    def test_queue_needs_an_admin_session(self):
        self.assertEqual(self.req("GET", "/v1/admin/queue")[0], 401)
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=self.bearer)[0], 401)

    def test_energy_check(self):
        nutrition = {"calories": 1000, "protein": 52, "carbs": 190, "fat": 14, "fiber": 1,
                     "sugar": 1, "sodium": 1}
        post = self.submit(self.bearer, payload={"nutrition": nutrition})["id"]
        status, view = self.req("GET", f"/v1/admin/posts/{post}", token=self.admin_token)
        self.assertEqual((status, view["energy_check"]), (200, 1094))
        bare = self.submit(self.bearer, payload={"nutrition": None}, dish_ref="x", include_nutrition=False)["id"]
        _s, view = self.req("GET", f"/v1/admin/posts/{bare}", token=self.admin_token)
        self.assertIsNone(view["energy_check"])

    def test_admin_post_view(self):
        post = self.submit(self.bearer)["id"]
        with self.app._connect() as conn:
            conn.execute("UPDATE posts SET scan='flagged', scan_note='looks odd', "
                         "scan_categories='[\"spam_or_ads\"]' WHERE id=?", (post,))
            conn.commit()
        status, view = self.req("GET", f"/v1/admin/posts/{post}", token=self.admin_token)
        self.assertEqual(status, 200, view)
        self.assertEqual((view["status"], view["scan"], view["scan_categories"], view["scan_note"]),
                         ("in_review", "flagged", ["spam_or_ads"], "looks odd"))
        self.assertEqual(view["payload"]["title"], sample_payload()["title"])
        self.assertEqual(view["content_hash"], self.row_hash(post))
        self.assertEqual(view["author"], {"public_id": "mike", "display_name": "Mike",
                                          "avatar": "tilli-1", "approved": 0, "rejected": 0})
        self.assertEqual([e["action"] for e in view["history"]], ["submitted"])
        self.assertTrue(view["image"]["card"].endswith(f"/v1/admin/posts/{post}/image/card"))
        self.assertEqual(self.req("GET", "/v1/admin/posts/nosuchpost", token=self.admin_token)[0], 404)
        self.assertEqual(self.req("GET", f"/v1/admin/posts/{post}", token=self.bearer)[0], 401)

    def row_hash(self, post):
        with self.app._connect() as conn:
            return conn.execute("SELECT content_hash FROM posts WHERE id=?", (post,)).fetchone()[0]

    def test_author_counts_follow_the_decisions(self):
        first = self.submit(self.bearer, dish_ref="a")["id"]
        second = self.submit(self.bearer, dish_ref="b")["id"]
        self.approve(self.admin_token, first)
        self.decide(self.admin_token, second, "reject", reason_code="duplicate")
        _s, view = self.req("GET", f"/v1/admin/posts/{first}", token=self.admin_token)
        self.assertEqual((view["author"]["approved"], view["author"]["rejected"]), (1, 1))

    def test_unpublished_photo_is_served_to_the_admin_only_and_never_cached(self):
        post = self.submit(self.bearer)["id"]
        for variant, kind in (("card", b"RIFF"), ("full", b"RIFF"), ("og", b"\xff\xd8")):
            status, headers, data = self.raw("GET", f"/v1/admin/posts/{post}/image/{variant}",
                                             token=self.admin_token)
            self.assertEqual(status, 200)
            self.assertTrue(data.startswith(kind), variant)
            self.assertEqual(headers["Cache-Control"], "no-store")
            self.assertEqual(headers["Content-Type"], media.CONTENT_TYPES[variant])
        for token in (None, self.bearer, "ppad_" + "y" * 43):
            self.assertEqual(self.raw("GET", f"/v1/admin/posts/{post}/image/card", token=token)[0], 401)
        self.assertEqual(self.raw("GET", f"/v1/admin/posts/{post}/image/huge", token=self.admin_token)[0], 404)
        self.assertEqual(self.raw("GET", "/v1/admin/posts/nosuchpost/image/card",
                                  token=self.admin_token)[0], 404)

    def test_log_pages_newest_first(self):
        post = self.submit(self.bearer)["id"]
        for _ in range(60):
            with self.app._connect() as conn:
                self.app._event(conn, post, None, "system", "scan_result", note="x")
                conn.commit()
        status, first = self.req("GET", "/v1/admin/log", token=self.admin_token)
        self.assertEqual(status, 200, first)
        self.assertEqual(len(first["events"]), 50)
        self.assertIsNotNone(first["next_cursor"])
        ids = [e["id"] for e in first["events"]]
        self.assertEqual(ids, sorted(ids, reverse=True))
        _s, second = self.req("GET", "/v1/admin/log?cursor=" + first["next_cursor"], token=self.admin_token)
        self.assertEqual(len(second["events"]), 11)  # 60 scan results + 1 submitted - 50
        self.assertIsNone(second["next_cursor"])
        self.assertLess(second["events"][0]["id"], ids[-1])
        self.assertEqual(self.req("GET", "/v1/admin/log?cursor=abc", token=self.admin_token)[0], 400)
        self.assertEqual(self.req("GET", "/v1/admin/log", token=self.bearer)[0], 401)


class RoutesHelperTests(ShowcaseTestCase):
    def test_fill_and_all_routes(self):
        self.assertIn(("POST", "/v1/admin/posts/<post_id>/decision"), routes.all_routes())
        self.assertEqual(routes.fill("/v1/admin/posts/<post_id>/image/<variant>", id="abc", variant="card"),
                         "/v1/admin/posts/abc/image/card")
        with self.assertRaises(KeyError):
            routes.fill("/v1/x/<other>", id="abc")
