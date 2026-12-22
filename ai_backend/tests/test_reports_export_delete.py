import csv
import io
import json
import os
import re
import sqlite3
import subprocess
import sys
import unittest
import urllib.parse
import urllib.request
from pathlib import Path

from base import FakeMailer, ServerTestCase, ShowcaseTestCase

REPORT = {"request_id": "req_abc", "model": "google/gemini-3.5-flash-lite",
          "category": "incorrect_nutrition", "comment": "Banana has 900 kcal?",
          "message_excerpt": "A banana has 900 kcal", "app_version": "1.18.0", "locale": "de-DE"}


class ReportTests(ServerTestCase):
    def test_report_created_and_stored(self):
        token = self.register_account("rep@example.com")
        status, body = self.req("POST", "/v1/ai/report", REPORT, token=token)
        self.assertEqual(status, 201)
        self.assertRegex(body["id"], r"^rep_[0-9a-f]{16}$")
        with sqlite3.connect(self.app.db_path) as conn:
            row = conn.execute("SELECT category, comment, locale, created_at FROM ai_reports").fetchone()
        self.assertEqual(row[:3], ("incorrect_nutrition", "Banana has 900 kcal?", "de-DE"))

    def test_minimal_report_and_validation(self):
        token = self.register_account("rep2@example.com")
        self.assertEqual(self.req("POST", "/v1/ai/report", {"category": "other"}, token=token)[0], 201)
        for bad in ({"category": "spam"}, {}, {"category": "other", "comment": "x" * 1001},
                    {"category": "other", "message_excerpt": "x" * 2001},
                    {"category": "other", "comment": 5}):
            self.assertEqual(self.req("POST", "/v1/ai/report", bad, token=token)[0], 400, bad)
        self.assertEqual(self.req("POST", "/v1/ai/report", {"category": "other"})[0], 401)

    def test_rate_limit_20_per_day(self):
        token = self.register_account("rep3@example.com")
        codes = [self.req("POST", "/v1/ai/report", {"category": "other"}, token=token)[0]
                 for _ in range(21)]
        self.assertEqual(codes, [201] * 20 + [429])

    def test_reports_deleted_with_account(self):
        token = self.register_account("rep4@example.com")
        self.req("POST", "/v1/ai/report", REPORT, token=token)
        self.req("POST", "/v1/auth/delete", {"password": "password123"}, token=token)
        with sqlite3.connect(self.app.db_path) as conn:
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM ai_reports").fetchone()[0], 0)

    def test_cli_list_and_export(self):
        token = self.register_account("cli@example.com")
        self.req("POST", "/v1/ai/report", REPORT, token=token)
        self.req("POST", "/v1/ai/report", {"category": "offensive", "comment": "rude"}, token=token)
        tool = str(Path(__file__).resolve().parents[1] / "tools" / "reports.py")
        db = str(self.app.db_path)
        out = subprocess.run([sys.executable, tool, "--db", db, "list", "--category", "offensive"],
                             capture_output=True, text=True, check=True).stdout
        self.assertIn("offensive", out)
        self.assertNotIn("incorrect_nutrition", out)
        out = subprocess.run([sys.executable, tool, "--db", db, "export", "--format", "csv"],
                             capture_output=True, text=True, check=True).stdout
        self.assertEqual(len(list(csv.DictReader(io.StringIO(out)))), 2)
        out = subprocess.run([sys.executable, tool, "--db", db, "export"],
                             capture_output=True, text=True, check=True).stdout
        self.assertEqual(len(json.loads(out)), 2)


