"""Admin enrolment, TOTP login and admin sessions.

There is no web path that creates an admin: ``admin_enroll`` is called only by
``tools/admin.py`` on the server. Methods are a mixin of ``TrackerAIApp``; they
use ``self.APIError`` and the helpers the app exposes (``_verify_password`` ...).
"""
from __future__ import annotations

import base64
import hashlib
import hmac
import json
import logging
import re
import secrets
import sqlite3
import struct
from datetime import datetime, timedelta
from typing import Any
from urllib.parse import parse_qs, urlsplit

import pages
import routes
from moderation import REASON_CODES
from showcase import canonical_json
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
LOG = logging.getLogger("platepal-tracker-ai")

LANES = ("review", "held", "unscreened", "published")
LANE_WHERE = {
    "review": "status='in_review' AND scan IN ('clear','flagged')",
    "held": "status='in_review' AND scan='held'",
    "unscreened": "status='in_review' AND scan IN ('queued','unavailable')",
    "published": "status='published'",
}
LANE_ORDER = {"published": "published_at DESC, rowid DESC"}
LANE_LIMIT = 100
LOG_PAGE = 50
ACTIONS = ("approve", "reject", "remove", "restore")
SCOPES = ("showcase", "everywhere")
FACTS_MAX = 1000
REDRESS_MONTHS = 6
NOTICE_FIRST = ("illegal_content", "sexual_content", "hate_or_harassment")
NOTICE_LIMIT = 200


VARIANTS = ("full", "card", "og")  # the image variants of media.py (it imports this module)
CONTENT_TYPES = {"full": "image/webp", "card": "image/webp", "og": "image/jpeg"}


