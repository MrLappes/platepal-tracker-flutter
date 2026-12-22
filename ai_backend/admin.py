"""Admin enrolment, TOTP login and admin sessions.

There is no web path that creates an admin: ``admin_enroll`` is called only by
``tools/admin.py`` on the server. Methods are a mixin of ``TrackerAIApp``; they
use ``self.APIError`` and the helpers the app exposes (``_verify_password`` ...).
"""
from __future__ import annotations

import base64
import hashlib
import hmac
import re
import secrets
import sqlite3
import struct
from datetime import datetime, timedelta
from typing import Any

import pages
import routes
from social import SOCIAL_LEVELS

ADMIN_TOKEN_PREFIX = "ppad_"
ADMIN_TOKEN_RE = re.compile(r"^ppad_[A-Za-z0-9_-]{43}$")
ADMIN_IDLE = timedelta(minutes=30)
ADMIN_MAX = timedelta(hours=12)
LOGIN_FAILURES = 5
LOGIN_WINDOW = 900
TOTP_STEP = 30
RECOVERY_COUNT = 10
RECOVERY_ALPHABET = "abcdefghjkmnpqrstuvwxyz23456789"
ISSUER = "PlatePal Tracker"
_CODE_RE = re.compile(r"^[0-9]{6}$")


def totp_code(secret: bytes, counter: int) -> str:
    """RFC 6238 / RFC 4226: HMAC-SHA1, dynamic truncation, 6 digits."""
    digest = hmac.new(secret, struct.pack(">Q", counter), hashlib.sha1).digest()
    offset = digest[-1] & 0x0F
    number = struct.unpack(">I", digest[offset:offset + 4])[0] & 0x7FFFFFFF
    return f"{number % 1_000_000:06d}"


