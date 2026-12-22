"""Boot the new server on databases written by older deployments."""
import base64
import hashlib
import json
import os
import sqlite3
import tempfile
import threading
import unittest
import urllib.request
from pathlib import Path

from cryptography.hazmat.primitives.ciphers.aead import AESGCM

import base  # noqa: F401  (cheap scrypt cost for tests)
from base import FakeClient
from server import PriceBook, TrackerAIApp, create_server

FIXTURES = Path(__file__).resolve().parent / "fixtures"
ROOT = Path(__file__).resolve().parent.parent
KEY = bytes(range(32))
OLD_TOKEN = "pptr_" + "A" * 32
NOW = "2026-12-01T10:00:00Z"
MONTH = "2026-12"
DISH = {"id": "d1", "name": "Old Stew", "servings": 2, "ingredients": []}


def pbkdf2(password):
    salt = bytes(range(16))
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, 120_000)
    return f"pbkdf2_sha256$120000${salt.hex()}${digest.hex()}"


def enc_v1(plaintext):
    nonce = os.urandom(12)
    ciphertext = AESGCM(KEY).encrypt(nonce, plaintext.encode(), b"platepal-dish-v1")
    return "enc:v1:" + base64.urlsafe_b64encode(nonce + ciphertext).decode()


class OldDatabaseTests(unittest.TestCase):
    schema = "schema_vps.sql"
    dish_payload = staticmethod(lambda: json.dumps(DISH))  # the VPS stored plaintext

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.data = Path(self.tmp.name)
        self.db = self.data / "usage.sqlite3"
        conn = sqlite3.connect(self.db)
        conn.executescript((FIXTURES / self.schema).read_text())
        conn.execute("INSERT INTO users(id, token_hash, created_at, ip_hash, email, password_hash, plan) "
                     "VALUES (1,'account:abc',?, 'oldiphash', 'old@example.com', ?, 'free')",
                     (NOW, pbkdf2("old-password-1")))
        conn.execute("INSERT INTO users(id, token_hash, created_at, ip_hash, email, password_hash, plan) "
                     "VALUES (2,'account:def',?, 'oldiphash', 'friend@example.com', ?, 'free')",
                     (NOW, pbkdf2("friend-password")))
        conn.execute("INSERT INTO users(id, token_hash, created_at, ip_hash) VALUES (3,'legacy-anon',?, 'x')", (NOW,))
        conn.execute("INSERT INTO auth_sessions VALUES (?,?,?,?)",
                     (hashlib.sha256(OLD_TOKEN.encode()).hexdigest(), 1, NOW, NOW))
        conn.execute("INSERT INTO requests(user_id, month, ts, model, status, prompt_tokens, completion_tokens, cost_usd) "
                     "VALUES (1,?,?,'google/gemini-3.5-flash-lite','settled',100,100,0.25)", (MONTH, NOW))
        conn.execute("INSERT INTO cloud_dishes VALUES (1,'d1',?,?)", (self.dish_payload(), NOW))
        conn.execute("INSERT INTO dish_shares VALUES (1,'d1','friend@example.com',?)", (NOW,))
        conn.commit()
        conn.close()
        (self.data / "storage.key").write_text(base64.urlsafe_b64encode(KEY).decode())
        self.env = {"OPENROUTER_API_KEY": "k", "PLATEPAL_TRACKER_DATA_DIR": str(self.data),
                    "PLATEPAL_TRACKER_DB": str(self.db)}

    def tearDown(self):
        self.tmp.cleanup()

    def boot(self, **extra):
        app = TrackerAIApp(ROOT, env={**self.env, **extra}, client=FakeClient(), price_book=PriceBook({}))
        app.prices.models = app.models
        return app

    def columns(self, table):
        with sqlite3.connect(self.db) as conn:
            return {row[1] for row in conn.execute(f"PRAGMA table_info({table})")}

    def tables(self):
        with sqlite3.connect(self.db) as conn:
            return {row[0] for row in conn.execute("SELECT name FROM sqlite_master WHERE type='table'")}

    def test_migration_is_additive_and_idempotent(self):
        before = self.columns("users")
        self.boot()
        self.boot()  # second boot must be a no-op
        self.assertTrue(before <= self.columns("users"))
        for column in ("email_verified_at", "terms_version", "terms_accepted_at", "age_confirmed",
                       "last_active_at", "inactivity_notice_at"):
            self.assertIn(column, self.columns("users"))
        self.assertIn("public_id", self.columns("requests"))
        for table in ("email_tokens", "usage_ledger", "registration_log", "spend_daily",
                      "throttle_events", "ai_reports", "password_resets"):
            self.assertIn(table, self.tables())
        with sqlite3.connect(self.db) as conn:
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM users").fetchone()[0], 3)
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM requests").fetchone()[0], 1)
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM auth_sessions").fetchone()[0], 1)

    def test_release_database_gains_showcase_tables_untouched(self):
        showcase = {"authors", "social_profiles", "posts", "post_media", "moderation_events",
                    "statements", "notices", "complaints", "admin_accounts", "admin_recovery_codes",
                    "admin_sessions", "showcase_visits", "showcase_stats"}
        self.assertFalse(showcase & self.tables())
        with sqlite3.connect(self.db) as conn:
            users_before = conn.execute("SELECT id, email, password_hash FROM users ORDER BY id").fetchall()
        self.boot()
        self.assertTrue(showcase <= self.tables())
        with sqlite3.connect(self.db) as conn:
            self.assertEqual(conn.execute("SELECT id, email, password_hash FROM users ORDER BY id").fetchall(),
                             users_before)
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM cloud_dishes").fetchone()[0], 1)
            self.assertEqual(conn.execute("SELECT dish_id FROM cloud_dishes").fetchone()[0], "d1")

    def test_old_session_dishes_and_usage_keep_working(self):
        app = self.boot()
        server = create_server("127.0.0.1", 0, app)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        try:
            def get(path):
                request = urllib.request.Request(f"http://127.0.0.1:{server.server_address[1]}{path}",
                                                 headers={"Authorization": "Bearer " + OLD_TOKEN})
                with urllib.request.urlopen(request, timeout=5) as response:
                    return json.loads(response.read())
            me = get("/v1/auth/me")
            self.assertEqual(me["account"]["email"], "old@example.com")
            self.assertIs(me["email_verified"], False)
            self.assertAlmostEqual(me["usage"]["used_usd"], 0.25)
            dishes = get("/v1/dishes")
            self.assertEqual(dishes["dishes"][0]["dish"]["name"], "Old Stew")
            self.assertEqual(dishes["dishes"][0]["shared_with"], ["friend@example.com"])
        finally:
            server.shutdown()
            server.server_close()
        with sqlite3.connect(self.db) as conn:
            payload = conn.execute("SELECT payload FROM cloud_dishes").fetchone()[0]
        self.assertTrue(payload.startswith("enc:v2:"))

    def test_old_password_hash_logs_in_and_is_upgraded(self):
        app = self.boot()
        result = app.auth_login({"email": "old@example.com", "password": "old-password-1"}, "1.2.3.4")
        self.assertTrue(result["token"].startswith("pptr_"))
        with sqlite3.connect(self.db) as conn:
            stored = conn.execute("SELECT password_hash FROM users WHERE id=1").fetchone()[0]
            untouched = conn.execute("SELECT password_hash FROM users WHERE id=2").fetchone()[0]
        self.assertTrue(stored.startswith("scrypt$"))
        self.assertTrue(untouched.startswith("pbkdf2_sha256$"))

    def test_existing_accounts_need_verification_unless_flag_off(self):
        app = self.boot()
        with self.assertRaises(Exception) as ctx:
            app.chat_completion(OLD_TOKEN, {"messages": [{"role": "user", "content": "hi"}]})
        self.assertEqual(ctx.exception.code, "platepal_email_unverified")
        app = self.boot(PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION="0")
        status, _, _ = app.chat_completion(OLD_TOKEN, {"messages": [{"role": "user", "content": "hi"}]})
        self.assertEqual(status, 200)

    def test_last_active_backfilled_for_retention(self):
        self.boot()
        with sqlite3.connect(self.db) as conn:
            rows = dict(conn.execute("SELECT id, last_active_at FROM users"))
        self.assertEqual(rows[1], NOW)  # from the session
        self.assertEqual(rows[3], NOW)  # falls back to created_at


class BranchDatabaseTests(OldDatabaseTests):
    """Schema of the 1.17 branch: password_resets exists and dishes are enc:v1."""
    schema = "schema_branch.sql"
    dish_payload = staticmethod(lambda: enc_v1(json.dumps(DISH)))

    def test_enc_v1_dish_decrypts_and_is_rewritten_as_v2(self):
        app = self.boot()
        with sqlite3.connect(self.db) as conn:
            self.assertTrue(conn.execute("SELECT payload FROM cloud_dishes").fetchone()[0].startswith("enc:v2:"))
        self.assertEqual(json.loads(app._decrypt_text(
            enc_v1(json.dumps(DISH)), 1, "d1"))["name"], "Old Stew")

    def test_pending_password_reset_survives(self):
        with sqlite3.connect(self.db) as conn:
            conn.execute("INSERT INTO password_resets(user_id, code_hash, created_at, expires_at) "
                         "VALUES (1,'h',?,?)", (NOW, "2999-01-01T00:00:00Z"))
            conn.commit()
        self.boot()
        with sqlite3.connect(self.db) as conn:
            self.assertEqual(conn.execute("SELECT COUNT(*) FROM password_resets").fetchone()[0], 1)


if __name__ == "__main__":
    unittest.main()