class ExportTests(ServerTestCase):
    def test_export_contains_everything_decrypted(self):
        alice = self.register_account("alice@example.com", ip="1.1.1.1")
        self.register_account("bob@example.com", ip="1.1.1.2")
        self.req("PUT", "/v1/dishes/d1", {"dish": {"id": "d1", "name": "Soup"},
                                          "shared_with": ["bob@example.com"]}, token=alice)
        self.req("POST", "/v1/chat/completions", {"messages": [{"role": "user", "content": "hi"}]}, token=alice)
        self.req("POST", "/v1/ai/report", REPORT, token=alice)
        status, data = self.req("GET", "/v1/account/export", token=alice)
        self.assertEqual(status, 200)
        self.assertEqual(data["account"]["email"], "alice@example.com")
        self.assertIn("email_verified", data["account"])
        self.assertEqual(data["dishes"][0]["dish"]["name"], "Soup")
        self.assertEqual(data["shares"]["given"][0]["recipient_email"], "bob@example.com")
        self.assertEqual(data["usage_by_month"][0]["requests"], 1)
        self.assertGreater(data["usage_by_month"][0]["spent_usd"], 0)
        self.assertEqual(data["reports"][0]["category"], "incorrect_nutrition")
        self.assertNotIn("password", json.dumps(data))
        self.assertNotIn("token_hash", json.dumps(data))
        self.assertEqual(self.req("GET", "/v1/account/export")[0], 401)

    def test_bob_sees_received_share_not_alices_data(self):
        alice = self.register_account("alice@example.com", ip="1.1.1.1")
        bob = self.register_account("bob@example.com", ip="1.1.1.2")
        self.req("PUT", "/v1/dishes/d1", {"dish": {"id": "d1", "name": "Soup"},
                                          "shared_with": ["bob@example.com"]}, token=alice)
        _, data = self.req("GET", "/v1/account/export", token=bob)
        self.assertEqual(data["dishes"], [])
        self.assertEqual(data["shares"]["received"][0]["owner_email"], "alice@example.com")


