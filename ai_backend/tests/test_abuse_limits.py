import json
import sqlite3
import threading
import unittest
import urllib.request

from base import FakeClient, ServerTestCase
from server import ConfigError, PriceBook, TrackerAIApp, UpstreamResult

CHAT = {"messages": [{"role": "user", "content": "hi"}]}


class ProxyTests(ServerTestCase):
    def test_default_trusts_only_loopback_peer(self):
        app = self.app
        self.assertEqual(app.resolve_client_ip("127.0.0.1", "203.0.113.9"), "203.0.113.9")
        # untrusted peer: forwarding headers are ignored completely
        self.assertEqual(app.resolve_client_ip("198.51.100.4", "203.0.113.9", "203.0.113.10"), "198.51.100.4")

    def test_rightmost_untrusted_entry_wins_over_spoofed_prefix(self):
        app = self.app
        self.assertEqual(app.resolve_client_ip("127.0.0.1", "1.1.1.1, 203.0.113.9"), "203.0.113.9")
        self.assertEqual(app.resolve_client_ip("127.0.0.1", "1.1.1.1, 203.0.113.9, 127.0.0.1"), "203.0.113.9")

    def test_real_ip_only_from_trusted_peer_and_garbage_falls_back(self):
        app = self.app
        self.assertEqual(app.resolve_client_ip("127.0.0.1", "", "203.0.113.7"), "203.0.113.7")
        self.assertEqual(app.resolve_client_ip("8.8.8.8", "", "203.0.113.7"), "8.8.8.8")
        self.assertEqual(app.resolve_client_ip("127.0.0.1", "not-an-ip"), "127.0.0.1")
        self.assertEqual(app.resolve_client_ip("::1", "2001:db8::1:2:3:4"), "2001:db8::")

    def test_custom_trusted_proxies(self):
        app = TrackerAIApp(self.root, env={
            "OPENROUTER_API_KEY": "k", "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name,
            "PLATEPAL_TRACKER_TRUSTED_PROXIES": "10.0.0.0/8"},
            client=FakeClient(), price_book=PriceBook({}))
        self.assertEqual(app.resolve_client_ip("10.1.2.3", "9.9.9.9"), "9.9.9.9")
        self.assertEqual(app.resolve_client_ip("127.0.0.1", "9.9.9.9"), "127.0.0.1")
        with self.assertRaises(ConfigError):
            TrackerAIApp(self.root, env={"OPENROUTER_API_KEY": "k",
                                         "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name,
                                         "PLATEPAL_TRACKER_TRUSTED_PROXIES": "nonsense"},
                         client=FakeClient(), price_book=PriceBook({}))


