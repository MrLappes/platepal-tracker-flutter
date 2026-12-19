import sqlite3
import unittest

from base import ServerTestCase


class LedgerTests(ServerTestCase):
    def spend(self, token):
        status, body = self.req("POST", "/v1/chat/completions", {
            "messages": [{"role": "user", "content": "hi"}]}, token=token)
        self.assertEqual(status, 200, body)

    def delete(self, token, password="password123"):
        status, body = self.req("POST", "/v1/auth/delete", {"password": password}, token=token)
        self.assertEqual(status, 200, body)

    def test_reregistration_inherits_same_month_spend(self):
        token = self.register_account("again@example.com")
        self.spend(token)
        _, usage = self.req("GET", "/v1/usage", token=token)
        spent = usage["used_usd"]
        self.assertGreater(spent, 0)
        self.delete(token)
        fresh = self.register_account("Again@Example.com")
        _, usage = self.req("GET", "/v1/usage", token=fresh)
        self.assertAlmostEqual(usage["used_usd"], spent, places=6)
        self.assertEqual(usage["request_count"], 0)
        self.assertAlmostEqual(usage["remaining_usd"], 2.0 - spent, places=6)

    def test_other_email_starts_clean(self):
        token = self.register_account("a@example.com")
        self.spend(token)
        self.delete(token)
        other = self.register_account("b@example.com")
        _, usage = self.req("GET", "/v1/usage", token=other)
        self.assertEqual(usage["used_usd"], 0.0)

    def test_repeated_delete_cycles_do_not_double_count(self):
        token = self.register_account("cycle@example.com")
        self.spend(token)
        _, usage = self.req("GET", "/v1/usage", token=token)
        spent = usage["used_usd"]
        for _ in range(3):
            self.delete(token)
            token = self.register_account("cycle@example.com")
        _, usage = self.req("GET", "/v1/usage", token=token)
        self.assertAlmostEqual(usage["used_usd"], spent, places=6)

    def test_ledger_stores_only_a_keyed_hash(self):
        token = self.register_account("pseudo@example.com")
        self.spend(token)
        self.delete(token)
        with sqlite3.connect(self.app.db_path) as conn:
            rows = conn.execute("SELECT email_key, month, spent_usd FROM usage_ledger").fetchall()
        self.assertEqual(len(rows), 1)
        key = rows[0][0]
        self.assertEqual(len(key), 64)
        self.assertNotIn("pseudo", key)
        self.assertEqual(key, self.app._ledger_key(" PSEUDO@example.com "))

    def test_registration_rate_limit_survives_account_deletion(self):
        self.app.registration_daily_limit = 2
        for name in ("r1", "r2"):
            token = self.register_account(f"{name}@example.com", ip="2.2.2.2")
            self.delete(token)
        status, body = self.req("POST", "/v1/auth/register", {
            "email": "r3@example.com", "password": "password123"},
            headers={"X-Forwarded-For": "2.2.2.2"})
        self.assertEqual(status, 429)
        self.assertEqual(body["error"]["code"], "platepal_registration_rate_limit")


if __name__ == "__main__":
    unittest.main()
