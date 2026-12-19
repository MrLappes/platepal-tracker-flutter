import re
import sqlite3
import unittest
import urllib.request
from datetime import timedelta

from base import FakeMailer, ServerTestCase

CHAT = {"messages": [{"role": "user", "content": "hi"}]}


class VerificationTests(ServerTestCase):
    ENV_EXTRA = {"PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION": "1"}

    def setUp(self):
        super().setUp()
        self.app.mailer = FakeMailer()

    def register(self, email="new@example.com", **extra):
        body = {"email": email, "password": "password123", **extra}
        status, reg = self.req("POST", "/v1/auth/register", body)
        self.assertEqual(status, 200, reg)
        return reg["token"], reg

    def mail_parts(self, index=-1):
        to, subject, body = self.app.mailer.mails[index]
        code = re.search(r"code: (\d{6})", body).group(1)
        link = re.search(r"(https?://\S+)", body).group(1)
        return to, code, link

    def fetch(self, url):
        request = urllib.request.Request(url.replace("https://tracker.plate-pal.de",
                                                     f"http://127.0.0.1:{self.server_port}"))
        try:
            with urllib.request.urlopen(request, timeout=5) as response:
                return response.status, dict(response.headers), response.read().decode()
        except urllib.error.HTTPError as error:
            return error.code, dict(error.headers), error.read().decode()

    def test_registration_sends_mail_and_blocks_chat_until_verified(self):
        token, reg = self.register()
        self.assertFalse(reg["account"]["email_verified"])
        self.assertEqual(len(self.app.mailer.mails), 1)
        to, code, link = self.mail_parts()
        self.assertEqual(to, "new@example.com")
        status, body = self.req("POST", "/v1/chat/completions", CHAT, token=token)
        self.assertEqual(status, 403)
        self.assertEqual(body["error"]["code"], "platepal_email_unverified")
        _, me = self.req("GET", "/v1/auth/me", token=token)
        self.assertIs(me["email_verified"], False)
        status, body = self.req("POST", "/v1/auth/verify-email", {"code": code}, token=token)
        self.assertEqual((status, body), (200, {"email_verified": True}))
        _, usage = self.req("GET", "/v1/usage", token=token)
        self.assertIs(usage["email_verified"], True)
        self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=token)[0], 200)

    def test_code_and_link_hashed_at_rest(self):
        token, _ = self.register()
        _, code, link = self.mail_parts()
        link_token = link.split("token=")[1]
        with sqlite3.connect(self.app.db_path) as conn:
            rows = conn.execute("SELECT kind, token_hash FROM email_tokens").fetchall()
        self.assertEqual({r[0] for r in rows}, {"verify_code", "verify_link"})
        for _, token_hash in rows:
            self.assertNotIn(code, token_hash)
            self.assertNotIn(link_token, token_hash)
            self.assertEqual(len(token_hash), 64)

    def test_link_verifies_and_is_replay_safe(self):
        token, _ = self.register()
        _, _, link = self.mail_parts()
        status, headers, html = self.fetch(link + "&lang=en")
        self.assertEqual(status, 200)
        self.assertIn("Email confirmed", html)
        self.assertIn("default-src 'none'", headers["Content-Security-Policy"])
        self.assertEqual(self.fetch(link + "&lang=de")[2].count("E-Mail bestätigt"), 2)  # title + heading
        self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=token)[0], 200)

    def test_wrong_code_and_attempt_limit(self):
        token, _ = self.register()
        _, code, _ = self.mail_parts()
        wrong = "000000" if code != "000000" else "111111"
        for _ in range(5):
            status, body = self.req("POST", "/v1/auth/verify-email", {"code": wrong}, token=token)
            self.assertEqual(status, 400)
        # five wrong attempts burn the code: even the right one fails now
        status, body = self.req("POST", "/v1/auth/verify-email", {"code": code}, token=token)
        self.assertEqual(status, 400)
        self.assertEqual(body["error"]["code"], "platepal_invalid_verification_code")
        self.assertEqual(self.req("POST", "/v1/auth/verify-email/request", {}, token=token)[0], 200)
        _, new_code, _ = self.mail_parts()
        self.assertEqual(self.req("POST", "/v1/auth/verify-email", {"code": new_code}, token=token)[0], 200)

    def test_expired_after_24_hours(self):
        token, _ = self.register()
        _, code, link = self.mail_parts()
        from datetime import datetime, timezone
        later = datetime.now(timezone.utc) + timedelta(hours=25)
        self.app.clock = lambda: later
        # session idle limits are 30 days so the session itself is fine
        status, _ = self.req("POST", "/v1/auth/verify-email", {"code": code}, token=token)
        self.assertEqual(status, 400)
        self.assertEqual(self.fetch(link)[0], 400)

    def test_request_throttle_five_per_day(self):
        token, _ = self.register()
        statuses = [self.req("POST", "/v1/auth/verify-email/request", {}, token=token)[0]
                    for _ in range(6)]
        self.assertEqual(statuses, [200] * 5 + [429])

    def test_bad_link_token(self):
        self.assertEqual(self.fetch("https://tracker.plate-pal.de/v1/auth/verify-email?token=nope")[0], 400)
        self.assertEqual(self.fetch("https://tracker.plate-pal.de/v1/auth/verify-email")[0], 400)

    def test_terms_and_age_stored(self):
        token, _ = self.register("terms@example.com", accepted_terms_version="2026-12-19",
                                 age_confirmed=True)
        with sqlite3.connect(self.app.db_path) as conn:
            row = conn.execute("SELECT terms_version, terms_accepted_at, age_confirmed FROM users").fetchone()
        self.assertEqual(row[0], "2026-12-19")
        self.assertTrue(row[1])
        self.assertEqual(row[2], 1)
        status, body = self.req("POST", "/v1/auth/register", {
            "email": "bad@example.com", "password": "password123", "age_confirmed": "yes"})
        self.assertEqual(status, 400)

    def test_old_clients_register_without_new_fields(self):
        token, reg = self.register("old@example.com")
        with sqlite3.connect(self.app.db_path) as conn:
            row = conn.execute("SELECT terms_version, age_confirmed FROM users WHERE email='old@example.com'").fetchone()
        self.assertEqual(row, (None, None))

    def test_flag_off_allows_chat_without_verification(self):
        self.app.require_email_verification = False
        token, _ = self.register()
        self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=token)[0], 200)

    def test_registration_survives_mail_failure(self):
        def boom(*args):
            raise RuntimeError("smtp down")
        self.app.mailer.send_mail = boom
        token, reg = self.register("mailfail@example.com")
        self.assertTrue(token)

    def test_unconfigured_mailer_gives_503_on_request(self):
        self.app.mailer.configured = False
        token, _ = self.register("nomail@example.com")
        status, body = self.req("POST", "/v1/auth/verify-email/request", {}, token=token)
        self.assertEqual((status, body["error"]["code"]), (503, "platepal_mail_unavailable"))


if __name__ == "__main__":
    unittest.main()