def totp_match(secret: bytes, code: str, now: float) -> int | None:
    """The counter within one step either side of ``now`` that produced ``code``."""
    if not isinstance(code, str) or not _CODE_RE.match(code):
        return None
    counter = int(now // TOTP_STEP)
    found = None
    for candidate in (counter - 1, counter, counter + 1):  # no early exit
        if hmac.compare_digest(totp_code(secret, candidate), code) and found is None:
            found = candidate
    return found


def _recovery_code() -> str:
    chars = "".join(secrets.choice(RECOVERY_ALPHABET) for _ in range(10))
    return f"{chars[:5]}-{chars[5:]}"


def _normalize_recovery(code: str) -> str:
    return code.strip().lower().replace("-", "").replace(" ", "")


class AdminMixin:
    def _require_admin_surface(self) -> None:
        if SOCIAL_LEVELS[self.social_mode] < SOCIAL_LEVELS["showcase"]:
            raise self.APIError(404, "Not found.", "platepal_not_found")

    def _admin_error(self) -> Any:
        return self.APIError(401, "Sign in as admin.", "platepal_admin_unauthorized",
                             "authentication_error")

    @staticmethod
    def _totp_aad(user_id: int) -> str:
        return f"admin-totp:{int(user_id)}"

    def _recovery_mac(self, code: str) -> str:
        return self._token_mac("admin_recovery", _normalize_recovery(code))

    def _is_admin_user(self, conn: sqlite3.Connection, user_id: int) -> bool:
        return conn.execute(
            "SELECT 1 FROM admin_accounts WHERE user_id=?",
            (int(user_id),)).fetchone() is not None

    def _is_confirmed_admin(self, conn: sqlite3.Connection, user_id: int) -> bool:
        """An admin whose TOTP was confirmed by a first successful sign-in.

        Enrolment alone (``_is_admin_user``) is not enough to publish or join the
        community as an admin: the second factor must have been proven once.
        """
        return conn.execute(
            "SELECT 1 FROM admin_accounts WHERE user_id=? AND totp_confirmed_at IS NOT NULL",
            (int(user_id),)).fetchone() is not None

    # -- enrolment (server shell only) ---------------------------------------
    def admin_enroll(self, email: str) -> dict:
        email = str(email or "").strip().lower()
        secret = secrets.token_bytes(20)
        secret_b32 = base64.b32encode(secret).decode("ascii").rstrip("=")
        codes = [_recovery_code() for _ in range(RECOVERY_COUNT)]
        now = self._iso(self.clock())
        with self.db_lock, self._connect() as conn:
            user = conn.execute("SELECT id, email_verified_at FROM users WHERE email=?",
                                (email,)).fetchone()
            if user is None:
                raise ValueError("no account with that e-mail address")
            if not user["email_verified_at"]:
                raise ValueError("the account's e-mail address is not verified")
            if self._is_admin_user(conn, user["id"]):
                raise ValueError("that account is already an admin")
            conn.execute(
                "INSERT INTO admin_accounts(user_id, totp_secret, created_at) VALUES (?,?,?)",
                (user["id"], self._seal_text(secret_b32, self._totp_aad(user["id"])), now))
            conn.executemany(
                "INSERT INTO admin_recovery_codes(user_id, code_hash) VALUES (?,?)",
                [(user["id"], self._recovery_mac(code)) for code in codes])
            conn.commit()
        return {"otpauth_uri": f"otpauth://totp/PlatePal%20Tracker:admin?secret={secret_b32}"
                               "&issuer=PlatePal%20Tracker",
                "recovery_codes": codes}

    # -- login ----------------------------------------------------------------
    def _notify_admin_login(self, email: str, success: bool, ip: str) -> None:
        if not self.mailer.configured:
            return
        subject, body = pages.admin_login_mail(success, ip)

        def send() -> None:
            try:
                self.mailer.send_mail(email, subject, body)
            except Exception:
                pass

        self._background(send)

    def _reserve_login_attempt(self, ip_key: str, account_key: str) -> list[int]:
        """Check both failure counters and record a pending failure in one lock scope.

        Parallel requests cannot all pass the check before any failure is recorded.
        A successful login releases its pending rows; a failed one keeps them.
        """
        cutoff = self.clock().timestamp() - LOGIN_WINDOW
        keys = (("admin_login:ip", ip_key), ("admin_login:account", account_key))
        with self.db_lock, self._connect() as conn:
            for scope, key in keys:
                count = conn.execute(
                    "SELECT COUNT(*) FROM throttle_events WHERE scope=? AND key=? AND ts>=?",
                    (scope, key, cutoff)).fetchone()[0]
                if count >= LOGIN_FAILURES:
                    raise self.APIError(429, "Too many failed admin sign-ins. Try again later.",
                                        "platepal_admin_rate_limit", "rate_limit_error")
            now = self.clock().timestamp()
            ids = [conn.execute("INSERT INTO throttle_events(scope, key, ts) VALUES (?,?,?)",
                                (scope, key, now)).lastrowid for scope, key in keys]
            conn.commit()
        return ids

    def _release_login_attempt(self, ids: list[int]) -> None:
        with self.db_lock, self._connect() as conn:
            conn.executemany("DELETE FROM throttle_events WHERE rowid=?", [(i,) for i in ids])
            conn.commit()

    def admin_login(self, body: Any, ip: str) -> dict:
        if not isinstance(body, dict):
            raise self.APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        email = str(body.get("email") or "").strip().lower()[:254]
        password = str(body.get("password") or "")[:200]
        code = str(body.get("code") or "").strip()[:64]
        ip_key, account_key = self._ip_hash(ip or "-"), self._email_key(email or "-")
        pending = self._reserve_login_attempt(ip_key, account_key)
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            row = conn.execute(
                "SELECT u.id, u.email, u.password_hash, a.totp_secret, a.totp_confirmed_at "
                "FROM users u JOIN admin_accounts a ON a.user_id = u.id WHERE u.email=?",
                (email,)).fetchone()
        # scrypt runs outside the database lock; an unknown account spends the same time
        if row is None:
            self._burn_password_check(password)
        ok = row is not None and self._verify_password(password, row["password_hash"])
        token = None
        if ok:
            with self.db_lock, self._connect() as conn:
                token = self._admin_second_factor(conn, row, code, now, ip_key)
                if token:
                    conn.commit()
        if token is not None:
            self._release_login_attempt(pending)
        else:
            if row is not None:
                self._notify_admin_login(row["email"], False, ip)
            raise self.APIError(401, "Sign-in failed.", "platepal_admin_login_failed",
                                "authentication_error")
        self._notify_admin_login(row["email"], True, ip)
        return {"token": token, "expires_at": self._iso(now + ADMIN_IDLE)}

    def _admin_second_factor(self, conn: sqlite3.Connection, row: sqlite3.Row, code: str,
                             now: datetime, ip_key: str) -> str | None:
        """Consume a TOTP counter or a recovery code, then open the only session."""
        user_id = int(row["id"])
        if _CODE_RE.match(code):
            try:
                secret = base64.b32decode(
                    (lambda s: s + "=" * (-len(s) % 8))(
                        self._open_text(row["totp_secret"], self._totp_aad(user_id))))
            except Exception:
                return None
            counter = totp_match(secret, code, now.timestamp())
            if counter is None:
                return None
            spent = conn.execute(
                "UPDATE admin_accounts SET last_totp_counter=?, "
                "totp_confirmed_at=COALESCE(totp_confirmed_at, ?) "
                "WHERE user_id=? AND (last_totp_counter IS NULL OR last_totp_counter < ?)",
                (counter, self._iso(now), user_id, counter)).rowcount
            if spent != 1:
                return None
        else:
            if not row["totp_confirmed_at"] or len(_normalize_recovery(code)) != 10:
                return None
            spent = conn.execute(
                "UPDATE admin_recovery_codes SET used_at=? "
                "WHERE user_id=? AND code_hash=? AND used_at IS NULL",
                (self._iso(now), user_id, self._recovery_mac(code))).rowcount
            if spent != 1:
                return None
        token = ADMIN_TOKEN_PREFIX + secrets.token_urlsafe(32)
        conn.execute("DELETE FROM admin_sessions WHERE user_id=?", (user_id,))
        conn.execute(
            "INSERT INTO admin_sessions(token_hash, user_id, created_at, last_seen_at, ip_hash) "
            "VALUES (?,?,?,?,?)",
            (self.token_hash(token), user_id, self._iso(now), self._iso(now), ip_key))
        return token

    # -- sessions ---------------------------------------------------------------
    def _admin_for_token(self, token: str | None) -> sqlite3.Row:
        if not token or not ADMIN_TOKEN_RE.match(token):
            raise self._admin_error()
        token_hash = self.token_hash(token)
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            row = conn.execute(
                "SELECT s.* FROM admin_sessions s "
                "JOIN admin_accounts a ON a.user_id = s.user_id WHERE s.token_hash=?",
                (token_hash,)).fetchone()
            if row is None:
                raise self._admin_error()
            created = self._parse_iso(row["created_at"])
            seen = self._parse_iso(row["last_seen_at"])
            if created is None or seen is None or now - created > ADMIN_MAX \
                    or now - seen > ADMIN_IDLE:
                conn.execute("DELETE FROM admin_sessions WHERE token_hash=?", (token_hash,))
                conn.commit()
                raise self._admin_error()
            conn.execute("UPDATE admin_sessions SET last_seen_at=? WHERE token_hash=?",
                         (self._iso(now), token_hash))
            conn.commit()
            return conn.execute("SELECT * FROM admin_sessions WHERE token_hash=?",
                                (token_hash,)).fetchone()

    def admin_logout(self, token: str | None) -> dict:
        if token and ADMIN_TOKEN_RE.match(token):
            with self.db_lock, self._connect() as conn:
                conn.execute("DELETE FROM admin_sessions WHERE token_hash=?",
                             (self.token_hash(token),))
                conn.commit()
        return {"ok": True}


@routes.route("POST", "/v1/admin/login")
def admin_login_route(handler) -> None:
    handler.app._require_admin_surface()
    handler._json(200, handler.app.admin_login(handler._read_json(), handler._client_ip()))


@routes.route("POST", "/v1/admin/logout")
def admin_logout_route(handler) -> None:
    handler.app._require_admin_surface()
    handler._json(200, handler.app.admin_logout(handler._bearer()))
