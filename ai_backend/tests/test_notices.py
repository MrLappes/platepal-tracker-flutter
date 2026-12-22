import base64
import os
import subprocess
import sys
import unittest
from pathlib import Path

import pages
from base import BASE_ENV, ShowcaseTestCase


def report(post, **over):
    body = {"target_type": "post", "target_id": post, "category": "illegal_content",
            "explanation": "This post breaks the law.", "name": "Rita Reporter",
            "email": "rita@example.com", "good_faith": True, "lang": "en"}
    body.update(over)
    return {key: value for key, value in body.items() if value is not None}


class NoticeCase(ShowcaseTestCase):
    def setUp(self):
        super().setUp()
        self.bearer, self.admin_token, self.post = self.published_post()
        self.mailer.mails.clear()

    def send(self, body=None, ip="198.51.100.7", token=None):
        return self.req("POST", "/v1/reports", report(self.post) if body is None else body,
                        token=token, headers={"X-Forwarded-For": ip})

    def row(self, notice_id=1):
        with self.app._connect() as conn:
            return conn.execute("SELECT * FROM notices WHERE id=?", (notice_id,)).fetchone()


class ReportTests(NoticeCase):
    def test_web_notice_is_stored_sealed_and_acknowledged(self):
        status, body = self.send()
        self.assertEqual(status, 200, body)
        self.assertEqual(set(body), {"id", "received_at"})
        row = self.row(body["id"])
        self.assertTrue(row["reporter_email"].startswith("enc:v2:"))
        self.assertTrue(row["reporter_name"].startswith("enc:v2:"))
        self.assertTrue(row["snapshot"].startswith("enc:v2:"))
        self.assertEqual((row["status"], row["category"], row["target_id"]),
                         ("open", "illegal_content", self.post))
        recipients = [mail[0] for mail in self.mailer.mails]
        self.assertIn("rita@example.com", recipients)
        self.assertIn("admin@example.com", recipients)
        receipt = next(m for m in self.mailer.mails if m[0] == "rita@example.com")
        self.assertIn(str(body["id"]), receipt[2])
        alert = next(m for m in self.mailer.mails if m[0] == "admin@example.com")
        self.assertNotIn("Rita", alert[2])
        self.assertNotIn("breaks the law", alert[2])

    def test_the_raw_address_is_never_stored(self):
        self.send(ip="203.0.113.77")
        with self.app._connect() as conn:
            dump = "\n".join(str(tuple(r)) for t in ("notices", "throttle_events")
                             for r in conn.execute(f"SELECT * FROM {t}"))
        self.assertNotIn("203.0.113.77", dump)
        self.assertNotIn("rita@example.com", dump)

    def test_web_notice_needs_name_email_and_good_faith(self):
        for missing in ("name", "email", "good_faith"):
            status, body = self.send(report(self.post, **{missing: None}))
            self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_report"), missing)
        status, body = self.send(report(self.post, good_faith="yes"))
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_report"))
        status, body = self.send(report(self.post, good_faith=False))
        self.assertEqual(status, 400)
        status, body = self.send(report(self.post, email="not-an-email"))
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_report"))
        self.assertEqual(self.count("notices"), 0)

    def test_csam_notice_may_be_anonymous(self):
        status, body = self.send(report(self.post, name=None, email=None, csam=True))
        self.assertEqual(status, 200, body)
        row = self.row(body["id"])
        self.assertIsNone(row["reporter_email"])
        self.assertEqual(row["category"], "illegal_content")
        self.assertEqual([m[0] for m in self.mailer.mails], ["admin@example.com"])
        self.assertIn("URGENT", self.mailer.mails[0][1].upper())

    def test_app_notice_uses_the_account(self):
        other = self.register_account("viewer@example.com")
        status, body = self.send(report(self.post, name=None, email=None, good_faith=True), token=other)
        self.assertEqual(status, 200, body)
        row = self.row(body["id"])
        self.assertTrue(row["reporter_email"].startswith("enc:v2:"))
        self.assertEqual(self.app._open_text(row["reporter_email"], f"notice:{row['id']}:email"),
                         "viewer@example.com")
        self.assertIn("viewer@example.com", [m[0] for m in self.mailer.mails])

    def test_profile_target(self):
        with self.app._connect() as conn:
            public_id = conn.execute("SELECT public_id FROM authors").fetchone()[0]
        status, body = self.send(report(public_id, target_type="profile", category="personal_data"))
        self.assertEqual(status, 200, body)
        status, body = self.send(report("nobody", target_type="profile"))
        self.assertEqual((status, body["error"]["code"]), (404, "platepal_target_not_found"))

    def test_unknown_target(self):
        status, body = self.send(report("abcdefghijkl"))
        self.assertEqual((status, body["error"]["code"]), (404, "platepal_target_not_found"))
        pending = self.submit(self.bearer, dish_ref="second")["id"]
        status, other = self.send(report(pending))
        self.assertEqual((status, other), (404, body))
        status, body = self.send(report(self.post, target_type="comment"))
        self.assertEqual(status, 400)

    def test_explanation_limit_and_forbidden_characters(self):
        self.assertEqual(self.send(report(self.post, explanation="x" * 2000))[0], 200)
        self.assertEqual(self.send(report(self.post, explanation="x" * 2001))[0], 400)
        self.assertEqual(self.send(report(self.post, explanation="a\x00b"))[0], 400)
        self.assertEqual(self.send(report(self.post, explanation=["x"]))[0], 400)
        self.assertEqual(self.send(report(self.post, category="spam"))[0], 400)

    def test_limits(self):
        for n in range(5):
            self.assertEqual(self.send(report(self.post, email=f"r{n}@example.com"), ip="198.51.100.9")[0], 200)
        status, body = self.send(report(self.post, email="r9@example.com"), ip="198.51.100.9")
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_report_rate_limit"))
        for n in range(20):
            self.assertEqual(self.send(report(self.post), ip=f"192.0.2.{n + 1}")[0], 200, n)
        status, body = self.send(report(self.post), ip="192.0.2.99")
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_report_rate_limit"))
        viewer = self.register_account("viewer@example.com")
        for n in range(10):
            ip = f"192.0.3.{n + 1}"
            self.assertEqual(self.send(report(self.post, name=None, email=None), ip=ip, token=viewer)[0],
                             200, n)
        status, body = self.send(report(self.post, name=None, email=None), ip="192.0.3.99", token=viewer)
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_report_rate_limit"))

    def test_mail_language(self):
        self.send(report(self.post, lang="de"))
        self.assertEqual(self.mailer.mails[0][1] if self.mailer.mails[0][0] == "rita@example.com"
                         else self.mailer.mails[1][1], pages.notice_receipt_mail("de", 1)[0])
        self.assertNotEqual(pages.notice_receipt_mail("de", 1)[0], pages.notice_receipt_mail("en", 1)[0])
        self.assertEqual(pages.notice_receipt_mail("cs", 1), pages.notice_receipt_mail("en", 1))
        self.assertEqual(pages.notice_decision_mail("cs", "actioned", "2027-06-22T12:00:00Z"),
                         pages.notice_decision_mail("en", "actioned", "2027-06-22T12:00:00Z"))

    def test_notice_text_cannot_inject_mail_headers(self):
        status, _ = self.send(report(self.post, name="x\nBcc: a@b.de"))
        self.assertEqual(status, 400)
        status, _ = self.send(report(self.post, email="a@b.de\nBcc: c@d.de"))
        self.assertEqual(status, 400)
        self.assertEqual(self.count("notices"), 0)

    def test_the_site_may_call_it(self):
        status, headers, _ = self.raw("OPTIONS", "/v1/reports", headers={
            "Origin": "https://plate-pal.de", "Access-Control-Request-Method": "POST"})
        self.assertIn(status, (200, 204))
        self.assertEqual(headers.get("Access-Control-Allow-Origin"), "https://plate-pal.de")


