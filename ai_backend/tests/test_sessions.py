import sqlite3
import unittest
from datetime import datetime, timedelta, timezone

from base import ServerTestCase


class SessionLifetimeTests(ServerTestCase):
    def setUp(self):
        super().setUp()
        self.now = datetime(2026, 12, 19, 12, 0, tzinfo=timezone.utc)
        self.app.clock = lambda: self.now

    def test_idle_session_expires_after_30_days(self):
        token = self.register_account("idle@example.com")
        self.now += timedelta(days=29)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=token)[0], 200)
        self.now += timedelta(days=29)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=token)[0], 200)
        self.now += timedelta(days=31)
        status, body = self.req("GET", "/v1/auth/me", token=token)
        self.assertEqual(status, 401)
        self.assertEqual(body["error"]["code"], "platepal_invalid_token")

    def test_session_expires_after_90_days_even_if_active(self):
        token = self.register_account("abs@example.com")
        for _ in range(3):
            self.now += timedelta(days=29)
            self.assertEqual(self.req("GET", "/v1/auth/me", token=token)[0], 200)
        self.now += timedelta(days=5)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=token)[0], 401)

    def test_oldest_session_is_revoked_beyond_ten(self):
        self.register_account("many@example.com")
        tokens = []
        for i in range(11):
            self.now += timedelta(seconds=1)
            status, body = self.req("POST", "/v1/auth/login", {
                "email": "many@example.com", "password": "password123"})
            self.assertEqual(status, 200)
            tokens.append(body["token"])
        with sqlite3.connect(self.app.db_path) as conn:
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM auth_sessions").fetchone()[0], 10)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=tokens[-1])[0], 200)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=tokens[0])[0], 401)

    def test_prune_removes_expired_sessions(self):
        self.register_account("prune@example.com")
        self.now += timedelta(days=45)
        self.assertEqual(self.app.prune_sessions(), 1)
        self.assertEqual(self.app.prune_sessions(), 0)


if __name__ == "__main__":
    unittest.main()
