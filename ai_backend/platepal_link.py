"""Optional, voluntary link between a PlatePal account and a Tracker account.

Protocol (docs: ai_backend/README.md, "PlatePal account link"):

1. Tracker app, signed in: ``POST /v1/link/start`` with a PKCE challenge.
2. PlatePal app confirms with the user, asks its Firebase function for a
   short-lived Ed25519-signed token (``act=link``) bound to the link id and the
   challenge, and posts it to ``POST /v1/link/complete``.
3. Tracker app: ``POST /v1/link/confirm`` with the PKCE verifier activates it.

The server stores only an HMAC of the Firebase uid (``sub``, computed by the
function), the Tracker user id and timestamps. PlatePal later signs ``push``
and ``unlink`` tokens the same way; nothing else authenticates PlatePal.

Methods are a mixin of ``TrackerAIApp`` and raise ``self.APIError``.
"""
from __future__ import annotations

import base64
import binascii
import hashlib
import hmac
import json
import re
import secrets
import sqlite3
from datetime import timedelta
from typing import Any

TOKEN_AUDIENCE = "platepal-tracker"
TOKEN_DOMAIN = b"platepal-tracker-link-v1\n"
LINK_TTL = timedelta(minutes=10)
INBOX_TTL = timedelta(days=30)
INBOX_MAX_ITEMS = 100
INBOX_DAILY_PUSHES = 50
MAX_TOKEN_LIFETIME = 300
CLOCK_SKEW = 60
MAX_ITEM_BYTES = 16 * 1024

# Same limits as the platepal://create-plate / platepaltracker://import-dish contract v1.
NAME_MAX = 100
DESCRIPTION_MAX = 500
INGREDIENTS_MAX = 50
INGREDIENT_MAX = 100

_B64URL = re.compile(r"^[A-Za-z0-9_-]+$")
_SUB = re.compile(r"^[0-9a-f]{64}$")
_ID = re.compile(r"^[A-Za-z0-9_-]{16,64}$")
_REF = re.compile(r"^[A-Za-z0-9_-]{1,64}$")
_DATE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
_ROLES = ("joined", "hosted")


def b64u_decode(value: str) -> bytes:
    if not isinstance(value, str) or not _B64URL.match(value):
        raise ValueError("not base64url")
    return base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))


def b64u_encode(raw: bytes) -> str:
    return base64.urlsafe_b64encode(raw).decode("ascii").rstrip("=")


def pkce_challenge(verifier: str) -> str:
    return b64u_encode(hashlib.sha256(verifier.encode("ascii")).digest())


