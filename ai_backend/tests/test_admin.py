import hashlib
import json
import base64
import os
import subprocess
import sys
import threading
import unittest
from datetime import timedelta
from pathlib import Path

import admin
from base import BASE_ENV, ShowcaseTestCase, make_app


class TotpTests(unittest.TestCase):
    def test_rfc6238_vector(self):
        self.assertEqual(admin.totp_code(b"12345678901234567890", 59 // 30), "287082")

    def test_window_is_one_step_each_side(self):
        secret, now = b"12345678901234567890", 1_000_000.0
        counter = int(now // 30)
        for delta, ok in ((-2, False), (-1, True), (0, True), (1, True), (2, False)):
            code = admin.totp_code(secret, counter + delta)
            match = admin.totp_match(secret, code, now)
            self.assertEqual(match is not None, ok, delta)
            if ok:
                self.assertEqual(match, counter + delta)

    def test_malformed_codes_never_match(self):
        secret, now = b"12345678901234567890", 1_000_000.0
        good = admin.totp_code(secret, int(now // 30))
        for bad in ("", "12345", good + "0", " " + good, "abcdef", good[:5] + "x"):
            self.assertIsNone(admin.totp_match(secret, bad, now), bad)


class AdminLoginTests(ShowcaseTestCase):
    def counter(self):
        return int(self.now.timestamp() // 30)

    def code(self):
        return admin.totp_code(self.admin_secret, self.counter())

    def login(self, code=None, password=None, email=None, ip=None):
        headers = {"X-Forwarded-For": ip} if ip else None
        return self.req("POST", "/v1/admin/login", {
            "email": email or self.admin_email,
            "password": password or self.admin_password,
            "code": self.code() if code is None else code}, headers=headers)

    def next_step(self):
        self.now += timedelta(seconds=30)

    def test_no_web_path_creates_an_admin(self):
        token = self.register_account("a@example.com")
        for method, path in (("POST", "/v1/admin/enroll"), ("PUT", "/v1/admin/accounts"),
                             ("POST", "/v1/admin/accounts")):
            self.assertIn(self.req(method, path, {}, token=token)[0], (404, 405))
        self.assertEqual(self.count("admin_accounts"), 0)

    def test_login_needs_password_and_code(self):
        self.make_admin()
        self.next_step()
        status, body = self.login(password="wrong-password")
        self.assertEqual((status, body["error"]["code"]), (401, "platepal_admin_login_failed"))
        status, body = self.login(code="000000")
        self.assertEqual((status, body["error"]["code"]), (401, "platepal_admin_login_failed"))
        status, body = self.login()
        self.assertEqual(status, 200, body)
        self.assertRegex(body["token"], r"^ppad_[A-Za-z0-9_-]{43}$")
        self.assertRegex(body["expires_at"], r"^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ$")

    def test_unknown_and_plain_accounts_fail_alike(self):
        self.make_admin()
        self.register_account("plain@example.com")
        self.verify("plain@example.com")
        for email in ("nobody@example.com", "plain@example.com"):
            status, body = self.login(email=email)
            self.assertEqual((status, body["error"]["code"]), (401, "platepal_admin_login_failed"), email)
        self.assertEqual(self.count("admin_sessions"), 1)

    def test_a_totp_code_cannot_be_used_twice(self):
        self.make_admin()
        self.next_step()
        self.assertEqual(self.login()[0], 200)
        status, body = self.login()
        self.assertEqual((status, body["error"]["code"]), (401, "platepal_admin_login_failed"))
        # an older code inside the window is refused as well
        old = admin.totp_code(self.admin_secret, self.counter() - 1)
        self.assertEqual(self.login(code=old)[0], 401)
        self.next_step()
        self.assertEqual(self.login()[0], 200)

    def test_first_totp_login_confirms_enrolment(self):
        bearer = self.register_account("late@example.com")
        self.verify("late@example.com")
        self.app.admin_enroll("late@example.com")
        self.assertEqual(self.count("admin_accounts", "totp_confirmed_at IS NULL"), 1)

    def test_recovery_code_works_once(self):
        self.make_admin()
        code = self.admin_recovery[0]
        status, body = self.login(code=code)
        self.assertEqual(status, 200, body)
        status, body = self.login(code=code)
        self.assertEqual((status, body["error"]["code"]), (401, "platepal_admin_login_failed"))
        self.assertEqual(self.login(code=self.admin_recovery[1].upper())[0], 200)
        self.assertEqual(self.count("admin_recovery_codes", "used_at IS NOT NULL"), 2)

    def test_recovery_codes_are_ten_and_stored_hashed(self):
        self.make_admin()
        self.assertEqual(len(self.admin_recovery), 10)
        self.assertEqual(len(set(self.admin_recovery)), 10)
        with self.app._connect() as conn:
            hashes = [r[0] for r in conn.execute("SELECT code_hash FROM admin_recovery_codes")]
        self.assertEqual(len(hashes), 10)
        for code in self.admin_recovery:
            for stored in hashes:
                self.assertNotIn(code.replace("-", ""), stored)
                self.assertNotEqual(code, stored)

    def test_five_failures_lock_ip_and_account(self):
        self.make_admin()
        self.next_step()
        for _ in range(5):
            self.assertEqual(self.login(code="000000")[0], 401)
        status, body = self.login()
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_admin_rate_limit"))
        self.now += timedelta(minutes=16)
        self.assertEqual(self.login()[0], 200)

    def test_account_lock_holds_across_addresses(self):
        self.make_admin()
        self.next_step()
        for n in range(5):
            self.assertEqual(self.login(code="000000", ip=f"203.0.113.{n + 1}")[0], 401)
        status, body = self.login(ip="198.51.100.9")
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_admin_rate_limit"))

    def test_ip_lock_holds_across_accounts(self):
        self.make_admin()
        self.next_step()
        for n in range(5):
            self.assertEqual(self.login(code="000000", email=f"x{n}@example.com",
                                        ip="203.0.113.7")[0], 401)
        status, body = self.login(ip="203.0.113.7")
        self.assertEqual((status, body["error"]["code"]), (429, "platepal_admin_rate_limit"))
        self.assertEqual(self.login(ip="198.51.100.9")[0], 200)

    def test_session_idles_out_after_30_minutes(self):
        _, token = self.make_admin()
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 200)
        self.now += timedelta(minutes=29)
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 200)
        self.now += timedelta(minutes=31)
        status, body = self.req("GET", "/v1/admin/queue", token=token)
        self.assertEqual((status, body["error"]["code"]), (401, "platepal_admin_unauthorized"))
        self.assertEqual(self.count("admin_sessions"), 0)

    def last_active(self):
        with self.app._connect() as conn:
            return conn.execute("SELECT last_active_at FROM users WHERE email=?",
                                (self.admin_email,)).fetchone()[0]

    def test_admin_requests_and_logins_count_as_account_activity(self):
        _, token = self.make_admin()
        old = "2020-01-01T00:00:00Z"
        with self.app._connect() as conn:
            conn.execute("UPDATE users SET last_active_at=?, inactivity_notice_at=?", (old, old))
            conn.commit()
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 200)
        self.assertGreater(self.last_active(), old)
        self.assertEqual(self.app.run_retention()["inactive_deleted"], 0)
        with self.app._connect() as conn:
            conn.execute("UPDATE users SET last_active_at=?, inactivity_notice_at=?", (old, old))
            conn.commit()
        self.next_step()
        self.assertEqual(self.login()[0], 200)
        self.assertGreater(self.last_active(), old)
        self.assertEqual(self.app.run_retention()["inactive_deleted"], 0)

    def test_session_ends_after_12_hours(self):
        _, token = self.make_admin()
        for _ in range(35):  # touched every 20 minutes for 11 h 40 min
            self.now += timedelta(minutes=20)
            self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 200)
        self.now += timedelta(minutes=21)  # 12 h 1 min after login, 21 min idle
        status, body = self.req("GET", "/v1/admin/queue", token=token)
        self.assertEqual((status, body["error"]["code"]), (401, "platepal_admin_unauthorized"))

    def test_second_login_ends_the_first_session(self):
        _, first = self.make_admin()
        self.next_step()
        status, body = self.login()
        self.assertEqual(status, 200)
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=first)[0], 401)
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=body["token"])[0], 200)
        self.assertEqual(self.count("admin_sessions"), 1)

    def test_logout_ends_the_session(self):
        _, token = self.make_admin()
        self.assertEqual(self.req("POST", "/v1/admin/logout", {}, token=token)[0], 200)
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 401)
        self.assertEqual(self.req("POST", "/v1/admin/logout", {})[0], 200)

    def test_session_token_is_stored_hashed(self):
        _, token = self.make_admin()
        with self.app._connect() as conn:
            row = conn.execute("SELECT * FROM admin_sessions").fetchone()
        self.assertEqual(row["token_hash"], hashlib.sha256(token.encode()).hexdigest())
        self.assertNotIn(token, json.dumps(dict(row)))

    def test_app_session_is_refused_on_admin_routes_and_admin_token_on_app_routes(self):
        bearer, admin_token = self.make_admin()
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=bearer)[0], 401)
        self.assertEqual(self.req("GET", "/v1/admin/queue")[0], 401)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=admin_token)[0], 401)

    def test_deleting_the_account_ends_the_admin(self):
        bearer, token = self.make_admin()
        with self.app._connect() as conn:
            conn.execute("DELETE FROM users WHERE email=?", (self.admin_email,))
            conn.commit()
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 401)

    def test_every_attempt_mails_the_admin(self):
        self.make_admin()
        self.next_step()
        before = len(self.mailer.mails)
        self.assertEqual(self.login(code="000000")[0], 401)
        self.assertEqual(len(self.mailer.mails), before + 1)
        self.assertEqual(self.login()[0], 200)
        self.assertEqual(len(self.mailer.mails), before + 2)
        for to_email, subject, body in self.mailer.mails[before:]:
            self.assertEqual(to_email, self.admin_email)
            self.assertNotIn("password123", body)
        self.login(email="nobody@example.com")
        self.assertEqual(len(self.mailer.mails), before + 2)

    def test_parallel_wrong_codes_are_capped_at_five(self):
        self.make_admin()
        self.next_step()
        results = []

        def attempt():
            results.append(self.login(code="000000")[0])

        threads = [threading.Thread(target=attempt) for _ in range(10)]
        for t in threads:
            t.start()
        for t in threads:
            t.join()
        self.assertEqual(len(results), 10)
        self.assertLessEqual(results.count(401), 5, results)
        self.assertEqual(results.count(429), 10 - results.count(401), results)
        failure_mails = [m for m in self.mailer.mails if "fehlgeschlagen" in m[2]]
        self.assertLessEqual(len(failure_mails), 5)

    def test_success_does_not_leave_a_pending_failure(self):
        self.make_admin()
        for _ in range(7):
            self.next_step()
            self.assertEqual(self.login()[0], 200)

    def test_changing_the_password_ends_the_admin_session(self):
        bearer, token = self.make_admin()
        status, body = self.req("POST", "/v1/auth/password", {
            "current_password": self.admin_password, "new_password": "newpassword456"},
            token=bearer)
        self.assertEqual(status, 200, body)
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 401)
        self.assertEqual(self.count("admin_sessions"), 0)

    def test_resetting_the_password_ends_the_admin_session(self):
        _, token = self.make_admin()
        self.assertEqual(self.req("POST", "/v1/auth/password/forgot",
                                  {"email": self.admin_email})[0], 200)
        code = self.mailer.sent[-1][1]
        status, body = self.req("POST", "/v1/auth/password/reset", {
            "email": self.admin_email, "code": code, "new_password": "newpassword456"})
        self.assertEqual(status, 200, body)
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 401)
        self.assertEqual(self.count("admin_sessions"), 0)

    def test_deleting_the_account_removes_every_admin_row(self):
        bearer, token = self.make_admin()
        status, body = self.req("POST", "/v1/auth/delete",
                                {"password": self.admin_password}, token=bearer)
        self.assertEqual(status, 200, body)
        self.assertEqual(self.req("GET", "/v1/admin/queue", token=token)[0], 401)
        for table in ("admin_sessions", "admin_accounts", "admin_recovery_codes"):
            self.assertEqual(self.count(table), 0, table)

    def test_secret_is_encrypted_at_rest(self):
        self.make_admin()
        with self.app._connect() as conn:
            stored = conn.execute("SELECT totp_secret FROM admin_accounts").fetchone()[0]
        self.assertTrue(stored.startswith("enc:v2:"))

    def test_enrolment_refuses_unknown_unverified_and_second(self):
        with self.assertRaises(ValueError):
            self.app.admin_enroll("nobody@example.com")
        self.register_account("new@example.com")
        # BASE_ENV skips verification, but the account is still unverified
        with self.assertRaises(ValueError):
            self.app.admin_enroll("new@example.com")
        self.verify("new@example.com")
        enrolled = self.app.admin_enroll("new@example.com")
        self.assertRegex(enrolled["otpauth_uri"],
                         r"^otpauth://totp/PlatePal%20Tracker:admin\?secret=[A-Z2-7]+&issuer=PlatePal%20Tracker$")
        with self.assertRaises(ValueError):
            self.app.admin_enroll("new@example.com")
        self.assertEqual(self.count("admin_accounts"), 1)

    def test_is_admin_user(self):
        self.make_admin()
        self.register_account("plain@example.com")
        with self.app._connect() as conn:
            ids = {r["email"]: r["id"] for r in conn.execute("SELECT id, email FROM users")}
            self.assertTrue(self.app._is_admin_user(conn, ids["admin@example.com"]))
            self.assertFalse(self.app._is_admin_user(conn, ids["plain@example.com"]))


