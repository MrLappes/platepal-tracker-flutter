import json
import re
import sqlite3
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from pathlib import Path

import logging

from server import PriceBook, TrackerAIApp, UpstreamResult, create_server

logging.getLogger("platepal-tracker-ai").addHandler(logging.NullHandler())

import server as _server

# production uses n=2**15; tests use a cheap cost factor unless they test the default
PRODUCTION_SCRYPT_N = _server.SCRYPT_N
_server.SCRYPT_N = 2 ** 10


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


class FakeMailer:
    def __init__(self):
        self.configured = True
        self.sent = []
        self.mails = []

    def send_password_reset(self, to_email, code, expires_minutes):
        self.sent.append((to_email, code, expires_minutes))

    def send_mail(self, to_email, subject, body):
        self.mails.append((to_email, subject, body))


class ServerTestCase(unittest.TestCase):
    ENV_EXTRA: dict = {}
    MAILER = None

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(__file__).resolve().parent.parent
        self.fake = FakeClient()
        self.app = TrackerAIApp(
            self.root,
            env={"OPENROUTER_API_KEY": "sk-test", "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name,
                 "PLATEPAL_TRACKER_REGISTRATION_DAILY_LIMIT": "10", "PLATEPAL_TRACKER_FREE_USD": "2.00",
                 "PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION": "0",
                 **self.ENV_EXTRA},
            client=self.fake,
            price_book=PriceBook({}),
        )
        self.app._background = lambda fn: fn()  # deliver mail synchronously in tests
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

