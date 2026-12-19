import socket
import threading
import time
import unittest

from base import ServerTestCase
from server import Handler, TrackerAIApp


class DosProtectionTests(ServerTestCase):
    def test_defaults(self):
        self.assertEqual(self.app.max_body_bytes, 8 * 1024 * 1024)
        self.assertEqual(self.app.max_concurrent_requests, 32)
        self.assertGreater(Handler.timeout, 0)

    def test_oversized_body_rejected(self):
        self.app.max_body_bytes = 100
        status, body = self.req("POST", "/v1/auth/login", {"email": "a@b.de", "password": "x" * 500})
        self.assertEqual(status, 413)

    def test_excess_connections_get_503(self):
        self.server.shutdown()
        self.server.server_close()
        from server import create_server
        self.app.max_concurrent_requests = 1
        self.server = create_server("127.0.0.1", 0, self.app)
        port = self.server.server_address[1]
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        idle = socket.create_connection(("127.0.0.1", port))  # holds the only slot
        try:
            time.sleep(0.2)
            second = socket.create_connection(("127.0.0.1", port))
            second.settimeout(3)
            second.sendall(b"GET /healthz HTTP/1.1\r\nHost: x\r\n\r\n")
            data = second.recv(200)
            self.assertTrue(data.startswith(b"HTTP/1.1 503"), data)
            second.close()
        finally:
            idle.close()
        time.sleep(0.3)
        self.assertEqual(self.req_port(port, "/healthz"), 200)

    def req_port(self, port, path):
        import urllib.request
        with urllib.request.urlopen(f"http://127.0.0.1:{port}{path}", timeout=5) as r:
            return r.status


if __name__ == "__main__":
    unittest.main()