class AdminToolTests(ShowcaseTestCase):
    def run_tool(self, *args, tool_name="admin.py", key=True, extra_env=None, data_dir=None):
        tool = Path(__file__).resolve().parent.parent / "tools" / tool_name
        env = {k: v for k, v in os.environ.items()
               if k not in ("PLATEPAL_TRACKER_STORAGE_KEY", "CREDENTIALS_DIRECTORY")}
        env.update(BASE_ENV)
        env["PLATEPAL_TRACKER_DATA_DIR"] = data_dir or self.tmp.name
        if key:
            env["PLATEPAL_TRACKER_STORAGE_KEY"] = base64.urlsafe_b64encode(self.app._storage_key).decode()
        env.update(extra_env or {})
        return subprocess.run([sys.executable, str(tool), *args], env=env,
                              capture_output=True, text=True, timeout=60)

    def test_tools_refuse_without_an_explicit_key_and_create_nothing(self):
        import tempfile
        for tool_name, args in (("admin.py", ("enroll", "--email", "a@example.com")),
                                ("moderation.py", ("record-complaint", "--event", "1", "--text", "x"))):
            with tempfile.TemporaryDirectory() as empty:
                done = self.run_tool(*args, tool_name=tool_name, key=False, data_dir=empty)
                self.assertNotEqual(done.returncode, 0, tool_name)
                self.assertIn("PLATEPAL_TRACKER_STORAGE_KEY", done.stderr)
                self.assertNotIn("Traceback", done.stderr)
                self.assertEqual(list(Path(empty).iterdir()), [], tool_name)

    def test_tool_ignores_a_stale_local_key_file(self):
        # the service may use a credential; a leftover data/storage.key must not be picked up
        self.assertTrue((Path(self.tmp.name) / "storage.key").exists())
        done = self.run_tool("enroll", "--email", "a@example.com", key=False)
        self.assertNotEqual(done.returncode, 0)
        self.assertIn("No storage key", done.stderr)

    def test_enroll_entry_point_runs_without_shadowing_the_module(self):
        self.register_account("op@example.com")
        self.verify("op@example.com")
        done = self.run_tool("enroll", "--email", "op@example.com")
        self.assertEqual(done.returncode, 0, done.stderr)
        self.assertIn("otpauth://totp/PlatePal%20Tracker:admin?secret=", done.stdout)
        self.assertEqual(self.count("admin_accounts"), 1)
        self.assertEqual(self.count("admin_recovery_codes"), 10)
        again = self.run_tool("enroll", "--email", "op@example.com")
        self.assertNotEqual(again.returncode, 0)
        self.assertNotIn("Traceback", again.stderr)


if __name__ == "__main__":
    unittest.main()