class NoticeDecisionTests(NoticeCase):
    def notice(self, **over):
        status, body = self.send(report(self.post, **over))
        self.assertEqual(status, 200, body)
        return body["id"]

    def decide_notice(self, notice_id, **over):
        body = {"outcome": "actioned", "scope": "showcase", "reason_code": "illegal_content",
                "facts": "Checked."}
        body.update(over)
        return self.req("POST", f"/v1/admin/notices/{notice_id}/decision", body, token=self.admin_token)

    def events(self):
        with self.app._connect() as conn:
            return [r[0] for r in conn.execute("SELECT action FROM moderation_events ORDER BY id")]

    def test_list_needs_an_admin(self):
        self.assertEqual(self.req("GET", "/v1/admin/notices")[0], 401)
        self.assertEqual(self.req("GET", "/v1/admin/notices", token=self.bearer)[0], 401)
        self.assertEqual(self.req("POST", "/v1/admin/notices/1/decision", {}, token=self.bearer)[0], 401)

    def test_list_shows_the_reporter_and_the_snapshot(self):
        self.notice()
        status, body = self.req("GET", "/v1/admin/notices", token=self.admin_token)
        self.assertEqual(status, 200, body)
        item = body["notices"][0]
        self.assertEqual(item["reporter"], {"name": "Rita Reporter", "email": "rita@example.com"})
        self.assertEqual(item["snapshot"]["title"], "Linsen-Dal mit Reis")
        self.assertEqual((item["status"], item["target_id"]), ("open", self.post))

    def test_actioned_removes_the_post_and_tells_the_reporter(self):
        notice = self.notice()
        self.mailer.mails.clear()
        status, body = self.decide_notice(notice)
        self.assertEqual(status, 200, body)
        self.assertEqual(self.status_of(self.post), "removed")
        self.assertEqual(self.req("GET", f"/v1/showcase/posts/{self.post}")[0], 410)
        self.assertEqual(self.events()[-2:], ["removed", "notice_decided"])
        mail = self.mailer.mails[0]
        self.assertEqual(mail[0], "rita@example.com")
        self.assertIn("6 months", mail[2])
        self.assertIn(pages.CONTACT, mail[2])
        with self.app._connect() as conn:
            row = conn.execute("SELECT status, decision_event_id, decided_at FROM notices").fetchone()
            removed = conn.execute("SELECT id FROM moderation_events WHERE action='removed'").fetchone()[0]
        self.assertEqual((row[0], row[1]), ("actioned", removed))
        self.assertIsNotNone(row[2])

    def test_dismissed_keeps_the_post_and_still_names_redress(self):
        notice = self.notice()
        self.mailer.mails.clear()
        status, body = self.decide_notice(notice, outcome="dismissed", reason_code=None, facts=None)
        self.assertEqual(status, 200, body)
        self.assertEqual(self.status_of(self.post), "published")
        self.assertEqual(self.events()[-1], "notice_decided")
        mail = self.mailer.mails[0]
        self.assertIn("6 months", mail[2])
        self.assertIn(pages.CONTACT, mail[2])
        with self.app._connect() as conn:
            row = conn.execute("SELECT status, decision_event_id FROM notices").fetchone()
        self.assertEqual(row[0], "dismissed")
        self.assertIsNotNone(row[1])

    def test_actioned_on_a_post_that_is_already_gone_still_closes_the_notice(self):
        notice = self.notice()
        self.assertEqual(self.decide(self.admin_token, self.post, "remove", reason_code="not_food")[0], 200)
        self.assertEqual(self.decide_notice(notice)[0], 200)
        self.assertEqual(self.status_of(self.post), "removed")

    def test_a_bad_decision_changes_nothing(self):
        notice = self.notice()
        for body in ({"outcome": "maybe"}, {"outcome": "actioned"},
                     {"outcome": "actioned", "reason_code": "other"}):
            status, answer = self.req("POST", f"/v1/admin/notices/{notice}/decision", body,
                                      token=self.admin_token)
            self.assertEqual((status, answer["error"]["code"]), (400, "platepal_bad_decision"), body)
        self.assertEqual(self.status_of(self.post), "published")
        self.assertEqual(self.req("POST", "/v1/admin/notices/999/decision", {"outcome": "dismissed"},
                                  token=self.admin_token)[0], 404)

    def test_a_notice_is_decided_once(self):
        notice = self.notice()
        self.assertEqual(self.decide_notice(notice, outcome="dismissed")[0], 200)
        status, body = self.decide_notice(notice, outcome="dismissed")
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_already_decided"))

    def test_illegal_categories_sort_first(self):
        first = self.notice(category="duplicate")
        self.now = self.now.replace(minute=5)
        second = self.notice(category="hate_or_harassment", email="b@example.com")
        self.now = self.now.replace(minute=6)
        third = self.notice(category="illegal_content", email="c@example.com")
        self.now = self.now.replace(minute=7)
        fourth = self.notice(category="spam_or_ads", email="d@example.com")
        status, body = self.req("GET", "/v1/admin/notices", token=self.admin_token)
        self.assertEqual([n["id"] for n in body["notices"]], [second, third, first, fourth])

    def test_recorded_complaint_counts_in_transparency(self):
        notice = self.notice()
        self.decide_notice(notice)
        with self.app._connect() as conn:
            event = conn.execute("SELECT id FROM moderation_events WHERE action='removed'").fetchone()[0]
            admin_id = conn.execute("SELECT user_id FROM admin_accounts").fetchone()[0]
        complaint = self.app.complaint_record("author", event, "Please look again.")
        self.assertEqual(self.app.showcase_transparency()["complaints"]["open"], 1)
        self.app.complaint_decide(complaint, "reversed", "You are right.", admin_id)
        stats = self.app.showcase_transparency()
        self.assertEqual(stats["complaints"]["reversed"], 1)
        self.assertEqual(stats["complaints"]["open"], 0)
        self.assertEqual(self.status_of(self.post), "published")
        self.assertEqual(self.req("GET", f"/v1/showcase/posts/{self.post}")[0], 200)
        self.assertEqual(self.events()[-2:], ["restored", "complaint_decided"])
        self.assertIn("complaint_filed", self.events())

    def removed_event_ids(self):
        with self.app._connect() as conn:
            return [r[0] for r in conn.execute(
                "SELECT id FROM moderation_events WHERE action='removed' ORDER BY id")]

    def reverse(self, kind, event):
        with self.app._connect() as conn:
            admin_id = conn.execute("SELECT user_id FROM admin_accounts").fetchone()[0]
        complaint = self.app.complaint_record(kind, event, "Please look again.")
        self.app.complaint_decide(complaint, "reversed", "Checked.", admin_id)

    def test_a_reversed_reporter_complaint_does_not_restore_the_post(self):
        self.decide_notice(self.notice())
        self.reverse("reporter", self.removed_event_ids()[-1])
        self.assertEqual(self.status_of(self.post), "removed")
        self.assertNotIn("restored", self.events())
        self.assertEqual(self.count("complaints", "status='reversed'"), 1)

    def test_a_reversed_complaint_against_an_older_decision_does_not_restore(self):
        self.decide_notice(self.notice())
        old = self.removed_event_ids()[-1]
        self.assertEqual(self.decide(self.admin_token, self.post, "restore")[0], 200)
        self.assertEqual(self.decide(self.admin_token, self.post, "remove", reason_code="not_food")[0], 200)
        self.assertEqual(self.status_of(self.post), "removed")
        self.reverse("author", old)
        self.assertEqual(self.status_of(self.post), "removed")
        self.assertEqual(self.events().count("restored"), 1)

    def test_a_reversed_complaint_against_an_unrelated_event_does_not_restore(self):
        self.decide_notice(self.notice())
        with self.app._connect() as conn:
            filed = conn.execute("SELECT id FROM moderation_events WHERE action='approved' "
                                 "AND post_id=?", (self.post,)).fetchone()[0]
        self.reverse("author", filed)
        self.assertEqual(self.status_of(self.post), "removed")

    def test_a_bogus_admin_cannot_decide_a_complaint(self):
        self.decide_notice(self.notice())
        self.register_account("plain@example.com")
        with self.app._connect() as conn:
            event = conn.execute("SELECT id FROM moderation_events WHERE action='removed'").fetchone()[0]
            real = conn.execute("SELECT user_id FROM admin_accounts").fetchone()[0]
            plain = conn.execute("SELECT id FROM users WHERE id!=?", (real,)).fetchone()[0]
        complaint = self.app.complaint_record("reporter", event, "Restore it.")
        for bogus in (99999, plain):
            with self.assertRaises(self.app.APIError):
                self.app.complaint_decide(complaint, "reversed", "x", bogus)
        self.assertEqual(self.status_of(self.post), "removed")
        self.assertEqual(self.count("complaints", "status='open'"), 1)
        self.assertEqual(self.count("moderation_events", "action IN ('restored','complaint_decided')"), 0)

    def test_complaint_kind_and_length_follow_the_spec(self):
        self.decide_notice(self.notice())
        with self.app._connect() as conn:
            event = conn.execute("SELECT id FROM moderation_events WHERE action='removed'").fetchone()[0]
        with self.assertRaises(self.app.APIError):
            self.app.complaint_record("decision", event, "x")
        with self.assertRaises(self.app.APIError):
            self.app.complaint_record("author", event, "x" * 2001)
        self.app.complaint_record("author", event, "x" * 2000)

    def test_actioned_on_a_profile_is_refused(self):
        with self.app._connect() as conn:
            public_id = conn.execute("SELECT public_id FROM authors").fetchone()[0]
        notice = self.notice(target_type="profile", target_id=public_id, category="personal_data")
        status, body = self.decide_notice(notice)
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_decision"))
        self.assertEqual(self.count("notices", "status='open'"), 1)
        self.assertEqual(self.decide_notice(notice, outcome="dismissed")[0], 200)

    def test_the_mail_tells_what_actually_happened(self):
        notice = self.notice()
        self.assertEqual(self.decide(self.admin_token, self.post, "remove", reason_code="not_food")[0], 200)
        self.mailer.mails.clear()
        self.assertEqual(self.decide_notice(notice)[0], 200)
        text = self.mailer.mails[0][2]
        self.assertNotIn("We removed", text)
        self.assertIn("no longer published", text)
        self.assertEqual(self.count("moderation_events", "action='removed'"), 1)
    def test_an_upheld_complaint_changes_nothing_else(self):
        self.decide_notice(self.notice())
        with self.app._connect() as conn:
            event = conn.execute("SELECT id FROM moderation_events WHERE action='removed'").fetchone()[0]
            admin_id = conn.execute("SELECT user_id FROM admin_accounts").fetchone()[0]
        complaint = self.app.complaint_record("author", event, "Why?")
        self.app.complaint_decide(complaint, "upheld", "The decision stands.", admin_id)
        self.assertEqual(self.status_of(self.post), "removed")
        self.assertEqual(self.app.showcase_transparency()["complaints"]["upheld"], 1)
        with self.assertRaises(self.app.APIError):
            self.app.complaint_decide(complaint, "reversed", "again", admin_id)
        with self.assertRaises(self.app.APIError):
            self.app.complaint_decide(complaint, "maybe", "x", admin_id)
        with self.assertRaises(self.app.APIError):
            self.app.complaint_record("author", 99999, "no such event")