def add_months(moment: datetime, months: int) -> datetime:
    index = moment.year * 12 + (moment.month - 1) + months
    year, month = divmod(index, 12)
    month += 1
    for day in (moment.day, 30, 29, 28):  # clamp to the end of a short month
        try:
            return moment.replace(year=year, month=month, day=day)
        except ValueError:
            continue
    raise ValueError("unreachable")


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
        self._touch_account_activity(conn, user_id, now)
        return token

    def _touch_account_activity(self, conn: sqlite3.Connection, user_id: int, now: Any) -> None:
        """Admin sessions are account activity: inactivity expiry must never purge the admin."""
        row = conn.execute("SELECT last_active_at FROM users WHERE id=?", (user_id,)).fetchone()
        if row is None:
            return
        active = self._parse_iso(row["last_active_at"])
        if active is None or now - active > timedelta(hours=1):
            conn.execute("UPDATE users SET last_active_at=?, inactivity_notice_at=NULL WHERE id=?",
                         (self._iso(now), user_id))

    # -- sessions ---------------------------------------------------------------
    def _admin_for_token(self, token: str | None, touch: bool = True) -> sqlite3.Row:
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
            if not touch:
                return row  # a public read does not keep the session alive
            conn.execute("UPDATE admin_sessions SET last_seen_at=? WHERE token_hash=?",
                         (self._iso(now), token_hash))
            self._touch_account_activity(conn, row["user_id"], now)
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

    # -- queue, posts and decisions -----------------------------------------------
    def _bad_decision(self, message: str) -> Any:
        return self.APIError(400, message, "platepal_bad_decision")

    def _admin_post_view(self, conn: sqlite3.Connection, row: sqlite3.Row, history: bool = True) -> dict:
        payload = self._post_payload(row)
        author = conn.execute("SELECT * FROM authors WHERE id=?", (row["author_id"],)).fetchone()
        media = conn.execute("SELECT * FROM post_media WHERE post_id=? ORDER BY rowid LIMIT 1",
                             (row["id"],)).fetchone()
        base = f"{self.public_base_url}/v1/admin/posts/{row['id']}/image/"
        nutrition = payload.get("nutrition")
        energy = None
        if isinstance(nutrition, dict):
            energy = round(4 * nutrition["protein"] + 4 * nutrition["carbs"] + 9 * nutrition["fat"], 1)
            energy = int(energy) if energy == int(energy) else energy
        counts = {action: conn.execute(
            "SELECT COUNT(*) FROM moderation_events WHERE author_id=? AND action=?",
            (row["author_id"], action)).fetchone()[0] for action in ("approved", "rejected")}
        view = {
            "id": row["id"], "origin": row["origin"], "status": row["status"], "scan": row["scan"],
            "scan_categories": json.loads(row["scan_categories"] or "[]"),
            "scan_note": row["scan_note"], "content_hash": row["content_hash"],
            "created_at": row["created_at"], "submitted_at": row["submitted_at"],
            "published_at": row["published_at"], "payload": payload,
            "image": None if media is None else {
                **{variant: base + variant for variant in VARIANTS},
                "width": media["width"], "height": media["height"], "colour": media["colour"]},
            "author": None if author is None else {
                "public_id": author["public_id"], "display_name": author["display_name"],
                "avatar": author["avatar"], "approved": counts["approved"],
                "rejected": counts["rejected"]},
            "energy_check": energy,
        }
        if history:
            view["history"] = [dict(event) for event in conn.execute(
                "SELECT * FROM moderation_events WHERE post_id=? ORDER BY id", (row["id"],))]
        return view

    def admin_queue(self, token: str | None, lane: str = "review") -> dict:
        self._admin_for_token(token)
        if lane not in LANES:
            raise self.APIError(400, "Unknown lane.", "platepal_bad_request")
        with self.db_lock, self._connect() as conn:
            lanes = [{"id": name, "count": conn.execute(
                f"SELECT COUNT(*) FROM posts WHERE {LANE_WHERE[name]}").fetchone()[0]} for name in LANES]
            rows = conn.execute(
                f"SELECT * FROM posts WHERE {LANE_WHERE[lane]} "
                f"ORDER BY {LANE_ORDER.get(lane, 'submitted_at, rowid')} LIMIT {LANE_LIMIT}").fetchall()
            return {"lanes": lanes, "posts": [self._admin_post_view(conn, row, history=False)
                                              for row in rows]}

    def _admin_post_row(self, conn: sqlite3.Connection, post_id: str) -> sqlite3.Row:
        row = conn.execute("SELECT * FROM posts WHERE id=?", (post_id,)).fetchone()
        if row is None:
            raise self.APIError(404, "Post not found.", "platepal_post_not_found")
        return row

    def admin_post(self, token: str | None, post_id: str) -> dict:
        self._admin_for_token(token)
        with self.db_lock, self._connect() as conn:
            return self._admin_post_view(conn, self._admin_post_row(conn, post_id))

    def admin_post_image(self, token: str | None, post_id: str, variant: str) -> tuple[bytes, str]:
        """An unpublished photo for the admin's review; the sealed file, never a public one."""
        self._admin_for_token(token)
        not_found = self.APIError(404, "Not found.", "platepal_not_found")
        if variant not in VARIANTS:
            raise not_found
        with self.db_lock, self._connect() as conn:
            row = conn.execute("SELECT id FROM post_media WHERE post_id=? ORDER BY rowid LIMIT 1",
                               (post_id,)).fetchone()
        if row is None:
            raise not_found
        try:
            return self._media_read_sealed(row["id"], variant), CONTENT_TYPES[variant]
        except OSError:
            raise not_found from None

    def _parse_decision(self, body: Any) -> dict:
        if not isinstance(body, dict):
            raise self._bad_decision("Request body must be a JSON object.")
        action = body.get("action")
        if action not in ACTIONS:
            raise self._bad_decision("Unknown action.")
        scope = body.get("scope", "showcase")
        if scope not in SCOPES:
            raise self._bad_decision("Unknown scope.")
        facts = body.get("facts")
        if facts is not None and not (isinstance(facts, str) and len(facts.strip()) <= FACTS_MAX):
            raise self._bad_decision(f"facts: up to {FACTS_MAX} characters.")
        facts = (facts or "").strip() or None
        reason = body.get("reason_code")
        if action in ("reject", "remove"):
            if reason not in REASON_CODES:
                raise self._bad_decision("A reason code from the fixed list is required.")
            if reason == "other" and not facts:
                raise self._bad_decision("The reason 'other' needs a written explanation.")
        else:
            reason = None
        digest = body.get("content_hash")
        return {"action": action, "scope": scope, "reason_code": reason, "facts": facts,
                "content_hash": digest if isinstance(digest, str) else None}

    def _decide_post(self, conn: sqlite3.Connection, admin: sqlite3.Row, post: sqlite3.Row,
                     decision: dict, check_hash: bool = True) -> str:
        """Apply one decision on ``conn`` inside the caller's transaction; returns the new status.

        ``decision`` is the validated body (see ``_parse_decision``). The caller opens the
        transaction (``BEGIN IMMEDIATE``), re-reads ``post`` in it, commits, then calls
        ``_apply_media_state``. A status that does not allow the action is a 409.
        """
        action = decision["action"]
        needed = {"approve": ("in_review",), "reject": ("in_review",), "remove": ("published",),
                  "restore": ("rejected", "removed")}[action]
        if post["status"] not in needed:
            raise self.APIError(409, "This post has already been decided.", "platepal_already_decided")
        if check_hash and decision["content_hash"] != post["content_hash"]:
            raise self.APIError(409, "The post changed since you opened it.", "platepal_stale_content")
        if action == "approve":
            self._set_published(conn, post, admin, "approved")
            return "published"
        if action == "restore":
            self._set_published(conn, post, admin, "restored")
            return "published"
        now = self.clock()
        everywhere = decision["scope"] == "everywhere"
        if action == "reject":
            changed = conn.execute(
                "UPDATE posts SET status='rejected', closed_at=?, friends_visible=? "
                "WHERE id=? AND status='in_review'",
                (self._iso(now), 0 if everywhere else post["friends_visible"], post["id"])).rowcount
            event, restriction = "rejected", "removed_everywhere" if everywhere else "not_published"
        else:
            sealed = self._seal_text(canonical_json(self._post_payload(post)), f"post:{post['id']}")
            changed = conn.execute(
                "UPDATE posts SET status='removed', payload=?, closed_at=?, friends_visible=? "
                "WHERE id=? AND status='published'",
                (sealed, self._iso(now), 0 if everywhere else post["friends_visible"], post["id"])).rowcount
            event, restriction = "removed", "removed_everywhere" if everywhere else "removed"
        if changed != 1:
            raise self.APIError(409, "This post has already been decided.", "platepal_already_decided")
        detected = 1 if post["scan"] in ("flagged", "held") else 0
        event_id = self._event(conn, post["id"], post["author_id"], "admin", event,
                               admin_id=admin["user_id"], scope=decision["scope"],
                               reason_code=decision["reason_code"], automated_detection=detected,
                               content_hash=post["content_hash"])
        author = conn.execute("SELECT locale FROM authors WHERE id=?", (post["author_id"],)).fetchone()
        conn.execute(
            "INSERT INTO statements(event_id, author_id, post_id, restriction, ground, clause, facts, "
            "automated_detection, automated_decision, redress_until, delivered_via, locale) "
            "VALUES (?,?,?,?,?,?,?,?,0,?,NULL,?)",
            (event_id, post["author_id"], post["id"], restriction,
             "law" if decision["reason_code"] == "illegal_content" else "terms",
             decision["reason_code"], decision["facts"], detected,
             self._iso(add_months(now, REDRESS_MONTHS)), author["locale"] if author else None))
        return "rejected" if action == "reject" else "removed"

    def _apply_media_state(self, post_id: str, status: str) -> None:
        """After the commit: plain files for a published post, none for any other state."""
        with self.db_lock, self._connect() as conn:
            ids = [r["id"] for r in conn.execute("SELECT id FROM post_media WHERE post_id=?", (post_id,))]
        for media_id in ids:
            try:
                if status == "published":
                    self._media_publish(media_id)
                else:
                    self._media_unpublish(media_id)
            except OSError as error:
                LOG.error("media state of %s not applied: %s", media_id, type(error).__name__)

    def admin_post_decision(self, token: str | None, post_id: str, body: Any) -> dict:
        admin = self._admin_for_token(token)
        decision = self._parse_decision(body)
        if decision["content_hash"] is None:
            raise self._bad_decision("content_hash is required.")
        with self.db_lock, self._connect() as conn:
            conn.execute("BEGIN IMMEDIATE")
            status = self._decide_post(conn, admin, self._admin_post_row(conn, post_id), decision)
            conn.commit()
        self._apply_media_state(post_id, status)
        return {"status": status}

    # -- notices (DSA Art. 16) ---------------------------------------------------
    def _notice_view(self, row: sqlite3.Row) -> dict:
        """A notice for the admin: the sealed snapshot and reporter opened."""
        def open_field(field: str) -> str | None:
            value = row[field]
            return self._open_text(value, f"notice:{row['id']}:{field.split('_')[-1]}") if value else None
        wrapper = json.loads(self._open_text(row["snapshot"], f"notice:{row['id']}:snapshot")) \
            if row["snapshot"] else {}
        return {"id": row["id"], "target_type": row["target_type"], "target_id": row["target_id"],
                "category": row["category"], "explanation": row["explanation"],
                "legal_reason": wrapper.get("legal_reason") or None, "csam": bool(wrapper.get("csam")),
                "status": row["status"], "created_at": row["created_at"],
                "snapshot": wrapper.get("target"),
                "reporter": {"name": open_field("reporter_name"), "email": open_field("reporter_email")}}

    def admin_notices(self, token: str | None) -> dict:
        """Open notices: illegal categories first, then oldest first."""
        self._admin_for_token(token)
        marks = ",".join("?" * len(NOTICE_FIRST))
        with self.db_lock, self._connect() as conn:
            rows = conn.execute(
                f"SELECT * FROM notices WHERE status='open' ORDER BY category IN ({marks}) DESC, "
                "created_at, id LIMIT ?", (*NOTICE_FIRST, NOTICE_LIMIT)).fetchall()
            return {"notices": [self._notice_view(row) for row in rows]}

    def admin_notice_decision(self, token: str | None, notice_id: Any, body: Any) -> dict:
        admin = self._admin_for_token(token)
        if not isinstance(body, dict) or body.get("outcome") not in ("actioned", "dismissed"):
            raise self._bad_decision("outcome is actioned or dismissed.")
        outcome = body["outcome"]
        decision = None
        if outcome == "actioned":
            decision = self._parse_decision({"action": "remove", "scope": body.get("scope", "showcase"),
                                             "reason_code": body.get("reason_code"),
                                             "facts": body.get("facts")})
        if not isinstance(notice_id, int):
            notice_id = int(notice_id) if str(notice_id).isdigit() else 0
        removed_post = None
        mail_outcome = outcome
        with self.db_lock, self._connect() as conn:
            conn.execute("BEGIN IMMEDIATE")
            row = conn.execute("SELECT * FROM notices WHERE id=?", (notice_id,)).fetchone()
            if row is None:
                raise self.APIError(404, "Notice not found.", "platepal_not_found")
            if row["status"] != "open":
                raise self.APIError(409, "This notice has already been decided.", "platepal_already_decided")
            if decision is not None and row["target_type"] != "post":
                raise self._bad_decision("Only a post can be actioned in this slice; dismiss the notice "
                                         "and act on the profile by hand.")
            post = author_id = decision_event = None
            if row["target_type"] == "post":
                post = conn.execute("SELECT * FROM posts WHERE id=?", (row["target_id"],)).fetchone()
                author_id = post["author_id"] if post else None
            elif row["target_id"].startswith("erased:"):
                author_id = None  # the profile was erased; its handle may belong to someone else now
            else:
                found = conn.execute("SELECT id FROM authors WHERE public_id=?", (row["target_id"],)).fetchone()
                author_id = found["id"] if found else None
            # a post that is no longer published is already off the site: the notice is still answered
            if decision is not None and post is not None and post["status"] == "published":
                self._decide_post(conn, admin, post, decision, check_hash=False)
                decision_event = conn.execute(
                    "SELECT id FROM moderation_events WHERE post_id=? AND action='removed' "
                    "ORDER BY id DESC LIMIT 1", (post["id"],)).fetchone()["id"]
                removed_post = post["id"]
            elif decision is not None:
                mail_outcome = "unpublished"  # already off the site: do not claim we removed it now
            event = self._event(
                conn, post["id"] if post else None, author_id, "admin", "notice_decided",
                admin_id=admin["user_id"], scope=decision["scope"] if decision else None,
                reason_code=decision["reason_code"] if decision else None,
                note=f"notice {row['id']}: {outcome}")
            now = self._iso(self.clock())
            conn.execute("UPDATE notices SET decided_at=?, decision_event_id=?, "
                         "status=CASE ? WHEN 'actioned' THEN 'actioned' ELSE 'dismissed' END WHERE id=?",
                         (now, decision_event or event, outcome, row["id"]))
            view = self._notice_view(row)
            conn.commit()
        if removed_post:
            self._apply_media_state(removed_post, "removed")
        email = view["reporter"]["email"]
        if email:
            lang = json.loads(self._open_text(row["snapshot"], f"notice:{row['id']}:snapshot")).get("lang", "en")
            until = self._iso(add_months(self.clock(), REDRESS_MONTHS))
            self._mail_later(email, *pages.notice_decision_mail(lang, mail_outcome, until))
        return {"status": outcome}

    def admin_log(self, token: str | None, cursor: str | None = None) -> dict:
        self._admin_for_token(token)
        if cursor is not None and not re.fullmatch(r"[0-9]{1,12}", cursor):
            raise self.APIError(400, "Bad cursor.", "platepal_bad_request")
        with self.db_lock, self._connect() as conn:
            rows = conn.execute(
                "SELECT * FROM moderation_events WHERE id < ? ORDER BY id DESC LIMIT ?",
                (int(cursor) if cursor else 2 ** 62, LOG_PAGE + 1)).fetchall()
        page = rows[:LOG_PAGE]
        return {"events": [dict(row) for row in page],
                "next_cursor": str(page[-1]["id"]) if len(rows) > LOG_PAGE else None}


