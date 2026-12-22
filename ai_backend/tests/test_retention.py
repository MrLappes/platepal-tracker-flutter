import os
import sqlite3
import unittest
from datetime import datetime, timedelta, timezone

from base import FakeMailer, ServerTestCase, ShowcaseTestCase

NOW = datetime(2026, 12, 19, 12, 0, tzinfo=timezone.utc)


def iso(dt):
    return dt.replace(microsecond=0).isoformat().replace("+00:00", "Z")


class RetentionTests(ServerTestCase):
    def setUp(self):
        super().setUp()
        self.app.clock = lambda: NOW
        self.app.mailer = FakeMailer()

    def db(self):
        return sqlite3.connect(self.app.db_path)

    def count(self, table):
        with self.db() as conn:
            return conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]

    def test_ledger_13_months_reports_6_months(self):
        with self.db() as conn:
            for month in ("2025-10", "2025-11", "2026-12"):
                conn.execute("INSERT INTO usage_ledger VALUES (?,?,?,?)", ("k" + month, month, 1.0, "x"))
            conn.commit()
        token = self.register_account("rep@example.com")
        self.req("POST", "/v1/ai/report", {"category": "other"}, token=token)
        self.req("POST", "/v1/ai/report", {"category": "other"}, token=token)
        with self.db() as conn:
            conn.execute("UPDATE ai_reports SET created_at=? WHERE rowid=1", (iso(NOW - timedelta(days=190)),))
            conn.commit()
        counts = self.app.run_retention()
        self.assertEqual(counts["ledger"], 1)  # only 2025-10 is older than 13 months
        self.assertEqual(counts["reports"], 1)
        self.assertEqual(self.count("usage_ledger"), 2)
        self.assertEqual(self.count("ai_reports"), 1)

    def test_tokens_throttles_and_registration_log(self):
        self.register_account("tok@example.com")
        with self.db() as conn:
            conn.execute("UPDATE email_tokens SET expires_at=?", (iso(NOW - timedelta(minutes=1)),))
            conn.execute("INSERT INTO throttle_events(scope,key,ts) VALUES ('x','y',?)",
                         ((NOW - timedelta(days=3)).timestamp(),))
            conn.execute("UPDATE registration_log SET ts=?", (iso(NOW - timedelta(days=9)),))
            conn.commit()
        counts = self.app.run_retention()
        self.assertGreaterEqual(counts["email_tokens"], 1)
        self.assertEqual(self.count("email_tokens"), 0)
        self.assertEqual(counts["throttle_events"], 1)
        self.assertEqual(counts["registration_log"], 1)

    def test_fresh_data_is_kept(self):
        self.register_account("keep@example.com")
        self.app.run_retention()
        self.assertEqual(self.count("users"), 1)

    def test_inactive_account_gets_notice_then_deletion(self):
        token = self.register_account("sleepy@example.com")
        old = NOW - timedelta(days=705)
        with self.db() as conn:
            conn.execute("UPDATE users SET last_active_at=?", (iso(old),))
            conn.commit()
        counts = self.app.run_retention()
        self.assertEqual(counts["inactive_notified"], 1)
        self.assertEqual(counts["inactive_deleted"], 0)
        self.assertEqual(self.app.mailer.mails[-1][0], "sleepy@example.com")
        with self.db() as conn:
            self.assertIsNotNone(conn.execute("SELECT inactivity_notice_at FROM users").fetchone()[0])
        self.assertEqual(self.app.run_retention()["inactive_notified"], 0)  # only once
        # 24 months inactive but notice younger than 30 days: not deleted yet
        with self.db() as conn:
            conn.execute("UPDATE users SET last_active_at=?, inactivity_notice_at=?",
                         (iso(NOW - timedelta(days=731)), iso(NOW - timedelta(days=5))))
            conn.commit()
        self.assertEqual(self.app.run_retention()["inactive_deleted"], 0)
        with self.db() as conn:
            conn.execute("UPDATE users SET inactivity_notice_at=?", (iso(NOW - timedelta(days=31)),))
            conn.commit()
        self.assertEqual(self.app.run_retention()["inactive_deleted"], 1)
        self.assertEqual(self.count("users"), 0)

    def test_activity_after_notice_clears_it(self):
        token = self.register_account("back@example.com")
        with self.db() as conn:
            conn.execute("UPDATE users SET last_active_at=?, inactivity_notice_at=?",
                         (iso(NOW - timedelta(days=710)), iso(NOW - timedelta(days=2))))
            conn.commit()
        # a sign-in is activity
        self.app.login_failure_limit = 100
        status, _ = self.req("POST", "/v1/auth/login", {"email": "back@example.com", "password": "password123"})
        self.assertEqual(status, 200)
        # session touch updates last_active_at
        token = self.req("POST", "/v1/auth/login", {"email": "back@example.com", "password": "password123"})[1]["token"]
        self.req("GET", "/v1/auth/me", token=token)
        with self.db() as conn:
            active, notice = conn.execute("SELECT last_active_at, inactivity_notice_at FROM users").fetchone()
        self.assertEqual(active, iso(NOW))
        self.assertIsNone(notice)

    def test_without_mailer_deleted_after_24_months_directly(self):
        self.app.mailer = FakeMailer()
        self.app.mailer.configured = False
        self.register_account("nomail@example.com")
        with self.db() as conn:
            conn.execute("UPDATE users SET last_active_at=?", (iso(NOW - timedelta(days=731)),))
            conn.commit()
        counts = self.app.run_retention()
        self.assertEqual((counts["inactive_notified"], counts["inactive_deleted"]), (0, 1))
        self.assertEqual(self.count("usage_ledger"), 0)

    def test_deleted_inactive_account_keeps_pseudonymous_ledger(self):
        token = self.register_account("ledger@example.com")
        self.req("POST", "/v1/chat/completions", {"messages": [{"role": "user", "content": "hi"}]}, token=token)
        self.app.mailer.configured = False
        with self.db() as conn:
            conn.execute("UPDATE users SET last_active_at=?", (iso(NOW - timedelta(days=800)),))
            conn.commit()
        self.app.run_retention()
        self.assertEqual(self.count("usage_ledger"), 1)

    def test_month_offset_helper(self):
        self.assertEqual(self.app._month_offset(NOW, 13), "2025-11")
        self.assertEqual(self.app._month_offset(datetime(2026, 1, 5, tzinfo=timezone.utc), 13), "2024-12")


