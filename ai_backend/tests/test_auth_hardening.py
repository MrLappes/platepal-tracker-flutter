import hashlib
import sqlite3
import unittest
import urllib.request

from base import PRODUCTION_SCRYPT_N, FakeClient, FakeMailer, ServerTestCase
from server import (PriceBook, TrackerAIApp, hash_password, password_needs_rehash,
                    verify_password)


def legacy_pbkdf2(password, iterations=120_000):
    salt = bytes(range(16))
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, iterations)
    return f"pbkdf2_sha256${iterations}${salt.hex()}${digest.hex()}"


class PasswordHashTests(ServerTestCase):
    def test_scrypt_hash_format_and_verify(self):
        import server
        self.assertEqual(PRODUCTION_SCRYPT_N, 2 ** 15)
        server.SCRYPT_N = PRODUCTION_SCRYPT_N
        self.addCleanup(setattr, server, "SCRYPT_N", 2 ** 10)
        stored = hash_password("correct horse")
        self.assertTrue(stored.startswith("scrypt$32768$8$1$"))
        self.assertTrue(verify_password("correct horse", stored))
        self.assertFalse(verify_password("wrong", stored))
        self.assertFalse(password_needs_rehash(stored))

    def test_legacy_pbkdf2_still_verifies_and_is_rehashed_on_login(self):
        self.register_account("legacy@example.com", "password123")
        legacy = legacy_pbkdf2("password123")
        with sqlite3.connect(self.app.db_path) as conn:
            conn.execute("UPDATE users SET password_hash=?", (legacy,))
            conn.commit()
        self.assertTrue(password_needs_rehash(legacy))
        status, _ = self.req("POST", "/v1/auth/login", {
            "email": "legacy@example.com", "password": "password123"})
        self.assertEqual(status, 200)
        with sqlite3.connect(self.app.db_path) as conn:
            stored = conn.execute("SELECT password_hash FROM users").fetchone()[0]
        self.assertTrue(stored.startswith("scrypt$"))
        status, _ = self.req("POST", "/v1/auth/login", {
            "email": "legacy@example.com", "password": "password123"})
        self.assertEqual(status, 200)

    def test_malformed_hash_is_rejected_not_crashing(self):
        for bad in ("", None, "scrypt$x", "scrypt$99999999$8$1$00$00", "pbkdf2_sha256$1$zz$zz"):
            self.assertFalse(verify_password("x", bad))


class ThrottleTests(ServerTestCase):
    ENV_EXTRA = {"PLATEPAL_TRACKER_LOGIN_EMAIL_FAILURE_LIMIT": "3"}

    def test_email_throttle_applies_across_ips_and_survives_restart(self):
        self.register_account("victim@example.com")
        for i in range(3):
            status, _ = self.req("POST", "/v1/auth/login", {
                "email": "victim@example.com", "password": "nope-nope"},
                headers={"X-Forwarded-For": f"7.7.7.{i}"})
            self.assertEqual(status, 401)
        status, body = self.req("POST", "/v1/auth/login", {
            "email": "victim@example.com", "password": "password123"},
            headers={"X-Forwarded-For": "7.7.7.99"})
        self.assertEqual(status, 429)
        # a restarted process sees the same persisted counters
        reborn = TrackerAIApp(self.root, env={
            "OPENROUTER_API_KEY": "k", "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name,
            "PLATEPAL_TRACKER_LOGIN_EMAIL_FAILURE_LIMIT": "3"},
            client=FakeClient(), price_book=PriceBook({}))
        with self.assertRaises(Exception) as ctx:
            reborn.auth_login({"email": "victim@example.com", "password": "password123"}, "8.8.8.8")
        self.assertEqual(ctx.exception.status, 429)

    def test_throttle_table_holds_no_plain_email_or_ip(self):
        self.register_account("secret-person@example.com")
        self.req("POST", "/v1/auth/login", {"email": "secret-person@example.com", "password": "bad-pass-1"},
                 headers={"X-Forwarded-For": "5.6.7.8"})
        with sqlite3.connect(self.app.db_path) as conn:
            rows = conn.execute("SELECT scope, key FROM throttle_events").fetchall()
        self.assertTrue(rows)
        for scope, key in rows:
            self.assertNotIn("secret-person", key)
            self.assertNotIn("5.6.7.8", key)

    def test_forgot_password_throttled_per_email_silently(self):
        self.app.mailer = FakeMailer()
        self.register_account("forgot@example.com")
        for i in range(5):
            status, body = self.req("POST", "/v1/auth/password/forgot",
                                    {"email": "forgot@example.com"},
                                    headers={"X-Forwarded-For": f"4.4.4.{i}"})
            self.assertEqual(status, 200, body)
        self.assertEqual(len(self.app.mailer.sent), 3)

    def test_reset_attempts_throttled_per_email(self):
        self.app.mailer = FakeMailer()
        self.register_account("reset@example.com")
        codes = []
        for i in range(11):
            status, body = self.req("POST", "/v1/auth/password/reset", {
                "email": "reset@example.com", "code": f"bad{i}", "new_password": "newpassword1"},
                headers={"X-Forwarded-For": f"3.3.3.{i}"})
            codes.append(status)
        self.assertEqual(codes[:10], [400] * 10)
        self.assertEqual(codes[10], 429)