def item_hash(item: dict) -> str:
    """Hash the signed push token commits to (canonical JSON of the item)."""
    canonical = json.dumps(item, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(canonical.encode("utf-8")).hexdigest()


def _forbidden(text: str, newlines: bool = False) -> bool:
    for ch in text:
        o = ord(ch)
        if o < 0x20 and not (newlines and ch in "\n\t"):
            return True
        if (0x7F <= o <= 0x9F or 0x200B <= o <= 0x200F or 0x202A <= o <= 0x202E
                or 0x2066 <= o <= 0x2069 or o == 0xFEFF or 0xD800 <= o <= 0xDFFF):
            return True
    return False


class PlatePalLinkMixin:
    LINK_SCHEMA = """
        CREATE TABLE IF NOT EXISTS platepal_links (
            user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
            pf_sub TEXT NOT NULL UNIQUE,
            created_at TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS platepal_link_attempts (
            id TEXT PRIMARY KEY,
            user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
            challenge TEXT NOT NULL,
            created_at TEXT NOT NULL,
            expires_at TEXT NOT NULL,
            pf_sub TEXT,
            completed_at TEXT
        );
        CREATE INDEX IF NOT EXISTS idx_platepal_link_attempts_user
            ON platepal_link_attempts(user_id);
        CREATE TABLE IF NOT EXISTS platepal_token_jti (
            jti TEXT PRIMARY KEY,
            exp REAL NOT NULL
        );
        CREATE TABLE IF NOT EXISTS platepal_inbox (
            id TEXT PRIMARY KEY,
            user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
            ref TEXT NOT NULL,
            created_at TEXT NOT NULL,
            expires_at TEXT NOT NULL,
            payload TEXT NOT NULL,
            UNIQUE (user_id, ref)
        );
        CREATE INDEX IF NOT EXISTS idx_platepal_inbox_user ON platepal_inbox(user_id, created_at);
    """

    def _init_link(self, env: dict) -> None:
        raw = (env.get("PLATEPAL_TRACKER_LINK_PUBLIC_KEY") or "").strip()
        self._link_key = None
        if not raw:
            return
        try:
            from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
            self._link_key = Ed25519PublicKey.from_public_bytes(b64u_decode(raw.rstrip("=")))
        except Exception as exc:  # misconfiguration must be loud at start-up
            raise ValueError("PLATEPAL_TRACKER_LINK_PUBLIC_KEY must be a base64url Ed25519 key") from exc

    def link_available(self) -> bool:
        return self._link_key is not None

    def _require_link(self) -> None:
        if not self.link_available():
            raise self.APIError(503, "Linking with PlatePal is not available.",
                                "platepal_link_unavailable", "server_error")

    # -- tokens ---------------------------------------------------------
    def _verify_link_token(self, token: Any, action: str) -> dict:
        """Check signature, audience, action, expiry and single use of a PlatePal token."""
        self._require_link()
        bad = self.APIError(401, "The PlatePal token is invalid or expired.",
                            "platepal_link_bad_token", "authentication_error")
        if not isinstance(token, str) or len(token) > 2048 or token.count(".") != 1:
            raise bad
        payload_part, sig_part = token.split(".")
        try:
            payload = b64u_decode(payload_part)
            signature = b64u_decode(sig_part)
            self._link_key.verify(signature, TOKEN_DOMAIN + payload)
            claims = json.loads(payload.decode("utf-8"))
        except Exception:
            raise bad
        if not isinstance(claims, dict) or claims.get("aud") != TOKEN_AUDIENCE \
                or claims.get("act") != action or claims.get("v") != 1:
            raise bad
        now = self.clock().timestamp()
        iat, exp, jti, sub = claims.get("iat"), claims.get("exp"), claims.get("jti"), claims.get("sub")
        if not all(isinstance(x, (int, float)) and not isinstance(x, bool) for x in (iat, exp)):
            raise bad
        if exp <= now or iat > now + CLOCK_SKEW or exp - iat > MAX_TOKEN_LIFETIME:
            raise bad
        if not isinstance(jti, str) or not _ID.match(jti) or not isinstance(sub, str) \
                or not _SUB.match(sub):
            raise bad
        with self.db_lock, self._connect() as conn:
            conn.execute("DELETE FROM platepal_token_jti WHERE exp<?", (now,))
            try:
                conn.execute("INSERT INTO platepal_token_jti(jti, exp) VALUES (?,?)", (jti, exp))
            except sqlite3.IntegrityError:
                raise bad
            conn.commit()
        return claims

    # -- link handshake ---------------------------------------------------
    def _link_row(self, conn: sqlite3.Connection, user_id: int):
        return conn.execute("SELECT * FROM platepal_links WHERE user_id=?", (user_id,)).fetchone()

    def link_status(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        with self.db_lock, self._connect() as conn:
            row = self._link_row(conn, int(user["id"]))
            pending = conn.execute(
                "SELECT 1 FROM platepal_link_attempts WHERE user_id=? AND expires_at>?",
                (user["id"], self._iso_now())).fetchone()
        return {"available": self.link_available(), "linked": row is not None,
                "since": row["created_at"] if row else None, "pending": pending is not None}

    # Bound by TrackerAIApp (the module may run as __main__, so no import back).
    APIError: Any = None
    _iso: Any = None

    def _iso_now(self) -> str:
        return self._iso(self.clock())

    def link_start(self, token: str | None, body: Any, ip: str = "") -> dict:
        self._require_link()
        user = self._account_for_token(token, touch=True)
        if not isinstance(body, dict) or not isinstance(body.get("challenge"), str) \
                or not re.fullmatch(r"[A-Za-z0-9_-]{43}", body["challenge"]):
            raise self.APIError(400, "challenge must be a base64url SHA-256.", "platepal_bad_request")
        self._throttle_check("link:start", f"u{user['id']}", 10, 3600, "platepal_link_rate_limit",
                             "Too many link attempts. Try again later.")
        self._throttle_hit("link:start", f"u{user['id']}")
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            if self._link_row(conn, int(user["id"])):
                raise self.APIError(409, "This account is already connected to PlatePal.",
                                    "platepal_link_exists")
            conn.execute("DELETE FROM platepal_link_attempts WHERE user_id=?", (user["id"],))
            link_id = secrets.token_urlsafe(24)
            expires = now + LINK_TTL
            conn.execute(
                "INSERT INTO platepal_link_attempts(id, user_id, challenge, created_at, expires_at) "
                "VALUES (?,?,?,?,?)", (link_id, user["id"], body["challenge"], self._iso(now), self._iso(expires)))
            conn.commit()
        return {"link_id": link_id, "expires_at": self._iso(expires)}

    @staticmethod
    def _mask_email(email: str) -> str:
        local, _, domain = (email or "").partition("@")
        return f"{local[:2]}\u2022\u2022\u2022@{domain}" if domain else "\u2022\u2022\u2022"

    def link_hint(self, link_id: str, ip: str = "") -> dict:
        """Masked address of the account that started a link, for PlatePal's confirmation screen."""
        self._require_link()
        ip_key = self._ip_hash(ip or "unknown")
        self._throttle_check("link:hint", ip_key, 30, 600, "platepal_link_rate_limit",
                             "Too many requests. Try again later.")
        self._throttle_hit("link:hint", ip_key)
        if not isinstance(link_id, str) or not _ID.match(link_id):
            raise self.APIError(404, "This link request does not exist or has expired.",
                                "platepal_link_not_found")
        with self.db_lock, self._connect() as conn:
            row = conn.execute(
                "SELECT a.expires_at, a.pf_sub, u.email FROM platepal_link_attempts a "
                "JOIN users u ON u.id=a.user_id WHERE a.id=?", (link_id,)).fetchone()
        if not row or row["expires_at"] <= self._iso_now() or row["pf_sub"]:
            raise self.APIError(404, "This link request does not exist or has expired.",
                                "platepal_link_not_found")
        return {"masked_email": self._mask_email(row["email"]), "expires_at": row["expires_at"]}

    def link_complete(self, body: Any, ip: str = "") -> dict:
        ip_key = self._ip_hash(ip or "unknown")
        self._throttle_check("link:complete", ip_key, 20, 600, "platepal_link_rate_limit",
                             "Too many requests. Try again later.")
        self._throttle_hit("link:complete", ip_key)
        if not isinstance(body, dict):
            raise self.APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        claims = self._verify_link_token(body.get("token"), "link")
        link_id, challenge = claims.get("lid"), claims.get("c")
        gone = self.APIError(404, "This link request does not exist or has expired.",
                             "platepal_link_not_found")
        if not isinstance(link_id, str) or not isinstance(challenge, str):
            raise gone
        with self.db_lock, self._connect() as conn:
            row = conn.execute("SELECT * FROM platepal_link_attempts WHERE id=?", (link_id,)).fetchone()
            if not row or row["expires_at"] <= self._iso_now() or row["pf_sub"] \
                    or not hmac.compare_digest(row["challenge"], challenge):
                raise gone
            if conn.execute("SELECT 1 FROM platepal_links WHERE pf_sub=?", (claims["sub"],)).fetchone():
                raise self.APIError(409, "This PlatePal account is already connected to a Tracker "
                                         "account.", "platepal_link_conflict")
            conn.execute("UPDATE platepal_link_attempts SET pf_sub=?, completed_at=? WHERE id=?",
                         (claims["sub"], self._iso(self.clock()), link_id))
            conn.commit()
        return {"ok": True}

    def link_confirm(self, token: str | None, body: Any) -> dict:
        self._require_link()
        user = self._account_for_token(token, touch=True)
        if not isinstance(body, dict) or not isinstance(body.get("link_id"), str) \
                or not isinstance(body.get("verifier"), str) \
                or not re.fullmatch(r"[A-Za-z0-9_-]{43,128}", body["verifier"]):
            raise self.APIError(400, "link_id and verifier are required.", "platepal_bad_request")
        self._throttle_check("link:confirm", f"u{user['id']}", 30, 3600, "platepal_link_rate_limit",
                             "Too many link attempts. Try again later.")
        self._throttle_hit("link:confirm", f"u{user['id']}")
        gone = self.APIError(404, "This link request does not exist or has expired.",
                             "platepal_link_not_found")
        with self.db_lock, self._connect() as conn:
            row = conn.execute("SELECT * FROM platepal_link_attempts WHERE id=? AND user_id=?",
                               (body["link_id"], user["id"])).fetchone()
            if not row or row["expires_at"] <= self._iso_now():
                raise gone
            if not row["pf_sub"]:
                raise self.APIError(409, "PlatePal has not confirmed yet.", "platepal_link_pending")
            if not hmac.compare_digest(pkce_challenge(body["verifier"]), row["challenge"]):
                raise self.APIError(403, "The verifier does not match.", "platepal_link_bad_verifier")
            try:
                now_iso = self._iso_now()
                conn.execute("INSERT INTO platepal_links(user_id, pf_sub, created_at) VALUES (?,?,?)",
                             (user["id"], row["pf_sub"], now_iso))
            except sqlite3.IntegrityError:
                raise self.APIError(409, "This PlatePal account is already connected to a Tracker "
                                         "account.", "platepal_link_conflict")
            conn.execute("DELETE FROM platepal_link_attempts WHERE user_id=?", (user["id"],))
            conn.commit()
        return {"linked": True, "since": now_iso}

    def _delete_link(self, conn: sqlite3.Connection, user_id: int) -> None:
        conn.execute("DELETE FROM platepal_inbox WHERE user_id=?", (user_id,))
        conn.execute("DELETE FROM platepal_link_attempts WHERE user_id=?", (user_id,))
        conn.execute("DELETE FROM platepal_links WHERE user_id=?", (user_id,))

    def link_unlink(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        with self.db_lock, self._connect() as conn:
            self._delete_link(conn, int(user["id"]))
            conn.commit()
        return {"ok": True}

    def link_unlink_from_platepal(self, body: Any, ip: str = "") -> dict:
        ip_key = self._ip_hash(ip or "unknown")
        self._throttle_check("link:unlink", ip_key, 20, 600, "platepal_link_rate_limit",
                             "Too many requests. Try again later.")
        self._throttle_hit("link:unlink", ip_key)
        if not isinstance(body, dict):
            raise self.APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        claims = self._verify_link_token(body.get("token"), "unlink")
        with self.db_lock, self._connect() as conn:
            row = conn.execute("SELECT user_id FROM platepal_links WHERE pf_sub=?",
                               (claims["sub"],)).fetchone()
            if row:
                self._delete_link(conn, int(row["user_id"]))
                conn.commit()
        return {"ok": True}

    # -- inbox ------------------------------------------------------------
    def validate_inbox_item(self, item: Any) -> dict:
        def bad(message: str):
            return self.APIError(400, message, "platepal_bad_inbox_item")

        if not isinstance(item, dict):
            raise bad("item must be a JSON object.")
        name, description = item.get("name"), item.get("description")
        ingredients, ref = item.get("ingredients"), item.get("ref")
        if not isinstance(name, str) or not name.strip() or len(name.strip()) > NAME_MAX \
                or _forbidden(name):
            raise bad("name is invalid.")
        if description is not None and (not isinstance(description, str)
                                        or len(description.strip()) > DESCRIPTION_MAX
                                        or _forbidden(description, newlines=True)):
            raise bad("description is invalid.")
        if not isinstance(ingredients, list) or len(ingredients) > INGREDIENTS_MAX:
            raise bad("ingredients are invalid.")
        for entry in ingredients:
            if not isinstance(entry, str) or not entry.strip() or len(entry.strip()) > INGREDIENT_MAX \
                    or _forbidden(entry):
                raise bad("ingredients are invalid.")
        if not isinstance(ref, str) or not _REF.match(ref):
            raise bad("ref is invalid.")
        role, plate_date = item.get("role"), item.get("plate_date")
        if role not in _ROLES:
            raise bad("role is invalid.")
        if plate_date is not None and (not isinstance(plate_date, str) or not _DATE.match(plate_date)):
            raise bad("plate_date is invalid.")
        clean = {"ref": ref, "role": role, "name": name.strip(),
                 "ingredients": [e.strip() for e in ingredients]}
        if description is not None and description.strip():
            clean["description"] = description.strip()
        if plate_date:
            clean["plate_date"] = plate_date
        return clean

    def inbox_push(self, body: Any, ip: str = "") -> dict:
        ip_key = self._ip_hash(ip or "unknown")
        self._throttle_check("inbox:ip", ip_key, 120, 600, "platepal_link_rate_limit",
                             "Too many requests. Try again later.")
        self._throttle_hit("inbox:ip", ip_key)
        if not isinstance(body, dict):
            raise self.APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        claims = self._verify_link_token(body.get("token"), "push")
        item = body.get("item")
        if len(json.dumps(item, ensure_ascii=False).encode("utf-8")) > MAX_ITEM_BYTES:
            raise self.APIError(413, "Item is too large.", "platepal_bad_inbox_item")
        if not isinstance(item, dict) or not isinstance(claims.get("h"), str) \
                or not hmac.compare_digest(claims["h"], item_hash(item)):
            raise self.APIError(401, "The PlatePal token does not match the item.",
                                "platepal_link_bad_token", "authentication_error")
        clean = self.validate_inbox_item(item)
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            link = conn.execute("SELECT user_id FROM platepal_links WHERE pf_sub=?",
                                (claims["sub"],)).fetchone()
            if not link:
                raise self.APIError(404, "This PlatePal account is not connected.",
                                    "platepal_not_linked")
            user_id = int(link["user_id"])
        self._throttle_check("inbox:link", f"u{user_id}", INBOX_DAILY_PUSHES, 86400,
                             "platepal_inbox_rate_limit", "Too many plates sent today.")
        self._throttle_hit("inbox:link", f"u{user_id}")
        with self.db_lock, self._connect() as conn:
            existing = conn.execute("SELECT id FROM platepal_inbox WHERE user_id=? AND ref=?",
                                    (user_id, clean["ref"])).fetchone()
            count = conn.execute("SELECT COUNT(*) FROM platepal_inbox WHERE user_id=?",
                                 (user_id,)).fetchone()[0]
            if not existing and count >= INBOX_MAX_ITEMS:
                raise self.APIError(409, "The Tracker inbox is full.", "platepal_inbox_full")
            item_id = existing["id"] if existing else secrets.token_urlsafe(18)
            payload = self._encrypt_text(
                json.dumps(clean, ensure_ascii=False, separators=(",", ":")),
                user_id, "inbox:" + item_id)
            conn.execute(
                "INSERT INTO platepal_inbox(id, user_id, ref, created_at, expires_at, payload) "
                "VALUES (?,?,?,?,?,?) ON CONFLICT(user_id, ref) DO UPDATE SET "
                "payload=excluded.payload, created_at=excluded.created_at, "
                "expires_at=excluded.expires_at",
                (item_id, user_id, clean["ref"], self._iso(now), self._iso(now + INBOX_TTL), payload))
            conn.commit()
        return {"ok": True}

    def inbox_list(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        with self.db_lock, self._connect() as conn:
            rows = conn.execute(
                "SELECT id, created_at, payload FROM platepal_inbox WHERE user_id=? AND expires_at>? "
                "ORDER BY created_at DESC", (user["id"], self._iso_now())).fetchall()
        items = []
        for row in rows:
            try:
                data = json.loads(self._decrypt_text(row["payload"], int(user["id"]), "inbox:" + row["id"]))
            except Exception:
                continue
            items.append({"id": row["id"], "received_at": row["created_at"], **data})
        return {"items": items}

    def inbox_delete(self, token: str | None, item_id: str) -> dict:
        user = self._account_for_token(token, touch=True)
        with self.db_lock, self._connect() as conn:
            conn.execute("DELETE FROM platepal_inbox WHERE user_id=? AND id=?", (user["id"], item_id))
            conn.commit()
        return {"ok": True}

    # -- retention / export ------------------------------------------------
    def link_retention(self, conn: sqlite3.Connection) -> dict[str, int]:
        now = self.clock()
        return {
            "inbox": conn.execute("DELETE FROM platepal_inbox WHERE expires_at<?", (self._iso(now),)).rowcount,
            "link_attempts": conn.execute("DELETE FROM platepal_link_attempts WHERE expires_at<?",
                                          (self._iso(now),)).rowcount,
            "link_tokens": conn.execute("DELETE FROM platepal_token_jti WHERE exp<?",
                                        (now.timestamp(),)).rowcount,
        }

    def link_export(self, conn: sqlite3.Connection, user_id: int) -> dict:
        link = self._link_row(conn, user_id)
        items = []
        for row in conn.execute("SELECT id, created_at, expires_at, payload FROM platepal_inbox "
                                "WHERE user_id=? ORDER BY created_at", (user_id,)).fetchall():
            try:
                data = json.loads(self._decrypt_text(row["payload"], user_id, "inbox:" + row["id"]))
            except Exception:
                continue
            items.append({"received_at": row["created_at"], "expires_at": row["expires_at"], **data})
        return {"connected_since": link["created_at"] if link else None, "inbox": items}
