import json
import unittest

from base import ServerTestCase
from server import MIN_RESERVATION_USD, UpstreamResult


def sse(obj):
    return ("data: " + json.dumps(obj) + "\n\n").encode()


def delta(text):
    return sse({"id": "gen-s", "choices": [{"delta": {"content": text}}]})


class StreamSettlementTests(ServerTestCase):
    def prepare(self, chunks):
        self.fake.stream_chunks = chunks
        token = self.register_account("stream@example.com")
        body = {"messages": [{"role": "user", "content": "hello there"}], "stream": True}
        status, headers, stream = self.app.chat_completion_stream(token, body)
        self.assertEqual(status, 200)
        return token, stream

    def rows(self):
        import sqlite3
        conn = sqlite3.connect(self.app.db_path)
        try:
            return conn.execute("SELECT status, cost_usd, completion_tokens FROM requests").fetchall()
        finally:
            conn.close()

    def test_completed_stream_settles_with_reported_usage(self):
        usage = sse({"id": "gen-s", "choices": [], "usage": {
            "prompt_tokens": 1000, "completion_tokens": 1000, "cost": 0.0123}})
        _, stream = self.prepare([delta("hi"), usage, b"data: [DONE]\n\n"])
        list(stream)
        self.assertEqual(self.rows(), [("settled", 0.0123, 1000)])

    def test_client_abort_settles_instead_of_cancelling(self):
        _, stream = self.prepare([delta("a" * 4000), delta("b" * 4000)])
        next(stream)
        stream.close()  # client went away
        status, cost, completion = self.rows()[0]
        self.assertEqual(status, "settled")
        self.assertGreaterEqual(completion, 1000)
        self.assertGreaterEqual(cost, MIN_RESERVATION_USD)

    def test_abort_before_any_output_charges_minimum(self):
        _, stream = self.prepare([delta("x")])
        stream.close()
        status, cost, _ = self.rows()[0]
        self.assertEqual(status, "settled")
        self.assertGreaterEqual(cost, MIN_RESERVATION_USD)

    def test_abort_never_exceeds_reservation(self):
        _, stream = self.prepare([delta("y" * 4_000_000)])
        next(stream)
        stream.close()
        import sqlite3
        conn = sqlite3.connect(self.app.db_path)
        cost = conn.execute("SELECT cost_usd FROM requests").fetchone()[0]
        conn.close()
        self.assertLessEqual(cost, 0.5)

    def test_upstream_error_mid_stream_settles(self):
        def broken():
            yield delta("partial output")
            raise ConnectionResetError("upstream died")

        class Client:
            def fetch_models(self):
                return []

            def chat_completion(self, payload, stream=False):
                return UpstreamResult(200, {}, stream=broken())

        self.app.client = Client()
        token = self.register_account("broken@example.com")
        _, _, stream = self.app.chat_completion_stream(
            token, {"messages": [{"role": "user", "content": "hi"}], "stream": True})
        with self.assertRaises(ConnectionResetError):
            list(stream)
        self.assertEqual(self.rows()[0][0], "settled")

    def test_upstream_rejection_still_cancels(self):
        class Client:
            def fetch_models(self):
                return []

            def chat_completion(self, payload, stream=False):
                return UpstreamResult(429, {}, body=b'{"error":{"message":"slow down"}}')

        self.app.client = Client()
        token = self.register_account("reject@example.com")
        status, _, _ = self.app.chat_completion_stream(
            token, {"messages": [{"role": "user", "content": "hi"}], "stream": True})
        self.assertEqual(status, 429)
        self.assertEqual(self.rows(), [])


if __name__ == "__main__":
    unittest.main()
