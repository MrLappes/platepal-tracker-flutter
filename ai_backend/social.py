"""Feature switches shared by the social and showcase endpoints.

``PLATEPAL_TRACKER_SOCIAL``: ``off`` (default), ``friends`` or ``showcase``.
``PLATEPAL_TRACKER_SHOWCASE``: public showcase reads on or off (default on).
``PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS``: ``all`` (default) or ``admin``.

Methods are a mixin of ``TrackerAIApp`` and raise ``self.APIError`` and
``self.ConfigError``.
"""
from __future__ import annotations

import re
import sqlite3
from datetime import timedelta
from pathlib import Path
from typing import Any

import routes
from platepal_link import _forbidden

SOCIAL_LEVELS = {"off": 0, "friends": 1, "showcase": 2}
_OFF_VALUES = ("0", "false", "no", "off")

RULES_VERSION = "2026-12-22"
AVATARS = ("tilli-1", "tilli-2", "tilli-3", "tilli-4")
HANDLE_CHANGE_DAYS = 30
RESERVED_PATH = Path(__file__).resolve().parent / "wordlists" / "reserved_handles.txt"
_HANDLE_RE = re.compile(r"^[a-z][a-z0-9_]{2,19}$")
_LOCALE_RE = re.compile(r"^[a-z]{2,3}(-[A-Za-z0-9]{2,8})?$")
_reserved_cache: frozenset[str] | None = None


def reserved_handles() -> frozenset[str]:
    """Words nobody may take as a handle; a missing file raises (fail closed)."""
    global _reserved_cache
    if _reserved_cache is None:
        try:
            text = RESERVED_PATH.read_text(encoding="utf-8")
        except OSError as error:
            raise RuntimeError(f"reserved handle list missing: {RESERVED_PATH.name}") from error
        words = frozenset(w.strip().lower() for w in text.split())
        if not words:
            raise RuntimeError("reserved handle list is empty")
        _reserved_cache = words
    return _reserved_cache


def validate_handle(value: Any) -> str:
    if not isinstance(value, str) or not _HANDLE_RE.match(value):
        raise ValueError("Handle: 3 to 20 characters, a to z, 0 to 9 and _, starting with a letter.")
    if value in reserved_handles():
        raise ValueError("That handle is reserved.")
    return value


def validate_display_name(value: Any) -> str:
    if not isinstance(value, str):
        raise ValueError("Display name must be text.")
    name = value.strip()
    if not 1 <= len(name) <= 30 or _forbidden(name):
        raise ValueError("Display name: 1 to 30 characters, no control characters.")
    return name