class ComplaintToolTests(ShowcaseTestCase):
    def test_the_tool_runs_without_shadowing_the_module(self):
        bearer, admin_token, post = self.published_post()
        self.assertEqual(self.decide(admin_token, post, "remove", reason_code="not_food")[0], 200)
        with self.app._connect() as conn:
            event = conn.execute("SELECT id FROM moderation_events WHERE action='removed'").fetchone()[0]
        tool = Path(__file__).resolve().parent.parent / "tools" / "moderation.py"
        env = {**os.environ, **BASE_ENV, "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name,
               "PLATEPAL_TRACKER_STORAGE_KEY": base64.urlsafe_b64encode(self.app._storage_key).decode()}

        def run(*args):
            return subprocess.run([sys.executable, str(tool), *args], env=env,
                                  capture_output=True, text=True, timeout=60)
        done = run("record-complaint", "--event", str(event), "--text", "It was food.")
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual(self.count("complaints", "status='open'"), 1)
        done = run("decide-complaint", "--id", "1", "--outcome", "reversed", "--answer", "Restored.")
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertEqual(self.status_of(post), "published")
        again = run("decide-complaint", "--id", "1", "--outcome", "upheld", "--answer", "No.")
        self.assertNotEqual(again.returncode, 0)
        self.assertNotIn("Traceback", again.stderr)


if __name__ == "__main__":
    unittest.main()