class CapTests(ServerTestCase):
    def test_request_id_header_on_success(self):
        token = self.register_account("rid@example.com")
        request = urllib.request.Request(
            f"http://127.0.0.1:{self.server_port}/v1/chat/completions",
            data=json.dumps(CHAT).encode(), method="POST",
            headers={"Content-Type": "application/json", "Authorization": "Bearer " + token})
        with urllib.request.urlopen(request, timeout=5) as response:
            rid = response.headers["X-PlatePal-Request-Id"]
        self.assertRegex(rid, r"^req_[A-Za-z0-9_-]{10,}$")
        with sqlite3.connect(self.app.db_path) as conn:
            self.assertEqual(conn.execute("SELECT public_id FROM requests").fetchone()[0], rid)

    def test_daily_global_cap_returns_503_capacity(self):
        self.app.global_daily_usd = 0.0005
        token = self.register_account("cap@example.com")
        with self.assertLogs("platepal-tracker-ai", level="WARNING") as logs:
            status, body = self.req("POST", "/v1/chat/completions", CHAT, token=token)
        self.assertEqual(status, 503)
        self.assertEqual(body["error"]["code"], "platepal_capacity")
        self.assertTrue(any("cap reached" in line for line in logs.output))
        _, usage = self.req("GET", "/v1/usage", token=token)
        self.assertEqual(usage["request_count"], 0)

    def test_monthly_global_cap(self):
        self.app.global_monthly_usd = 0.0005
        token = self.register_account("cap2@example.com")
        status, body = self.req("POST", "/v1/chat/completions", CHAT, token=token)
        self.assertEqual((status, body["error"]["code"]), (503, "platepal_capacity"))

    def test_global_spend_survives_account_deletion_and_tracks_settlement(self):
        token = self.register_account("spend@example.com")
        status, _ = self.req("POST", "/v1/chat/completions", CHAT, token=token)
        self.assertEqual(status, 200)
        _, usage = self.req("GET", "/v1/usage", token=token)
        self.req("POST", "/v1/auth/delete", {"password": "password123"}, token=token)
        with sqlite3.connect(self.app.db_path) as conn:
            total = conn.execute("SELECT COALESCE(SUM(usd),0) FROM spend_daily").fetchone()[0]
        self.assertAlmostEqual(total, usage["used_usd"], places=6)

    def test_account_token_bucket(self):
        self.app.account_requests_per_10min = 3
        token = self.register_account("bucket@example.com")
        codes = [self.req("POST", "/v1/chat/completions", CHAT, token=token)[0] for _ in range(4)]
        self.assertEqual(codes, [200, 200, 200, 429])
        status, body = self.req("POST", "/v1/chat/completions", CHAT, token=token)
        self.assertEqual(body["error"]["code"], "platepal_rate_limit")

    def test_ip_token_bucket_spans_accounts(self):
        self.app.ip_requests_per_10min = 2
        a = self.register_account("ipa@example.com")
        b = self.register_account("ipb@example.com")
        headers = {"X-Forwarded-For": "6.6.6.6"}
        self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=a, headers=headers)[0], 200)
        self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=b, headers=headers)[0], 200)
        self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=a, headers=headers)[0], 429)
        other = {"X-Forwarded-For": "6.6.6.7"}
        self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=a, headers=other)[0], 200)

    def test_max_two_inflight_requests_per_account(self):
        token = self.register_account("inflight@example.com")
        gate = threading.Event()
        entered = threading.Semaphore(0)

        class Slow(FakeClient):
            def chat_completion(inner, payload, stream=False):
                entered.release()
                gate.wait(5)
                return super().chat_completion(payload, stream)

        self.app.client = Slow()
        results = []
        threads = [threading.Thread(target=lambda: results.append(
            self.req("POST", "/v1/chat/completions", CHAT, token=token)[0])) for _ in range(2)]
        for t in threads:
            t.start()
        entered.acquire(timeout=5)
        entered.acquire(timeout=5)
        status, body = self.req("POST", "/v1/chat/completions", CHAT, token=token)
        self.assertEqual(status, 429)
        self.assertEqual(body["error"]["code"], "platepal_concurrency_limit")
        gate.set()
        for t in threads:
            t.join(5)
        self.assertEqual(sorted(results), [200, 200])
        self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=token)[0], 200)

    def test_inflight_slot_released_when_upstream_fails_and_stream_closes(self):
        token = self.register_account("release@example.com")
        self.fake.fail = True
        for _ in range(3):
            self.assertEqual(self.req("POST", "/v1/chat/completions", CHAT, token=token)[0], 502)
        self.fake.fail = False
        self.fake.stream_chunks = [b"data: {}\n\n"]
        body = dict(CHAT, stream=True)
        for _ in range(3):
            _, _, stream = self.app.chat_completion_stream(token, body)
            stream.close()  # never iterated: still must free the slot
        self.assertEqual(self.app._inflight, {})


class IntegrityConfigTests(ServerTestCase):
    def test_enabled_without_verifier_refuses_to_start(self):
        with self.assertRaises(ConfigError):
            TrackerAIApp(self.root, env={"OPENROUTER_API_KEY": "k",
                                         "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name,
                                         "PLATEPAL_TRACKER_PLAY_INTEGRITY": "1"},
                         client=FakeClient(), price_book=PriceBook({}))

    def test_injected_verifier_is_called(self):
        calls = []

        class Verifier:
            def verify(self, token, user_id=None, request_hash=None):
                calls.append(token)

        app = TrackerAIApp(self.root, env={
            "OPENROUTER_API_KEY": "k", "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name,
            "PLATEPAL_TRACKER_PLAY_INTEGRITY": "1", "PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION": "0"},
            client=FakeClient(), price_book=PriceBook({}), integrity_verifier=Verifier())
        app.prices.models = app.models
        token = app.auth_register({"email": "i@example.com", "password": "password123"}, "1.1.1.1")["token"]
        app.chat_completion(token, CHAT, "1.1.1.1", "integrity-token")
        self.assertEqual(calls, [None, "integrity-token"])  # register has no token, chat does


if __name__ == "__main__":
    unittest.main()