@routes.route("POST", "/v1/admin/login")
def admin_login_route(handler) -> None:
    handler.app._require_admin_surface()
    handler._json(200, handler.app.admin_login(handler._read_json(), handler._client_ip()))


@routes.route("POST", "/v1/admin/logout")
def admin_logout_route(handler) -> None:
    handler.app._require_admin_surface()
    handler._json(200, handler.app.admin_logout(handler._bearer()))


@routes.route("GET", "/v1/admin/queue")
def admin_queue_route(handler) -> None:
    handler.app._require_admin_surface()
    lane = parse_qs(urlsplit(handler.path).query).get("lane", ["review"])[0]
    handler._json(200, handler.app.admin_queue(handler._bearer(), lane))


@routes.route("GET", "/v1/admin/posts/<post_id>")
def admin_post_route(handler, post_id: str) -> None:
    handler.app._require_admin_surface()
    handler._json(200, handler.app.admin_post(handler._bearer(), post_id))


@routes.route("GET", "/v1/admin/posts/<post_id>/image/<variant>")
def admin_post_image_route(handler, post_id: str, variant: str) -> None:
    handler.app._require_admin_surface()
    data, content_type = handler.app.admin_post_image(handler._bearer(), post_id, variant)
    handler._send(200, {"Content-Type": content_type,  # no Cache-Control: answered no-store
                        "Content-Security-Policy": "default-src 'none'; sandbox"}, data)


@routes.route("POST", "/v1/admin/posts/<post_id>/decision")
def admin_post_decision_route(handler, post_id: str) -> None:
    handler.app._require_admin_surface()
    handler._json(200, handler.app.admin_post_decision(handler._bearer(), post_id, handler._read_json()))


@routes.route("GET", "/v1/admin/log")
def admin_log_route(handler) -> None:
    handler.app._require_admin_surface()
    cursor = parse_qs(urlsplit(handler.path).query).get("cursor", [None])[0]
    handler._json(200, handler.app.admin_log(handler._bearer(), cursor))


@routes.route("GET", "/v1/admin/notices")
def admin_notices_route(handler) -> None:
    handler.app._require_admin_surface()
    handler._json(200, handler.app.admin_notices(handler._bearer()))


@routes.route("POST", "/v1/admin/notices/<notice_id>/decision")
def admin_notice_decision_route(handler, notice_id: str) -> None:
    handler.app._require_admin_surface()
    handler._json(200, handler.app.admin_notice_decision(handler._bearer(), notice_id, handler._read_json()))
