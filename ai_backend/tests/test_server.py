import json
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from pathlib import Path

from server import PriceBook, TrackerAIApp, UpstreamResult, create_server, month_key, next_reset


class FakeClient:
    def __init__(self, response=None, stream_chunks=None, fail=False):
        self.response = response or {
            "id": "gen-1",
            "object": "chat.completion",
            "created": 0,
            "model": "google/gemini-3.5-flash-lite",
            "choices": [{"index": 0, "message": {"role": "assistant", "content": "hi"}, "finish_reason": "stop"}],
            "usage": {"prompt_tokens": 1000, "completion_tokens": 1000, "total_tokens": 2000},
        }
        self.stream_chunks = stream_chunks or []
        self.fail = fail
        self.calls = []

    def fetch_models(self):
        return []

    def chat_completion(self, payload, stream=False):
        self.calls.append((payload, stream))
        if self.fail:
            raise RuntimeError("offline")
        if stream:
            def chunks():
                for chunk in self.stream_chunks:
                    yield chunk
            return UpstreamResult(200, {"Content-Type": "text/event-stream"}, stream=chunks())
        return UpstreamResult(200, {"Content-Type": "application/json"},
                              body=json.dumps(self.response).encode())


class ServerTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(__file__).resolve().parent.parent
        self.fake = FakeClient()
        self.app = TrackerAIApp(
            self.root,
            env={"OPENROUTER_API_KEY": "sk-test", "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name,
                 "PLATEPAL_TRACKER_REGISTRATION_DAILY_LIMIT": "10", "PLATEPAL_TRACKER_FREE_USD": "2.00"},
            client=self.fake,
            price_book=PriceBook({}),
        )
        # copy model info from app so the price book knows the configured model
        self.app.prices.models = self.app.models
        self.server = create_server("127.0.0.1", 0, self.app)
        self.server_port = self.server.server_address[1]
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()
        self.tmp.cleanup()

    def req(self, method, path, body=None, token=None, headers=None):
        url = f"http://127.0.0.1:{self.server_port}{path}"
        data = None if body is None else json.dumps(body).encode()
        request = urllib.request.Request(url, data=data, method=method)
        if body is not None:
            request.add_header("Content-Type", "application/json")
        if token:
            request.add_header("Authorization", "Bearer " + token)
        for key, value in (headers or {}).items():
            request.add_header(key, value)
        try:
            with urllib.request.urlopen(request, timeout=5) as response:
                return response.status, json.loads(response.read().decode() or "{}")
        except urllib.error.HTTPError as error:
            return error.code, json.loads(error.read().decode() or "{}")

    def register_account(self, email="user@example.com", password="password123", ip=None):
        headers = {"X-Forwarded-For": ip} if ip else None
        status, body = self.req("POST", "/v1/auth/register",
                               {"email": email, "password": password}, headers=headers)
        self.assertEqual(status, 200, body)
        return body["token"]

    def test_healthz(self):
        status, body = self.req("GET", "/healthz")
        self.assertEqual(status, 200)
        self.assertTrue(body["ok"])
        self.assertTrue(body["openrouter_configured"])
        self.assertEqual(body["free_monthly_usd"], 2.0)

    def test_register_login_me_logout(self):
        status, reg = self.req("POST", "/v1/auth/register", {
            "email": "Alice@Example.com", "password": "password123"})
        self.assertEqual(status, 200)
        self.assertTrue(reg["token"].startswith("pptr_"))
        self.assertEqual(reg["account"]["email"], "alice@example.com")
        self.assertEqual(reg["account"]["plan"], "free")
        self.assertEqual(reg["usage"]["limit_usd"], 2.0)
        self.assertEqual(reg["usage"]["remaining_usd"], 2.0)

        status, login = self.req("POST", "/v1/auth/login", {
            "email": "alice@example.com", "password": "password123"})
        self.assertEqual(status, 200)
        token = login["token"]
        self.assertNotEqual(token, reg["token"])

        status, me = self.req("GET", "/v1/auth/me", token=token)
        self.assertEqual(status, 200)
        self.assertEqual(me["account"]["email"], "alice@example.com")
        self.assertEqual(me["usage"]["used_usd"], 0.0)

        status, _ = self.req("POST", "/v1/auth/logout", {}, token=token)
        self.assertEqual(status, 200)
        status, body = self.req("GET", "/v1/auth/me", token=token)
        self.assertEqual(status, 401)
        self.assertEqual(body["error"]["code"], "platepal_invalid_token")

        status, body = self.req("POST", "/v1/auth/register", {
            "email": "alice@example.com", "password": "otherpass123"})
        self.assertEqual(status, 409)
        self.assertEqual(body["error"]["code"], "platepal_account_exists")
        status, body = self.req("POST", "/v1/auth/login", {
            "email": "alice@example.com", "password": "wrongpassword"})
        self.assertEqual(status, 401)
        self.assertEqual(body["error"]["code"], "platepal_invalid_credentials")

    def test_register_usage_and_budget_enforced(self):
        status, reg = self.req("POST", "/v1/auth/register", {
            "email": "budget@example.com", "password": "password123"})
        self.assertEqual(status, 200)
        token = reg["token"]
        self.assertEqual(reg["usage"]["limit_usd"], 2.0)
        self.assertEqual(reg["usage"]["remaining_usd"], 2.0)

        status, usage = self.req("GET", "/v1/usage", token=token)
        self.assertEqual(status, 200)
        self.assertEqual(usage["used_usd"], 0.0)
        self.assertEqual(usage["default_model"], self.app.default_model)

        status, body = self.req("POST", "/v1/chat/completions", {
            "model": "auto",
            "messages": [{"role": "user", "content": "hello"}],
        }, token=token)
        self.assertEqual(status, 200)
        self.assertEqual(body["choices"][0]["message"]["content"], "hi")
        sent = self.fake.calls[-1][0]
        self.assertEqual(sent["model"], self.app.default_model)
        status, usage = self.req("GET", "/v1/usage", token=token)
        # 1000 prompt * $0.30/M + 1000 completion * $2.50/M = $0.0028
        self.assertAlmostEqual(usage["used_usd"], 0.0028, places=6)
        self.assertAlmostEqual(usage["remaining_usd"], 1.9972, places=6)
        self.assertEqual(usage["request_count"], 1)

    def test_budget_exhaustion_returns_402(self):
        self.app.free_usd = 0.0004
        token = self.register_account("budget2@example.com")
        status, _ = self.req("POST", "/v1/chat/completions", {
            "messages": [{"role": "user", "content": "one"}],
            "max_tokens": 100,
        }, token=token)
        self.assertEqual(status, 200)
        status, body = self.req("POST", "/v1/chat/completions", {
            "messages": [{"role": "user", "content": "two"}],
            "max_tokens": 100,
        }, token=token)
        self.assertEqual(status, 402)
        self.assertEqual(body["error"]["code"], "platepal_budget_exhausted")

    def test_anonymous_registration_is_retired_and_chat_requires_login(self):
        status, body = self.req("POST", "/v1/register", {})
        self.assertEqual(status, 410)
        self.assertEqual(body["error"]["code"], "platepal_login_required")
        status, body = self.req("POST", "/v1/chat/completions", {
            "messages": [{"role": "user", "content": "hi"}],
        })
        self.assertEqual(status, 401)
        self.assertEqual(body["error"]["code"], "platepal_login_required")
        token = self.register_account()
        status, body = self.req("POST", "/v1/chat/completions", {
            "model": "expensive/model",
            "messages": [{"role": "user", "content": "hi"}],
        }, token=token)
        self.assertEqual(status, 400)
        self.assertEqual(body["error"]["code"], "platepal_model_not_allowed")

    def test_unconfigured_key_returns_503(self):
        self.app.api_key = ""
        token = self.register_account("nokey@example.com")
        status, body = self.req("POST", "/v1/chat/completions", {
            "messages": [{"role": "user", "content": "hi"}],
        }, token=token)
        self.assertEqual(status, 503)
        self.assertEqual(body["error"]["code"], "platepal_not_configured")

    def test_registration_rate_limit_per_ip(self):
        self.app.registration_daily_limit = 1
        status, _ = self.req("POST", "/v1/auth/register", {
            "email": "one@example.com", "password": "password123"},
            headers={"X-Forwarded-For": "1.2.3.4"})
        self.assertEqual(status, 200)
        status, body = self.req("POST", "/v1/auth/register", {
            "email": "two@example.com", "password": "password123"},
            headers={"X-Forwarded-For": "1.2.3.4"})
        self.assertEqual(status, 429)
        self.assertEqual(body["error"]["code"], "platepal_registration_rate_limit")
        status, _ = self.req("POST", "/v1/auth/register", {
            "email": "three@example.com", "password": "password123"},
            headers={"X-Forwarded-For": "1.2.3.5"})
        self.assertEqual(status, 200)

    def test_login_failure_rate_limit_per_ip(self):
        self.register_account("loginlimit@example.com")
        self.app.login_failure_limit = 2
        self.app.login_failure_window = 900
        for _ in range(2):
            status, body = self.req("POST", "/v1/auth/login", {
                "email": "loginlimit@example.com", "password": "wrongpassword"},
                headers={"X-Forwarded-For": "9.9.9.9"})
            self.assertEqual(status, 401)
            self.assertEqual(body["error"]["code"], "platepal_invalid_credentials")
        status, body = self.req("POST", "/v1/auth/login", {
            "email": "loginlimit@example.com", "password": "wrongpassword"},
            headers={"X-Forwarded-For": "9.9.9.9"})
        self.assertEqual(status, 429)
        self.assertEqual(body["error"]["code"], "platepal_login_rate_limit")
        status, body = self.req("POST", "/v1/auth/login", {
            "email": "loginlimit@example.com", "password": "password123"},
            headers={"X-Forwarded-For": "9.9.9.10"})
        self.assertEqual(status, 200, body)

    def test_upstream_error_cancels_reservation(self):
        self.fake.fail = True
        token = self.register_account("upstream@example.com")
        status, body = self.req("POST", "/v1/chat/completions", {
            "messages": [{"role": "user", "content": "hi"}],
        }, token=token)
        self.assertEqual(status, 502)
        _, usage = self.req("GET", "/v1/usage", token=token)
        self.assertEqual(usage["used_usd"], 0.0)
        self.assertEqual(usage["request_count"], 0)

    def test_cloud_dishes_optional_and_shared_by_email(self):
        alice = self.register_account("alice@example.com")
        bob = self.register_account("bob@example.com")
        dish = {"id": "dish-1", "name": "Apple bowl", "servings": 1, "ingredients": []}

        status, body = self.req("GET", "/v1/dishes", token=alice)
        self.assertEqual(status, 200)
        self.assertEqual(body["dishes"], [])
        self.assertEqual(body["shared_with_me"], [])

        status, saved = self.req("PUT", "/v1/dishes/dish-1", {
            "dish": dish, "shared_with": ["bob@example.com"]}, token=alice)
        self.assertEqual(status, 200, saved)
        self.assertEqual(saved["id"], "dish-1")
        self.assertEqual(saved["shared_with"], ["bob@example.com"])

        status, alice_list = self.req("GET", "/v1/dishes", token=alice)
        self.assertEqual(status, 200)
        self.assertEqual(len(alice_list["dishes"]), 1)
        self.assertEqual(alice_list["dishes"][0]["dish"]["name"], "Apple bowl")
        self.assertEqual(alice_list["dishes"][0]["shared_with"], ["bob@example.com"])

        status, bob_list = self.req("GET", "/v1/dishes", token=bob)
        self.assertEqual(status, 200)
        self.assertEqual(bob_list["dishes"], [])
        self.assertEqual(len(bob_list["shared_with_me"]), 1)
        self.assertEqual(bob_list["shared_with_me"][0]["owner_email"], "alice@example.com")
        self.assertEqual(bob_list["shared_with_me"][0]["dish"]["name"], "Apple bowl")

        status, body = self.req("POST", "/v1/dishes/dish-1/unshare", {
            "email": "bob@example.com"}, token=alice)
        self.assertEqual(status, 200)
        self.assertEqual(body["shared_with"], [])
        _, bob_list = self.req("GET", "/v1/dishes", token=bob)
        self.assertEqual(bob_list["shared_with_me"], [])

        status, saved = self.req("PUT", "/v1/dishes/dish-1", {
            "dish": dish, "shared_with": []}, token=alice)
        self.assertEqual(status, 200)
        status, body = self.req("POST", "/v1/dishes/dish-1/share", {
            "email": "bob@example.com"}, token=alice)
        self.assertEqual(status, 200)
        self.assertEqual(body["shared_with"], ["bob@example.com"])
        status, body = self.req("POST", "/v1/dishes/dish-1/share", {
            "email": "alice@example.com"}, token=alice)
        self.assertEqual(status, 400)

        status, body = self.req("DELETE", "/v1/dishes/dish-1", token=alice)
        self.assertEqual(status, 200)
        _, bob_list = self.req("GET", "/v1/dishes", token=bob)
        self.assertEqual(bob_list["shared_with_me"], [])

    def test_dishes_reject_credentials_and_need_login(self):
        token = self.register_account("creds@example.com")
        dish = {"id": "dish-1", "name": "Test", "api_key": "sk-test"}
        status, body = self.req("PUT", "/v1/dishes/dish-1", {"dish": dish}, token=token)
        self.assertEqual(status, 400)
        self.assertEqual(body["error"]["code"], "platepal_sensitive_field")
        status, body = self.req("PUT", "/v1/dishes/dish-1", {
            "dish": {"id": "dish-1", "name": "Test"}})
        self.assertEqual(status, 401)
        self.assertEqual(body["error"]["code"], "platepal_login_required")
        status, body = self.req("GET", "/v1/dishes")
        self.assertEqual(status, 401)

    def test_models_lists_default(self):
        status, body = self.req("GET", "/v1/models")
        self.assertEqual(status, 200)
        self.assertEqual(body["default_model"], self.app.default_model)
        self.assertGreaterEqual(len(body["data"]), 1)

    def test_month_and_reset_helpers(self):
        from datetime import datetime, timezone
        self.assertEqual(month_key(datetime(2026, 12, 31, 23, tzinfo=timezone.utc)), "2026-12")
        self.assertEqual(next_reset(datetime(2026, 12, 31, 23, tzinfo=timezone.utc)),
                         "2027-01-01T00:00:00Z")


if __name__ == "__main__":
    unittest.main()
