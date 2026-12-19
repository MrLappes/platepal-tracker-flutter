import json
import logging
import unittest
import urllib.request

from base import FakeMailer, ServerTestCase

EMAIL = "private.person@example.com"
PASSWORD = "hunter2-hunter2"
PROMPT = "my secret prompt about diabetes medication"


class LogHygieneTests(ServerTestCase):
    def test_no_personal_data_in_logs(self):
        self.app.mailer = FakeMailer()
        logger = logging.getLogger("platepal-tracker-ai")
        old = logger.level
        logger.setLevel(logging.DEBUG)
        with self.assertLogs("platepal-tracker-ai", level="DEBUG") as logs:
            status, reg = self.req("POST", "/v1/auth/register", {"email": EMAIL, "password": PASSWORD})
            token = reg["token"]
            self.req("POST", "/v1/auth/login", {"email": EMAIL, "password": "wrong-password"},
                     headers={"X-Forwarded-For": "203.0.113.50"})
            self.req("POST", "/v1/chat/completions", {"messages": [
                {"role": "user", "content": PROMPT}]}, token=token)
            try:
                urllib.request.urlopen(f"http://127.0.0.1:{self.server_port}"
                                       "/v1/auth/verify-email?token=SECRETLINKTOKEN12345678901234")
            except urllib.error.HTTPError:
                pass
            self.req("POST", "/v1/auth/delete-request", {"email": EMAIL})
            self.req("POST", "/v1/auth/password/forgot", {"email": EMAIL})
            # force an internal error whose message contains personal data
            original = self.app.usage
            self.app.usage = lambda t: (_ for _ in ()).throw(RuntimeError(f"boom {EMAIL} {PROMPT}"))
            status, _ = self.req("GET", "/v1/usage", token=token)
            self.assertEqual(status, 500)
            self.app.usage = original
            self.app.mailer.send_mail = lambda *a: (_ for _ in ()).throw(RuntimeError(f"smtp {EMAIL}"))
            self.req("POST", "/v1/auth/password/forgot", {"email": EMAIL}, headers={"X-Forwarded-For": "1.2.3.4"})
        logger.setLevel(old)
        joined = "\n".join(logs.output)
        for secret in (EMAIL, PASSWORD, PROMPT, token, "SECRETLINKTOKEN", "203.0.113.50", "private.person",
                       "sk-test"):
            self.assertNotIn(secret, joined, secret)
        self.assertIn("ip=", joined)
        self.assertIn("RuntimeError", joined)


if __name__ == "__main__":
    unittest.main()