class WebDeletionTests(ServerTestCase):
    def setUp(self):
        super().setUp()
        self.app.mailer = FakeMailer()

    def link_token(self):
        body = self.app.mailer.mails[-1][2]
        return re.search(r"delete-confirm\?token=([A-Za-z0-9_-]+)", body).group(1)

    def raw(self, method, path, data=None, headers=None):
        request = urllib.request.Request(f"http://127.0.0.1:{self.server_port}{path}", method=method,
                                         data=data, headers=headers or {})
        try:
            with urllib.request.urlopen(request, timeout=5) as response:
                return response.status, dict(response.headers), response.read().decode()
        except urllib.error.HTTPError as error:
            return error.code, dict(error.headers), error.read().decode()

    def test_unknown_and_known_email_get_identical_answers(self):
        self.register_account("known@example.com")
        known = self.req("POST", "/v1/auth/delete-request", {"email": "known@example.com"})
        unknown = self.req("POST", "/v1/auth/delete-request", {"email": "nobody@example.com"})
        self.assertEqual(known, (202, {"accepted": True}))
        self.assertEqual(unknown, known)
        mails = [m for m in self.app.mailer.mails if "delete-confirm" in m[2]]
        self.assertEqual([m[0] for m in mails], ["known@example.com"])

    def test_full_flow_get_does_not_delete_post_does(self):
        token = self.register_account("gone@example.com")
        self.req("PUT", "/v1/dishes/d1", {"dish": {"id": "d1", "name": "Soup"}}, token=token)
        self.req("POST", "/v1/auth/delete-request", {"email": "gone@example.com"})
        link = self.link_token()
        status, headers, html = self.raw("GET", f"/v1/auth/delete-confirm?token={link}&lang=de")
        self.assertEqual(status, 200)
        self.assertIn("<form", html)
        self.assertIn("Konto endgültig löschen", html)
        self.assertIn("default-src 'none'", headers["Content-Security-Policy"])
        self.assertNotIn("http://", html.replace("http://www.w3.org", ""))
        self.assertEqual(self.req("GET", "/v1/auth/me", token=token)[0], 200)  # still there
        status, _, html = self.raw(
            "POST", "/v1/auth/delete-confirm", data=urllib.parse.urlencode({"token": link}).encode(),
            headers={"Content-Type": "application/x-www-form-urlencoded", "Accept-Language": "en"})
        self.assertEqual(status, 200)
        self.assertIn("Account deleted", html)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=token)[0], 401)
        with sqlite3.connect(self.app.db_path) as conn:
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM users").fetchone()[0], 0)
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM cloud_dishes").fetchone()[0], 0)
        # single use
        status, _, _ = self.raw("POST", "/v1/auth/delete-confirm",
                                data=urllib.parse.urlencode({"token": link}).encode(),
                                headers={"Content-Type": "application/x-www-form-urlencoded"})
        self.assertEqual(status, 400)

    def test_token_expires_after_24h_and_garbage_rejected(self):
        self.register_account("late@example.com")
        self.req("POST", "/v1/auth/delete-request", {"email": "late@example.com"})
        link = self.link_token()
        from datetime import datetime, timedelta, timezone
        later = datetime.now(timezone.utc) + timedelta(hours=25)
        self.app.clock = lambda: later
        self.assertEqual(self.raw("GET", f"/v1/auth/delete-confirm?token={link}")[0], 400)
        self.assertEqual(self.raw("GET", "/v1/auth/delete-confirm?token=junk")[0], 400)
        self.assertEqual(self.raw("GET", "/v1/auth/delete-confirm")[0], 400)

    def test_token_stored_hashed(self):
        self.register_account("hash@example.com")
        self.req("POST", "/v1/auth/delete-request", {"email": "hash@example.com"})
        link = self.link_token()
        with sqlite3.connect(self.app.db_path) as conn:
            hashes = [r[0] for r in conn.execute("SELECT token_hash FROM email_tokens WHERE kind='delete'")]
        self.assertEqual(len(hashes), 1)
        self.assertNotIn(link, hashes[0])

    def test_ip_rate_limit_and_invalid_email(self):
        for i in range(5):
            self.assertEqual(self.req("POST", "/v1/auth/delete-request",
                                      {"email": f"x{i}@example.com"})[0], 202)
        self.assertEqual(self.req("POST", "/v1/auth/delete-request", {"email": "y@example.com"})[0], 429)

    def test_deletion_keeps_ledger(self):
        token = self.register_account("ledger@example.com")
        self.req("POST", "/v1/chat/completions", {"messages": [{"role": "user", "content": "hi"}]}, token=token)
        self.req("POST", "/v1/auth/delete-request", {"email": "ledger@example.com"})
        self.raw("POST", "/v1/auth/delete-confirm",
                 data=urllib.parse.urlencode({"token": self.link_token()}).encode(),
                 headers={"Content-Type": "application/x-www-form-urlencoded"})
        with sqlite3.connect(self.app.db_path) as conn:
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM usage_ledger").fetchone()[0], 1)