class CommunityRetentionTests(ShowcaseTestCase):
    def setUp(self):
        super().setUp()
        self.now = NOW
        self.bearer, self.admin_token = self.make_admin()
        self.join(self.bearer)

    def later(self, **delta):
        self.now = NOW + timedelta(**delta)

    def files(self):
        return sorted(p for p in self.app.media_dir.rglob("*") if p.is_file())

    def age_files(self):
        for path in self.files():
            os.utime(path, (0, 0))

    def test_orphan_upload_goes_after_24_hours(self):
        self.upload_image(self.bearer)
        self.later(hours=23)
        self.assertEqual(self.app.run_retention()["media_orphans"], 0)
        self.assertEqual((self.count("post_media"), len(self.files())), (1, 3))
        self.later(hours=25)
        self.assertEqual(self.app.run_retention()["media_orphans"], 1)
        self.assertEqual((self.count("post_media"), len(self.files())), (0, 0))

    def test_attached_upload_is_never_an_orphan(self):
        post = self.submit(self.bearer)["id"]
        self.later(days=3)
        self.assertEqual(self.app.run_retention()["media_orphans"], 0)
        self.assertEqual(self.count("post_media", f"post_id='{post}'"), 1)

    def test_files_without_a_row_go_but_not_fresh_ones(self):
        self.upload_image(self.bearer)
        stray = self.app.media_dir / "ab" / ("a" * 22 + "_full.enc")
        stray.parent.mkdir(exist_ok=True)
        stray.write_bytes(b"x")
        tmp = self.app.media_dir / "ab" / ("b" * 22 + "_card.1234.tmp")
        tmp.write_bytes(b"x")
        self.later(minutes=1)
        os.utime(stray, (NOW.timestamp() - 7200,) * 2)  # two hours old; the tmp file is fresh
        os.utime(tmp, (NOW.timestamp(),) * 2)
        counts = self.app.run_retention()
        self.assertEqual(counts["media_files"], 1)
        self.assertFalse(stray.exists())
        self.assertTrue(tmp.exists())
        self.assertEqual(len(self.files()), 4)

    def test_public_file_of_a_post_that_is_not_published_goes(self):
        post = self.submit(self.bearer)["id"]
        self.approve(self.admin_token, post)
        media = self.app.media_dir
        plain = [p for p in self.files() if not p.name.endswith(".enc")]
        self.assertEqual(len(plain), 3)
        self.age_files()
        self.assertEqual(self.app.run_retention()["public_strays"], 0)  # published: kept
        with self.app._connect() as conn:  # a crash between the commit and the unpublish
            conn.execute("UPDATE posts SET status='removed', closed_at=?", (NOW.isoformat(),))
            conn.commit()
        self.assertEqual(self.app.run_retention()["public_strays"], 3)
        self.assertEqual([p for p in self.files() if not p.name.endswith(".enc")], [])
        self.assertEqual(len(self.files()), 3)

    def reject(self):
        post = self.submit(self.bearer)["id"]
        status, body = self.decide(self.admin_token, post, "reject", reason_code="not_food")
        self.assertEqual(status, 200, body)
        return post

    def test_rejected_content_goes_after_6_months(self):
        post = self.reject()
        self.later(days=150)
        self.assertEqual(self.app.run_retention()["closed_posts"], 0)
        self.assertEqual(self.count("posts"), 1)
        self.later(days=186)  # 6 months and a day
        self.assertEqual(self.app.run_retention()["closed_posts"], 1)
        self.assertEqual((self.count("posts"), self.count("post_media"), len(self.files())), (0, 0, 0))
        self.assertGreater(self.count("moderation_events", f"post_id='{post}'"), 0)

    def test_model_scan_notes_go_with_the_rejected_post(self):
        post = self.reject()
        with self.app._connect() as conn:
            conn.execute("INSERT INTO moderation_events(post_id, author_id, actor, action, note, model, "
                         "created_at) VALUES (?, 1, 'llm', 'scan_result', 'quotes the recipe', 'm', ?)",
                         (post, iso(NOW)))
            conn.commit()
        self.later(days=186)
        self.assertEqual(self.app.run_retention()["closed_posts"], 1)
        self.assertEqual(self.count("moderation_events", f"post_id='{post}' AND note IS NOT NULL "
                                                         "AND model IS NOT NULL"), 0)
        self.assertEqual(self.count("moderation_events", f"post_id='{post}' AND action='scan_result'"), 1)

    def test_published_content_is_kept(self):
        post = self.submit(self.bearer)["id"]
        self.approve(self.admin_token, post)
        self.later(days=400)
        self.assertEqual(self.app.run_retention()["closed_posts"], 0)
        self.assertEqual(self.count("posts"), 1)

    def file_notice(self, **over):
        post = self.submit(self.bearer)["id"]
        self.approve(self.admin_token, post)
        status, body = self.req("POST", "/v1/reports", {
            "target_type": "post", "target_id": post, "category": "other", "explanation": "x",
            "name": "Rita", "email": "rita@example.com", "good_faith": True, **over})
        self.assertEqual(status, 200, body)
        with self.app._connect() as conn:
            conn.execute("UPDATE notices SET status='dismissed', decided_at=?", (iso(NOW),))
            conn.commit()

    def test_reporter_fields_cleared_after_6_months_and_notice_after_12(self):
        self.file_notice()
        self.later(days=170)
        counts = self.app.run_retention()
        self.assertEqual((counts["notice_reporters"], counts["notices"]), (0, 0))
        self.later(days=186)
        counts = self.app.run_retention()
        self.assertEqual((counts["notice_reporters"], counts["notices"]), (1, 0))
        with self.app._connect() as conn:
            row = conn.execute("SELECT * FROM notices").fetchone()
        self.assertEqual((row["reporter_name"], row["reporter_email"], row["status"]),
                         (None, None, "dismissed"))
        self.assertEqual(self.app.run_retention()["notice_reporters"], 0)
        self.later(days=367)
        self.assertEqual(self.app.run_retention()["notices"], 1)
        self.assertEqual(self.count("notices"), 0)

    def test_decision_log_kept_for_3_years(self):
        self.reject()
        before = self.count("moderation_events")
        self.later(days=3 * 365 - 2)
        self.assertEqual(self.app.run_retention()["events"], 0)
        self.assertEqual(self.count("moderation_events"), before)
        self.assertEqual(self.count("statements"), 1)
        self.later(days=3 * 365 + 3)
        self.assertEqual(self.app.run_retention()["events"], before)
        self.assertEqual((self.count("moderation_events"), self.count("statements")), (0, 0))

    def test_expired_admin_sessions_go(self):
        self.assertEqual(self.count("admin_sessions"), 1)
        self.later(minutes=20)
        self.assertEqual(self.app.run_retention()["admin_sessions"], 0)
        self.later(minutes=31)
        self.assertEqual(self.app.run_retention()["admin_sessions"], 1)

    def test_closed_month_collapses_into_one_number(self):
        with self.app._connect() as conn:
            conn.executemany("INSERT INTO showcase_visits VALUES ('2026-12', ?)", [("a",), ("b",), ("c",)])
            conn.execute("INSERT INTO showcase_visits VALUES ('2027-01', 'd')")
            conn.commit()
        self.now = datetime(2027, 1, 3, 12, 0, tzinfo=timezone.utc)
        self.assertEqual(self.app.run_retention()["visits"], 3)
        with self.app._connect() as conn:
            self.assertEqual([tuple(r) for r in conn.execute("SELECT month, recipients FROM showcase_stats")],
                             [("2026-12", 3)])
        self.assertEqual(self.count("showcase_visits"), 1)
        self.assertEqual(self.app.run_retention()["visits"], 0)

    def test_decided_complaints_go_after_12_months(self):
        self.reject()
        with self.app._connect() as conn:
            event = conn.execute("SELECT id FROM moderation_events LIMIT 1").fetchone()[0]
            conn.execute("INSERT INTO complaints(kind, event_id, text, status, created_at, decided_at) "
                         "VALUES ('statement', ?, 'x', 'upheld', ?, ?)", (event, iso(NOW), iso(NOW)))
            conn.execute("INSERT INTO complaints(kind, event_id, text, status, created_at) "
                         "VALUES ('statement', ?, 'open', 'open', ?)", (event, iso(NOW)))
            conn.commit()
        self.later(days=360)
        self.assertEqual(self.app.run_retention()["complaints"], 0)
        self.later(days=367)
        self.assertEqual(self.app.run_retention()["complaints"], 1)
        self.assertEqual(self.count("complaints"), 1)  # the open one stays

    def test_a_rolled_back_retention_keeps_the_files(self):
        self.reject()
        self.later(days=190)
        conn = self.app._connect()
        conn.row_factory = sqlite3.Row
        doomed = []
        self.assertEqual(self.app.social_retention(conn, self.now, doomed)["closed_posts"], 1)
        conn.rollback()
        conn.close()
        self.assertEqual(len(self.files()), 3)
        self.assertEqual(self.count("posts"), 1)


if __name__ == "__main__":
    unittest.main()
