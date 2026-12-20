import base64
import json
import os
import sqlite3
import tempfile
import unittest
from pathlib import Path

from cryptography.hazmat.primitives.ciphers.aead import AESGCM

from base import FakeClient, ServerTestCase
from server import ConfigError, PriceBook, TrackerAIApp


def make_app(root, data_dir, env=None):
    base = {"OPENROUTER_API_KEY": "k", "PLATEPAL_TRACKER_DATA_DIR": str(data_dir)}
    base.update(env or {})
    return TrackerAIApp(root, env=base, client=FakeClient(), price_book=PriceBook({}))


class StorageKeyTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.data = Path(self.tmp.name)
        self.root = Path(__file__).resolve().parent.parent

    def tearDown(self):
        self.tmp.cleanup()

    def key(self, byte):
        return base64.urlsafe_b64encode(bytes([byte]) * 32).decode()

    def test_env_key_wins_over_credentials_and_file(self):
        cred = self.data / "cred"
        cred.mkdir()
        (cred / "storage_key").write_text(self.key(2))
        (self.data / "storage.key").write_text(self.key(3))
        app = make_app(self.root, self.data, {
            "PLATEPAL_TRACKER_STORAGE_KEY": self.key(1), "CREDENTIALS_DIRECTORY": str(cred)})
        self.assertEqual(app._storage_key, bytes([1]) * 32)

    def test_credentials_directory_preferred_over_file(self):
        cred = self.data / "cred"
        cred.mkdir()
        (cred / "storage_key").write_text(self.key(2))
        (self.data / "storage.key").write_text(self.key(3))
        app = make_app(self.root, self.data, {"CREDENTIALS_DIRECTORY": str(cred)})
        self.assertEqual(app._storage_key, bytes([2]) * 32)

    def test_legacy_file_fallback_warns(self):
        (self.data / "storage.key").write_text(self.key(3))
        with self.assertLogs("platepal-tracker-ai", level="WARNING") as logs:
            app = make_app(self.root, self.data)
        self.assertEqual(app._storage_key, bytes([3]) * 32)
        self.assertTrue(any("storage key" in line for line in logs.output))

    def test_rejects_short_key(self):
        short = base64.urlsafe_b64encode(b"short").decode()
        with self.assertRaises(ConfigError):
            make_app(self.root, self.data, {"PLATEPAL_TRACKER_STORAGE_KEY": short})


class DishEncryptionTests(ServerTestCase):
    def put(self, token, dish_id, name):
        status, body = self.req("PUT", f"/v1/dishes/{dish_id}",
                                {"dish": {"id": dish_id, "name": name}}, token=token)
        self.assertEqual(status, 200, body)

    def raw(self, dish_id):
        with sqlite3.connect(self.app.db_path) as conn:
            return conn.execute("SELECT payload FROM cloud_dishes WHERE dish_id=?",
                                (dish_id,)).fetchone()[0]

    def test_swapped_rows_are_rejected(self):
        alice = self.register_account("alice@example.com")
        bob = self.register_account("bob@example.com")
        self.put(alice, "d1", "Alice Secret")
        self.put(bob, "d1", "Bob Plain")
        with sqlite3.connect(self.app.db_path) as conn:
            alice_payload = conn.execute(
                "SELECT payload FROM cloud_dishes WHERE owner_id=1").fetchone()[0]
            conn.execute("UPDATE cloud_dishes SET payload=? WHERE owner_id=2", (alice_payload,))
            conn.commit()
        with self.assertRaises(Exception):
            self.app._decrypt_text(alice_payload, 2, "d1")
        status, body = self.req("GET", "/v1/dishes", token=bob)
        self.assertEqual(status, 200)
        self.assertEqual(body["dishes"][0]["dish"], {})
        self.assertNotIn("Alice Secret", json.dumps(body))

    def test_payload_moved_to_other_dish_id_is_rejected(self):
        token = self.register_account("move@example.com")
        self.put(token, "d1", "One")
        self.put(token, "d2", "Two")
        with self.assertRaises(Exception):
            self.app._decrypt_text(self.raw("d1"), 1, "d2")

    def test_v1_payloads_are_readable_and_rewritten_to_v2(self):
        token = self.register_account("v1@example.com")
        self.put(token, "old", "Old Stew")
        plain = json.dumps({"id": "old", "name": "Old Stew"})
        nonce = os.urandom(12)
        v1 = "enc:v1:" + base64.urlsafe_b64encode(
            nonce + AESGCM(self.app._storage_key).encrypt(nonce, plain.encode(), b"platepal-dish-v1")).decode()
        with sqlite3.connect(self.app.db_path) as conn:
            conn.execute("UPDATE cloud_dishes SET payload=? WHERE dish_id='old'", (v1,))
            conn.commit()
        self.assertEqual(self.app._decrypt_text(v1, 1, "old"), plain)
        status, body = self.req("GET", "/v1/dishes", token=token)
        self.assertEqual(body["dishes"][0]["dish"]["name"], "Old Stew")
        self.app._init_db()
        self.assertTrue(self.raw("old").startswith("enc:v2:"))
        status, body = self.req("GET", "/v1/dishes", token=token)
        self.assertEqual(body["dishes"][0]["dish"]["name"], "Old Stew")


if __name__ == "__main__":
    unittest.main()