class CommunityExportEraseTests(ShowcaseTestCase):
    def setUp(self):
        super().setUp()
        index = os.path.join(self.tmp.name, "index.html")
        with open(index, "w", encoding="utf-8") as handle:
            handle.write("<!doctype html><html><head><title>PlatePal</title></head><body></body></html>")
        self.app.site_index = index
        self.bearer, self.admin_token, self.post = self.published_post()
        with self.app._connect() as conn:
            self.media = conn.execute("SELECT id FROM post_media").fetchone()[0]
        self.erase = lambda token: self.req("POST", "/v1/auth/delete",
                                            {"password": "password123"}, token=token)

    def media_files(self):
        return [p for p in (self.app.media_dir.rglob("*")) if p.is_file()]

    def test_export_contains_profile_posts_and_statements(self):
        second = self.submit(self.bearer)["id"]
        self.assertEqual(self.decide(self.admin_token, self.post, "remove",
                                     reason_code="not_food")[0], 200)
        status, body = self.req("GET", "/v1/account/export", token=self.bearer)
        self.assertEqual(status, 200, body)
        community = body["community"]
        self.assertEqual(community["profile"]["handle"], "mike")
        posts = {p["id"]: p for p in community["posts"]}
        self.assertEqual(set(posts), {self.post, second})
        self.assertEqual(set(posts[self.post]), {"id", "status", "payload", "created_at",
                                                 "published_at", "media_id"})
        self.assertEqual(posts[self.post]["payload"]["title"], "Linsen-Dal mit Reis")
        self.assertEqual(posts[self.post]["status"], "removed")
        self.assertEqual(len(community["statements"]), 1)
        self.assertEqual(community["notices_filed"], [])

    def test_export_of_an_account_without_community(self):
        token = self.register_account("plain@example.com")
        community = self.req("GET", "/v1/account/export", token=token)[1]["community"]
        self.assertEqual(community, {"profile": None, "posts": [], "statements": [],
                                     "notices_filed": [], "complaints": []})

    def test_deleting_the_account_erases_everything_but_content_free_events(self):
        self.assertTrue(self.media_files())
        self.assertEqual(self.erase(self.bearer)[0], 200)
        for table in ("authors", "social_profiles", "posts", "post_media", "statements",
                      "admin_accounts", "admin_sessions", "admin_recovery_codes"):
            self.assertEqual(self.count(table), 0, table)
        self.assertEqual(self.media_files(), [])
        self.assertGreater(self.count("moderation_events"), 0)
        self.assertEqual(self.count("moderation_events", "author_id IS NOT NULL"), 0)
        with self.app._connect() as conn:
            dump = "\n".join(str(tuple(r)) for r in conn.execute("SELECT * FROM moderation_events"))
        self.assertNotIn("Linsen", dump)
        status, _headers, _body = self.raw("GET", f"/v1/showcase/page/{self.post}")
        self.assertEqual(status, 410)
        self.assertEqual(self.req("GET", f"/v1/showcase/posts/{self.post}")[0], 410)

    def test_erasure_leaves_nothing_public(self):
        self.assertEqual(len(self.feed()["posts"]), 1)
        self.assertEqual(self.req("GET", f"/v1/showcase/posts/{self.post}")[0], 200)
        self.assertEqual(self.req("GET", "/v1/showcase/authors/mike")[0], 200)
        self.assertEqual(self.raw("GET", f"/v1/media/{self.media}/card")[0], 200)
        self.assertIn(self.post, self.raw("GET", "/v1/showcase/sitemap.xml")[2].decode())
        self.assertEqual(self.erase(self.bearer)[0], 200)
        self.assertEqual(self.feed()["posts"], [])
        self.assertIn(self.req("GET", f"/v1/showcase/posts/{self.post}")[0], (404, 410))
        self.assertIn(self.raw("GET", f"/v1/showcase/page/{self.post}")[0], (404, 410))
        self.assertEqual(self.req("GET", "/v1/showcase/authors/mike")[0], 404)
        for variant in ("card", "full", "og"):
            self.assertEqual(self.raw("GET", f"/v1/media/{self.media}/{variant}")[0], 404)
        sitemap = self.raw("GET", "/v1/showcase/sitemap.xml")[2].decode()
        self.assertNotIn(self.post, sitemap)
        self.assertNotIn("mike", sitemap)

    def test_throttle_rows_of_the_user_go(self):
        self.req("POST", "/v1/ai/report", {"category": "other"}, token=self.bearer)
        self.assertGreater(self.count("throttle_events", "scope IN ('post_submit','media_upload',"
                                                         "'report:account')"), 0)
        self.erase(self.bearer)
        self.assertEqual(self.count("throttle_events", "scope IN ('post_submit','media_upload',"
                                                       "'report:account')"), 0)

    def test_leaving_the_community_does_the_same_and_keeps_the_account(self):
        status, body = self.req("DELETE", "/v1/social/profile", token=self.bearer)
        self.assertEqual(status, 200, body)
        self.assertFalse(body["joined"])
        for table in ("authors", "social_profiles", "posts", "post_media", "statements"):
            self.assertEqual(self.count(table), 0, table)
        self.assertEqual(self.media_files(), [])
        self.assertEqual(self.count("users"), 1)
        self.assertEqual(self.count("moderation_events", "author_id IS NOT NULL"), 0)
        self.assertEqual(self.req("GET", f"/v1/showcase/posts/{self.post}")[0], 410)

    def test_a_filed_notice_keeps_its_status_without_the_reporter(self):
        rita = self.register_account("rita@example.com")
        status, body = self.req("POST", "/v1/reports", {
            "target_type": "post", "target_id": self.post, "category": "not_food",
            "explanation": "Looks odd to me.", "good_faith": True}, token=rita)
        self.assertEqual(status, 200, body)
        web = self.req("POST", "/v1/reports", {
            "target_type": "post", "target_id": self.post, "category": "other",
            "explanation": "Web notice.", "name": "Rita R", "email": "rita@example.com",
            "good_faith": True})[1]["id"]
        self.assertEqual(len(self.req("GET", "/v1/account/export", token=rita)[1]["community"]
                             ["notices_filed"]), 2)
        self.assertEqual(self.erase(rita)[0], 200)
        with self.app._connect() as conn:
            rows = conn.execute("SELECT * FROM notices ORDER BY id").fetchall()
        self.assertEqual(len(rows), 2)
        for row in rows:
            self.assertEqual((row["status"], row["reporter_author_id"], row["reporter_name"],
                              row["reporter_email"], row["explanation"]),
                             ("open", None, None, None, None))
        self.assertEqual(web, rows[1]["id"])
        self.assertEqual(self.count("throttle_events", "key LIKE 'u%'"), 0)

    def test_notices_about_an_erased_post_lose_its_snapshot(self):
        self.req("POST", "/v1/reports", {
            "target_type": "post", "target_id": self.post, "category": "not_food",
            "explanation": "x", "name": "R", "email": "r@example.com", "good_faith": True})
        self.erase(self.bearer)
        with self.app._connect() as conn:
            row = conn.execute("SELECT snapshot FROM notices").fetchone()
        wrapper = json.loads(self.app._open_text(row["snapshot"], "notice:1:snapshot"))
        self.assertIsNone(wrapper["target"])
        self.assertEqual(wrapper["lang"], "en")

    def test_a_rolled_back_erasure_keeps_the_files(self):
        before = self.media_files()
        self.assertTrue(before)
        conn = self.app._connect()
        conn.row_factory = __import__("sqlite3").Row
        author = conn.execute("SELECT id FROM authors").fetchone()["id"]
        self.assertTrue(self.app._erase_author(conn, author))
        conn.rollback()
        conn.close()
        self.assertEqual(self.media_files(), before)
        self.assertEqual((self.count("posts"), self.count("post_media"), self.count("authors")), (1, 1, 1))

    def test_an_erased_handle_can_be_claimed_without_inheriting_old_notices(self):
        status, body = self.req("POST", "/v1/reports", {
            "target_type": "profile", "target_id": "mike", "category": "other", "explanation": "x",
            "name": "R", "email": "r@example.com", "good_faith": True})
        self.assertEqual(status, 200, body)
        self.erase(self.bearer)
        with self.app._connect() as conn:
            target = conn.execute("SELECT target_id FROM notices").fetchone()[0]
        self.assertRegex(target, r"^erased:[0-9a-f]{16}$")
        newcomer, admin_token = self.make_admin("admin2@example.com")
        self.join(newcomer, handle="mike", name="Mike II")
        status, body = self.req("POST", f"/v1/admin/notices/{body['id']}/decision",
                                {"outcome": "dismissed"}, token=admin_token)
        self.assertEqual(status, 200, body)
        with self.app._connect() as conn:
            event = conn.execute("SELECT author_id FROM moderation_events "
                                 "WHERE action='notice_decided'").fetchone()
        self.assertIsNone(event[0])


if __name__ == "__main__":
    unittest.main()