class HeaderTests(ServerTestCase):
    ENV_EXTRA = {"PLATEPAL_TRACKER_ADMIN_TOKEN": "a" * 32, "PLATEPAL_TRACKER_CORS_ORIGINS": "https://app.example"}

    def fetch(self, method, path, headers=None, data=None):
        request = urllib.request.Request(f"http://127.0.0.1:{self.server_port}{path}",
                                         method=method, data=data)
        for key, value in (headers or {}).items():
            request.add_header(key, value)
        try:
            with urllib.request.urlopen(request, timeout=5) as response:
                return response.status, dict(response.headers), response.read()
        except urllib.error.HTTPError as error:
            return error.code, dict(error.headers), error.read()

    def test_security_headers_and_generic_server(self):
        status, headers, body = self.fetch("GET", "/healthz")
        self.assertEqual(headers["Server"], "PlatePal")
        self.assertEqual(headers["X-Content-Type-Options"], "nosniff")
        self.assertEqual(headers["Referrer-Policy"], "no-referrer")
        self.assertIn("max-age=", headers["Strict-Transport-Security"])
        self.assertNotIn("Access-Control-Allow-Origin", headers)
        self.assertNotIn("Python", headers["Server"])

    def test_no_wildcard_cors(self):
        _, headers, _ = self.fetch("GET", "/healthz", {"Origin": "https://evil.example"})
        self.assertNotIn("Access-Control-Allow-Origin", headers)
        _, headers, _ = self.fetch("GET", "/healthz", {"Origin": "https://app.example"})
        self.assertEqual(headers["Access-Control-Allow-Origin"], "https://app.example")
        _, headers, _ = self.fetch("OPTIONS", "/v1/chat/completions", {"Origin": "https://plate-pal.de"})
        self.assertNotIn("Access-Control-Allow-Origin", headers)
        _, headers, _ = self.fetch("OPTIONS", "/v1/auth/delete-request", {"Origin": "https://plate-pal.de"})
        self.assertEqual(headers["Access-Control-Allow-Origin"], "https://plate-pal.de")

    def test_healthz_details_need_admin_token(self):
        _, _, body = self.fetch("GET", "/healthz")
        self.assertEqual(body, b'{"status": "ok"}')
        _, _, body = self.fetch("GET", "/healthz", {"Authorization": "Bearer wrong"})
        self.assertEqual(body, b'{"status": "ok"}')
        _, _, body = self.fetch("GET", "/healthz", {"Authorization": "Bearer " + "a" * 32})
        self.assertIn(b"openrouter_configured", body)


if __name__ == "__main__":
    unittest.main()