class SocialMixin:
    def _init_social(self, env: dict[str, Any]) -> None:
        mode = str(env.get("PLATEPAL_TRACKER_SOCIAL", "off")).strip().lower() or "off"
        if mode not in SOCIAL_LEVELS:
            raise self.ConfigError("PLATEPAL_TRACKER_SOCIAL must be off, friends or showcase")
        submissions = str(env.get("PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS", "all")).strip().lower() or "all"
        if submissions not in ("all", "admin"):
            raise self.ConfigError("PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS must be all or admin")
        if mode == "showcase" and submissions == "all":
            raise self.ConfigError(
                "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS=all needs the plan 'Opening submissions'; "
                "set it to admin")
        self.social_mode = mode
        self.showcase_submissions = submissions
        reserved_handles()  # a missing list stops the start-up instead of allowing every handle
        self.showcase_on = str(env.get("PLATEPAL_TRACKER_SHOWCASE", "on")).strip().lower() not in _OFF_VALUES

    def _require_social(self, level: str) -> None:
        if SOCIAL_LEVELS[self.social_mode] < SOCIAL_LEVELS[level]:
            raise self.APIError(404, "Not found.", "platepal_not_found")
        if level == "showcase" and not self.showcase_on:
            raise self.APIError(503, "The showcase is switched off.", "platepal_showcase_off",
                                "server_error")

    # -- authors and the community profile ------------------------------------
    def _bad_profile(self, message: str) -> Any:
        return self.APIError(400, message, "platepal_bad_profile")

    def _author_for_user(self, conn: sqlite3.Connection, user_id: int) -> sqlite3.Row | None:
        return conn.execute(
            "SELECT a.*, p.handle, p.handle_changed_at FROM authors a "
            "JOIN social_profiles p ON p.author_id = a.id WHERE a.user_id=?",
            (int(user_id),)).fetchone()

    def _can_submit(self, conn: sqlite3.Connection, user_id: int) -> bool:
        """A joined author may submit; while submissions are ``admin`` only a confirmed admin.

        An enrolment whose TOTP was never confirmed does not count.
        """
        if self._author_for_user(conn, user_id) is None:
            return False
        return self.showcase_submissions == "all" or self._is_confirmed_admin(conn, user_id)

    def _me_payload(self, conn: sqlite3.Connection, user_id: int) -> dict:
        author = self._author_for_user(conn, user_id)
        payload: dict[str, Any] = {
            "joined": author is not None,
            "can_submit": self._can_submit(conn, user_id),
            "submissions": self.showcase_submissions,
            "rules_version": RULES_VERSION,
        }
        if author is not None:
            payload["profile"] = {"handle": author["handle"], "display_name": author["display_name"],
                                  "avatar": author["avatar"], "public_id": author["public_id"]}
        return payload

    def _require_author(self, token: str | None) -> tuple[sqlite3.Row, sqlite3.Row]:
        user = self._account_for_token(token, touch=True)
        with self.db_lock, self._connect() as conn:
            author = self._author_for_user(conn, user["id"])
        if author is None:
            raise self.APIError(403, "Create your community profile first.",
                                "platepal_profile_required")
        return user, author

    def social_me(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        with self.db_lock, self._connect() as conn:
            return self._me_payload(conn, user["id"])

    def social_put_profile(self, token: str | None, body: Any) -> dict:
        user = self._account_for_token(token, touch=True)
        if not isinstance(body, dict):
            raise self._bad_profile("Request body must be a JSON object.")
        try:
            handle = validate_handle(body.get("handle"))
            display_name = validate_display_name(body.get("display_name"))
        except ValueError as error:
            raise self._bad_profile(str(error)) from None
        avatar = body.get("avatar")
        if avatar not in AVATARS:
            raise self._bad_profile("Pick one of the avatars.")
        locale = body.get("locale")
        if locale is not None and not (isinstance(locale, str) and _LOCALE_RE.match(locale)):
            raise self._bad_profile("locale is invalid.")
        now = self.clock()
        stamp = self._iso(now)
        with self.db_lock, self._connect() as conn:
            author = self._author_for_user(conn, user["id"])
            if author is None:
                self._check_may_join(conn, user, body)
                self._insert_author(conn, user["id"], handle, display_name, avatar, locale, stamp)
            else:
                self._update_author(conn, author, handle, display_name, avatar, locale, now)
            conn.commit()
            return self._me_payload(conn, user["id"])

    def _check_may_join(self, conn: sqlite3.Connection, user: sqlite3.Row, body: dict) -> None:
        if not user["email_verified_at"]:
            raise self.APIError(403, "Confirm your e-mail address first.", "platepal_email_unverified")
        if body.get("rules_version") != RULES_VERSION or body.get("age_16") is not True:
            raise self.APIError(403, "Accept the community rules and confirm you are 16 or older.",
                                "platepal_rules_required")
        if self.showcase_submissions == "admin" and not self._is_confirmed_admin(conn, user["id"]):
            raise self.APIError(403, "The showcase is not open for submissions yet.",
                                "platepal_showcase_paused")

    def _insert_author(self, conn, user_id, handle, display_name, avatar, locale, stamp) -> None:
        try:
            cursor = conn.execute(
                "INSERT INTO authors(kind, user_id, public_id, display_name, avatar, locale, "
                "rules_version, rules_accepted_at, age_confirmed_at, created_at) "
                "VALUES ('tracker',?,?,?,?,?,?,?,?,?)",
                (user_id, handle, display_name, avatar, locale, RULES_VERSION, stamp, stamp, stamp))
            conn.execute("INSERT INTO social_profiles(author_id, handle, handle_changed_at) "
                         "VALUES (?,?,?)", (cursor.lastrowid, handle, stamp))
        except sqlite3.IntegrityError:
            conn.rollback()
            raise self.APIError(409, "That handle is taken.", "platepal_handle_taken") from None

    def _update_author(self, conn, author, handle, display_name, avatar, locale, now) -> None:
        stamp = self._iso(now)
        changed_at = author["handle_changed_at"]
        if handle != author["handle"]:
            since = self._parse_iso(changed_at) if changed_at else None
            if since is not None and now - since < timedelta(days=HANDLE_CHANGE_DAYS):
                raise self._bad_profile("You can change your handle once every 30 days.")
            changed_at = stamp
        try:
            conn.execute("UPDATE social_profiles SET handle=?, handle_changed_at=? WHERE author_id=?",
                         (handle, changed_at, author["id"]))
            conn.execute("UPDATE authors SET public_id=?, display_name=?, avatar=?, "
                         "locale=COALESCE(?, locale) WHERE id=?",
                         (handle, display_name, avatar, locale, author["id"]))
        except sqlite3.IntegrityError:
            conn.rollback()
            raise self.APIError(409, "That handle is taken.", "platepal_handle_taken") from None

    def social_delete_profile(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        with self.db_lock, self._connect() as conn:
            conn.execute("DELETE FROM authors WHERE user_id=?", (user["id"],))
            conn.commit()
            return self._me_payload(conn, user["id"])


@routes.route("GET", "/v1/social/me")
def social_me_route(handler) -> None:
    handler.app._require_social("showcase")
    handler._json(200, handler.app.social_me(handler._bearer()))


@routes.route("PUT", "/v1/social/profile")
def social_put_profile_route(handler) -> None:
    handler.app._require_social("showcase")
    handler._json(200, handler.app.social_put_profile(handler._bearer(), handler._read_json()))


@routes.route("DELETE", "/v1/social/profile")
def social_delete_profile_route(handler) -> None:
    handler.app._require_social("showcase")
    handler._json(200, handler.app.social_delete_profile(handler._bearer()))


# Placeholders: later tasks replace the bodies.
@routes.route("GET", "/v1/showcase/posts")
def showcase_posts(handler) -> None:
    handler.app._require_social("showcase")
    handler._json_public(200, {"posts": []})


@routes.route("GET", "/v1/admin/queue")
def admin_queue(handler) -> None:
    handler.app._require_admin_surface()
    handler.app._admin_for_token(handler._bearer())
    handler._json(200, {"posts": []})
