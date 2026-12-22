"""Showcase posts: validation of the payload, submission and the author's own posts.

``clean_payload`` and ``content_hash`` are pure. ``ShowcaseMixin`` is a mixin of
``TrackerAIApp`` and raises ``self.APIError``.
"""
from __future__ import annotations

import base64
import binascii
import hashlib
import hmac
import json
import math
import os
import re
import secrets
import sqlite3
import statistics
from datetime import datetime
from typing import Any

import routes
import showcase_page
from integrity import request_hash_for
from social import is_visible_text

PAYLOAD_VERSION = 1
MAX_PAYLOAD_BYTES = 32 * 1024
TITLE_MAX, CAPTION_MAX, INGREDIENTS_MAX, NAME_MAX, UNIT_MAX, BARCODE_MAX = 80, 600, 50, 100, 20, 32
SERVINGS_MIN, SERVINGS_MAX = 0.5, 100
PER_100_KCAL_MAX, RECIPE_KCAL_MAX = 900, 20000
PER_100_GRAMS_MAX, RECIPE_GRAMS_MAX, RECIPE_SODIUM_MAX, AMOUNT_MAX = 100, 5000, 1000, 100000
CATEGORIES = ("breakfast", "lunch", "dinner", "snack")
LANGS = ("de", "en", "es")
NUTRITION_KEYS = ("calories", "protein", "carbs", "fat", "fiber", "sugar", "sodium")
TOP_KEYS = {"v", "title", "caption", "lang", "servings", "category", "ingredients", "nutrition"}
INGREDIENT_KEYS = {"name", "amount", "unit", "nutrition", "barcode"}

FEED_PAGE = 24
READS_PER_WINDOW, READ_WINDOW_SECONDS = 120, 600
IMPORT_WINDOW_SECONDS = 86400
ORIGINS = ("tracker", "platepal")
_ID_RE = re.compile(r"[A-Za-z0-9_-]{1,64}")
PUBLIC_SELECT = (
    "SELECT p.*, a.public_id AS a_public_id, a.public_name AS a_name, a.public_avatar AS a_avatar, "
    "a.kind AS a_kind, m.id AS m_id, m.width AS m_width, m.height AS m_height, m.colour AS m_colour "
    "FROM posts p JOIN authors a ON a.id = p.author_id LEFT JOIN post_media m ON m.id = p.media_id ")

POSTS_PER_DAY = 3
IN_REVIEW_MAX = 5
POSTS_STORED_MAX = 300
DISH_REF_MAX = 100
EVENT_FIELDS = {"admin_id", "scope", "reason_code", "note", "automated_detection", "model",
                "content_hash"}

_URL_RE = re.compile(r"https?://|www\.", re.IGNORECASE)
_DOMAIN_RE = re.compile(r"[^\W_]\.[A-Za-z]{2,10}(?![A-Za-z])")
_EMAIL_RE = re.compile(r"\S@\S")
_PHONE_RUN_RE = re.compile(r"[\d\s+\-/()]+")
_BARCODE_RE = re.compile(r"[0-9]{1,32}")


class PostRejected(ValueError):
    """The payload breaks a rule; the message is shown to the author."""


def _reject(message: str) -> PostRejected:
    return PostRejected(message)


def _text(value: Any, label: str, low: int, high: int, newlines: bool = False) -> str:
    if not isinstance(value, str):
        raise _reject(f"{label} must be text.")
    text = value.strip()
    if not low <= len(text) <= high:
        raise _reject(f"{label}: {low} to {high} characters." if low else f"{label}: up to {high} characters.")
    if text and not is_visible_text(text, newlines=newlines):
        raise _reject(f"{label} contains characters that are not allowed.")
    return text


def _no_contact_details(text: str, label: str) -> None:
    if _URL_RE.search(text) or _DOMAIN_RE.search(text):
        raise _reject(f"{label} must not contain links.")
    if _EMAIL_RE.search(text):
        raise _reject(f"{label} must not contain e-mail addresses.")
    for run in _PHONE_RUN_RE.findall(text):
        if sum(ch.isdigit() for ch in run) >= 7:
            raise _reject(f"{label} must not contain phone numbers.")


def _number(value: Any, label: str, high: float | None = None) -> int | float:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise _reject(f"{label} must be a number.")
    try:
        finite = math.isfinite(value)
    except OverflowError:
        finite = False
    if not finite or value < 0 or (high is not None and value > high):
        raise _reject(f"{label} must be a finite number from 0 to {high}." if high is not None
                      else f"{label} must be a finite number that is not negative.")
    return 0 if value == 0 else value  # -0.0 becomes 0


def _nutrition(value: Any, label: str, kcal_max: int, grams_max: int, sodium_max: int) -> dict:
    if not isinstance(value, dict) or set(value) != set(NUTRITION_KEYS):
        raise _reject(f"{label} needs exactly: {', '.join(NUTRITION_KEYS)}.")
    highs = {"calories": kcal_max, "sodium": sodium_max}
    return {key: _number(value[key], f"{label} {key}", highs.get(key, grams_max))
            for key in NUTRITION_KEYS}


def _ingredient(value: Any, include_nutrition: bool) -> dict:
    if not isinstance(value, dict) or not {"name", "amount"} <= set(value) <= INGREDIENT_KEYS:
        raise _reject("Each ingredient needs a name and an amount and nothing unknown.")
    out = {
        "name": _text(value["name"], "Ingredient name", 1, NAME_MAX),
        "amount": _number(value["amount"], "Amount", AMOUNT_MAX),
        "unit": _text(value.get("unit", ""), "Unit", 0, UNIT_MAX),
    }
    if include_nutrition and value.get("nutrition") is not None:
        out["nutrition"] = _nutrition(value["nutrition"], "Ingredient nutrition", PER_100_KCAL_MAX, PER_100_GRAMS_MAX, PER_100_GRAMS_MAX)
    elif value.get("nutrition") is not None:
        _nutrition(value["nutrition"], "Ingredient nutrition", PER_100_KCAL_MAX, PER_100_GRAMS_MAX, PER_100_GRAMS_MAX)  # still validated
    barcode = value.get("barcode")
    if barcode is not None and not (isinstance(barcode, str) and _BARCODE_RE.fullmatch(barcode)):
        raise _reject(f"Barcode: up to {BARCODE_MAX} digits.")
    out["barcode"] = barcode
    return out


def canonical_json(payload: dict) -> str:
    return json.dumps(payload, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def clean_payload(payload: Any, include_nutrition: bool) -> dict:
    """The canonical payload v1, or ``PostRejected``. ``nutrition`` goes at both levels without opt-in."""
    if not isinstance(payload, dict):
        raise _reject("The recipe must be an object.")
    unknown = set(payload) - TOP_KEYS
    if unknown:
        raise _reject("Unknown field: " + ", ".join(sorted(map(str, unknown))) + ".")
    version = payload.get("v")
    if isinstance(version, bool) or version != PAYLOAD_VERSION or not isinstance(version, int):
        raise _reject("Unsupported recipe version.")
    title = _text(payload.get("title"), "Title", 1, TITLE_MAX)
    caption = _text(payload.get("caption", ""), "Caption", 0, CAPTION_MAX, newlines=True)
    _no_contact_details(title, "The title")
    _no_contact_details(caption, "The caption")
    if payload.get("lang") not in LANGS:
        raise _reject("Language must be de, en or es.")
    servings = _number(payload.get("servings"), "Servings")
    if not SERVINGS_MIN <= servings <= SERVINGS_MAX:
        raise _reject("Servings: 0.5 to 100.")
    category = payload.get("category")
    if category is not None and category not in CATEGORIES:
        raise _reject("Unknown category.")
    rows = payload.get("ingredients")
    if not isinstance(rows, list) or not 1 <= len(rows) <= INGREDIENTS_MAX:
        raise _reject(f"1 to {INGREDIENTS_MAX} ingredients.")
    out: dict[str, Any] = {
        "v": PAYLOAD_VERSION, "title": title, "caption": caption, "lang": payload["lang"],
        "servings": servings, "category": category,
        "ingredients": [_ingredient(row, include_nutrition) for row in rows],
    }
    if payload.get("nutrition") is not None:
        recipe = _nutrition(payload["nutrition"], "Recipe nutrition", RECIPE_KCAL_MAX, RECIPE_GRAMS_MAX, RECIPE_SODIUM_MAX)
        if include_nutrition:
            out["nutrition"] = recipe
    if len(canonical_json(out).encode("utf-8")) > MAX_PAYLOAD_BYTES:
        raise _reject("The recipe is larger than 32 KiB.")
    return out


def content_hash(payload: dict, media_sha256: str) -> str:
    """SHA-256 hex of the canonical payload, a newline and the photo's hash."""
    return hashlib.sha256((canonical_json(payload) + "\n" + media_sha256).encode("utf-8")).hexdigest()


class ShowcaseMixin:
    def _bad_post(self, message: str) -> Any:
        return self.APIError(400, message, "platepal_bad_post")

    def _check_play_integrity(self, token: str | None, integrity_token: str | None,
                              request_hash: str | None) -> None:
        """Play Integrity for the three write routes of the community (profile, media, post)."""
        user = self._account_for_token(token)
        self.check_integrity(integrity_token, int(user["id"]), request_hash)

    # -- events ----------------------------------------------------------------
    def _event(self, conn: sqlite3.Connection, post_id: str | None, author_id: int | None,
               actor: str, action: str, **fields: Any) -> int:
        """The only writer of ``moderation_events``; returns the new event id."""
        unknown = set(fields) - EVENT_FIELDS
        if unknown:
            raise ValueError(f"unknown event fields: {sorted(unknown)}")
        columns = ["post_id", "author_id", "actor", "action", "created_at", *fields]
        values = [post_id, author_id, actor, action, self._iso(self.clock()), *fields.values()]
        cursor = conn.execute(
            f"INSERT INTO moderation_events({', '.join(columns)}) "
            f"VALUES ({', '.join('?' * len(columns))})", values)
        return int(cursor.lastrowid)

    # -- content ---------------------------------------------------------------
    def _post_payload(self, row: sqlite3.Row) -> dict:
        """The stored payload: sealed while not public, plain JSON once published."""
        stored = row["payload"]
        if stored.startswith(self._enc_prefix):
            stored = self._open_text(stored, f"post:{row['id']}")
        return json.loads(stored)

    def _delete_post_content(self, conn: sqlite3.Connection, post_id: str) -> list[str]:
        """Delete the post row and its media rows; returns the media ids.

        The one place that removes a post's content (withdrawal, erasure, retention). The files
        are not touched: the caller writes the event, commits, then deletes the files of the
        returned ids (``_media_delete_all``). A crash in between leaves files without a row, which
        the retention sweep removes.
        """
        media_ids = [r["id"] for r in conn.execute("SELECT id FROM post_media WHERE post_id=?", (post_id,))]
        conn.execute("DELETE FROM post_media WHERE post_id=?", (post_id,))
        conn.execute("DELETE FROM posts WHERE id=?", (post_id,))
        # the model's notes may quote the content; the log line itself stays for the 3 years
        conn.execute("UPDATE moderation_events SET note=NULL WHERE post_id=? AND model IS NOT NULL",
                     (post_id,))
        return media_ids

    def _set_published(self, conn: sqlite3.Connection, post: sqlite3.Row, admin: sqlite3.Row,
                       action: str) -> None:
        """The only code that writes the status ``published``.

        Needs an admin session row. Stores the payload as plain JSON, fills the columns the public
        feed reads, copies the author's name and avatar as approved and writes the event, all on
        ``conn``: the caller commits, then publishes the media files.
        """
        if (action, post["status"]) not in (("approved", "in_review"), ("restored", "rejected"),
                                            ("restored", "removed")):
            raise self.APIError(409, "This post has already been decided.", "platepal_already_decided")
        payload = self._post_payload(post)
        try:
            allowed = conn.execute(
                "UPDATE posts SET status='published', payload=?, title=?, lang=?, published_at=?, "
                "closed_at=NULL, friends_visible=1 WHERE id=? AND status=?",
                (canonical_json(payload), payload["title"], payload["lang"],
                 self._iso(self.clock()), post["id"], post["status"]))
        except sqlite3.IntegrityError:
            # the author posted the same dish again while this one was closed
            raise self.APIError(409, "This dish is already posted.", "platepal_post_exists") from None
        if allowed.rowcount != 1:
            raise self.APIError(409, "This post has already been decided.", "platepal_already_decided")
        conn.execute("UPDATE authors SET public_name=display_name, public_avatar=avatar WHERE id=?",
                     (post["author_id"],))
        self._event(conn, post["id"], post["author_id"], "admin", action,
                    admin_id=admin["user_id"], scope="showcase", content_hash=post["content_hash"],
                    automated_detection=1 if post["scan"] in ("flagged", "held") else 0)

    # -- submit ----------------------------------------------------------------
    def post_submit(self, token: str | None, body: Any, ip: str = "") -> dict:
        user, author = self._require_author(token)
        if not isinstance(body, dict):
            raise self._bad_post("Request body must be a JSON object.")
        if body.get("audience") != "everyone":
            raise self.APIError(400, "Only posts for everyone are available.",
                                "platepal_audience_unavailable")
        include_nutrition = body.get("include_nutrition", True)
        media_id = body.get("media_id")
        dish_ref = body.get("dish_ref")
        if not isinstance(include_nutrition, bool):
            raise self._bad_post("include_nutrition must be true or false.")
        if body.get("rights_confirmed") is not True:
            raise self._bad_post("Confirm that the photo and recipe are yours to share.")
        if not isinstance(media_id, str) or not media_id:
            raise self._bad_post("A photo is required.")
        if dish_ref is not None and not (isinstance(dish_ref, str) and 1 <= len(dish_ref) <= DISH_REF_MAX):
            raise self._bad_post("dish_ref is invalid.")
        try:
            payload = clean_payload(body.get("payload"), include_nutrition)
        except PostRejected as error:
            raise self._bad_post(str(error)) from None
        now = self.clock()
        stamp = self._iso(now)
        with self.db_lock, self._connect() as conn:
            if not self._can_submit(conn, user["id"]) or self._suspended(author, now):
                raise self.APIError(403, "Posting is not available for your account right now.",
                                    "platepal_showcase_paused")
            media = conn.execute("SELECT * FROM post_media WHERE id=? AND owner_id=? AND post_id IS NULL",
                                 (media_id, author["id"])).fetchone()
            if media is None:
                raise self._bad_post("Upload the photo again.")
            if dish_ref is not None and conn.execute(
                    "SELECT 1 FROM posts WHERE author_id=? AND dish_ref=? AND status IN "
                    "('in_review','published','live_friends')", (author["id"], dish_ref)).fetchone():
                raise self.APIError(409, "This dish is already posted.", "platepal_post_exists")
            self._check_post_limits(conn, author["id"])
            post_id = secrets.token_urlsafe(9)  # 12 URL-safe characters
            digest = content_hash(payload, media["sha256"])
            try:
                conn.execute(
                    "INSERT INTO posts(id, author_id, origin, audience, status, scan, payload, "
                    "content_hash, media_id, dish_ref, created_at, submitted_at) "
                    "VALUES (?,?,?,?,?,?,?,?,?,?,?,?)",
                    (post_id, author["id"], author["kind"], "everyone", "in_review", "queued",
                     self._seal_text(canonical_json(payload), f"post:{post_id}"), digest,
                     media_id, dish_ref, stamp, stamp))
            except sqlite3.IntegrityError:
                conn.rollback()
                raise self.APIError(409, "This dish is already posted.", "platepal_post_exists") from None
            conn.execute("UPDATE post_media SET post_id=? WHERE id=?", (post_id, media_id))
            self._event(conn, post_id, author["id"], "author", "submitted", content_hash=digest)
            conn.execute("INSERT INTO throttle_events(scope, key, ts) VALUES (?,?,?)",
                         ("post_submit", str(author["id"]), now.timestamp()))
            conn.commit()
        return {"id": post_id, "status": "in_review", "scan": "queued", "content_hash": digest}

    def _suspended(self, author: sqlite3.Row, now: datetime) -> bool:
        until = author["suspended_until"]
        return bool(until) and self._parse_iso(until) > now

    def _check_post_limits(self, conn: sqlite3.Connection, author_id: int) -> None:
        stored, in_review = conn.execute(
            "SELECT COUNT(*), COALESCE(SUM(status='in_review'), 0) FROM posts WHERE author_id=?",
            (author_id,)).fetchone()
        if stored >= POSTS_STORED_MAX:
            raise self.APIError(429, "You have reached the limit of stored posts. Delete some first.",
                                "platepal_post_limit")
        if in_review >= IN_REVIEW_MAX:
            raise self.APIError(429, "You have 5 posts waiting for review. Wait for a decision.",
                                "platepal_review_queue_full")
        self._throttle_check("post_submit", str(author_id), POSTS_PER_DAY, 86400, "platepal_post_limit",
                             "You can share 3 posts a day. Try again tomorrow.")

    # -- own posts -------------------------------------------------------------
    def _own_post(self, conn: sqlite3.Connection, author_id: int, post_id: str) -> sqlite3.Row:
        row = conn.execute("SELECT * FROM posts WHERE id=? AND author_id=?", (post_id, author_id)).fetchone()
        if row is None:
            raise self.APIError(404, "Post not found.", "platepal_post_not_found")
        return row

    def _statement(self, conn: sqlite3.Connection, post_id: str) -> dict | None:
        """The latest statement of reasons; none once the post is public again."""
        row = conn.execute(
            "SELECT s.* FROM statements s JOIN posts p ON p.id = s.post_id "
            "WHERE s.post_id=? AND p.status IN ('rejected','removed') ORDER BY s.id DESC LIMIT 1",
            (post_id,)).fetchone()
        if row is None:
            return None
        statement = {key: row[key] for key in ("restriction", "ground", "clause", "facts", "redress_until",
                                               "sent_at", "seen_at")}
        statement["automated_detection"] = bool(row["automated_detection"])
        statement["automated_decision"] = bool(row["automated_decision"])
        return statement

    def posts_mine(self, token: str | None) -> dict:
        _user, author = self._require_author(token)
        with self.db_lock, self._connect() as conn:
            rows = conn.execute("SELECT * FROM posts WHERE author_id=? ORDER BY created_at DESC, rowid DESC",
                                (author["id"],)).fetchall()
            return {"posts": [{
                "id": row["id"], "status": row["status"], "scan": row["scan"],
                "title": self._post_payload(row).get("title"), "created_at": row["created_at"],
                "published_at": row["published_at"], "statement": self._statement(conn, row["id"]),
            } for row in rows]}

    def post_get(self, token: str | None, post_id: str) -> dict:
        user = self._account_for_token(token, touch=True)
        with self.db_lock, self._connect() as conn:
            author = self._author_for_user(conn, user["id"])
            row = None if author is None else self._own_post(conn, author["id"], post_id)
            if row is None:
                raise self.APIError(404, "Post not found.", "platepal_post_not_found")
            return {
                "id": row["id"], "status": row["status"], "scan": row["scan"],
                "audience": row["audience"], "origin": row["origin"], "media_id": row["media_id"],
                "content_hash": row["content_hash"], "created_at": row["created_at"],
                "published_at": row["published_at"], "payload": self._post_payload(row),
                "statement": self._statement(conn, row["id"]),
            }

    def post_delete(self, token: str | None, post_id: str) -> dict:
        _user, author = self._require_author(token)
        with self.db_lock, self._connect() as conn:
            row = self._own_post(conn, author["id"], post_id)
            media_ids = self._delete_post_content(conn, post_id)
            self._event(conn, post_id, author["id"], "author", "withdrawn",
                        content_hash=row["content_hash"])
            conn.commit()
        self._media_delete_all(media_ids)
        return {"id": post_id, "status": "withdrawn"}

    # -- preview mode ------------------------------------------------------------
    def _preview_viewer(self, token: str | None) -> bool:
        """Whether this bearer may see the showcase while the preview is on (never raises).

        Either a valid admin web session, or an app account session whose account is enrolled
        as an admin (``admin_accounts.user_id`` is the link to the account).
        """
        if not token:
            return False
        try:
            if token.startswith("ppad_"):
                self._admin_for_token(token, touch=False)
                return True
            user = self._account_for_token(token)
            with self.db_lock, self._connect() as conn:
                return self._is_admin_user(conn, user["id"])
        except self.APIError:
            return False

    def _require_showcase_read(self, token: str | None) -> None:
        """Gate a public showcase read: without a preview viewer it answers as the switched-off showcase."""
        self._require_social("showcase")
        if self.showcase_preview and not self._preview_viewer(token):
            raise self.APIError(503, "The showcase is switched off.", "platepal_showcase_off",
                                "server_error")

    # -- public API --------------------------------------------------------------
    def _read_gate(self, ip: str) -> None:
        """Throttle one public read (120 per 10 minutes per address); the key is a keyed hash."""
        key = hmac.new(self._derive_key("showcase:read"), ip.encode("utf-8"), hashlib.sha256).hexdigest()[:32]
        self._throttle_check("showcase:read", key, READS_PER_WINDOW, READ_WINDOW_SECONDS,
                             "platepal_showcase_rate_limit", "Too many requests. Try again later.")
        self._throttle_hit("showcase:read", key)

    def _count_visit(self, ip: str) -> None:
        """Count a monthly active recipient: a hash of the bucketed address under a monthly key."""
        if not ip:
            return
        month = self.clock().strftime("%Y-%m")
        visitor = hmac.new(self._derive_key("visits:" + month), ip.encode("utf-8"),
                           hashlib.sha256).hexdigest()
        with self.db_lock, self._connect() as conn:
            conn.execute("INSERT OR IGNORE INTO showcase_visits(month, visitor_key) VALUES (?,?)",
                         (month, visitor))
            conn.commit()

    def _bad_request(self, message: str) -> Any:
        return self.APIError(400, message, "platepal_bad_request")

    def _parse_cursor(self, cursor: str | None) -> tuple[str, str] | None:
        if not cursor:
            return None
        try:
            raw = base64.urlsafe_b64decode(cursor.encode("ascii") + b"=" * (-len(cursor) % 4))
            stamp, post_id = raw.decode("utf-8").split("|", 1)
        except (ValueError, UnicodeError, binascii.Error):
            raise self._bad_request("The cursor is invalid.") from None
        if self._parse_iso(stamp) is None or not _ID_RE.fullmatch(post_id):
            raise self._bad_request("The cursor is invalid.")
        return stamp, post_id

    @staticmethod
    def _make_cursor(row: sqlite3.Row) -> str:
        raw = f"{row['published_at']}|{row['id']}".encode("utf-8")
        return base64.urlsafe_b64encode(raw).decode("ascii").rstrip("=")

    def _public_post(self, row: sqlite3.Row) -> dict:
        """The public post object from a ``PUBLIC_SELECT`` row: no decryption, no private fields."""
        payload = json.loads(row["payload"])
        base = f"{self.public_base_url}/v1/media/{row['m_id']}/"
        post = {
            "id": row["id"], "origin": row["origin"], "lang": row["lang"], "title": row["title"],
            "caption": payload.get("caption"), "servings": payload["servings"],
            "category": payload.get("category"), "ingredients": payload["ingredients"],
        }
        if payload.get("nutrition") is not None:
            post["nutrition"] = payload["nutrition"]
        post.update({
            "author": {"public_id": row["a_public_id"], "name": row["a_name"], "avatar": row["a_avatar"],
                       "kind": row["a_kind"]},
            "image": {"card": base + "card", "full": base + "full", "og": base + "og",
                      "width": row["m_width"], "height": row["m_height"], "colour": row["m_colour"]},
            "published_at": row["published_at"], "stats": {"imports": row["imports"]}, "can": [],
        })
        return post

    def _page(self, conn: sqlite3.Connection, where: str, args: list, cursor: str | None) -> dict:
        parsed = self._parse_cursor(cursor)
        if parsed:
            where += " AND (p.published_at < ? OR (p.published_at = ? AND p.id < ?))"
            args = [*args, parsed[0], parsed[0], parsed[1]]
        rows = conn.execute(f"{PUBLIC_SELECT}WHERE p.status='published' AND {where} "
                            "ORDER BY p.published_at DESC, p.id DESC LIMIT ?",
                            [*args, FEED_PAGE + 1]).fetchall()
        more = len(rows) > FEED_PAGE
        rows = rows[:FEED_PAGE]
        return {"posts": [self._public_post(row) for row in rows],
                "next_cursor": self._make_cursor(rows[-1]) if more else None}

    def showcase_feed(self, cursor: str | None, lang: str | None, origin: str | None, ip: str) -> dict:
        if origin and origin not in ORIGINS:
            raise self._bad_request("Unknown origin.")
        if lang and lang not in LANGS:
            raise self._bad_request("Unknown language.")
        self._read_gate(ip)
        self._count_visit(ip)
        where, args = "1=1", []
        for column, value in (("origin", origin), ("lang", lang)):
            if value:
                where += f" AND p.{column}=?"
                args.append(value)
        with self.db_lock, self._connect() as conn:
            return self._page(conn, where, args, cursor)

    def _public_row(self, conn: sqlite3.Connection, post_id: str) -> sqlite3.Row:
        """The published post, 410 when it was public and is not now, 404 when it never was."""
        row = conn.execute(f"{PUBLIC_SELECT}WHERE p.id=? AND p.status='published'", (post_id,)).fetchone()
        if row is not None:
            return row
        seen = {r[0] for r in conn.execute(
            "SELECT DISTINCT action FROM moderation_events WHERE post_id=?", (post_id,))}
        if seen & {"approved", "restored"} and seen & {"removed", "withdrawn"}:
            raise self.APIError(410, "This post is no longer available.", "platepal_post_gone")
        raise self.APIError(404, "Post not found.", "platepal_post_not_found")

    def showcase_post(self, post_id: str, ip: str) -> dict:
        self._read_gate(ip)
        self._count_visit(ip)
        with self.db_lock, self._connect() as conn:
            return self._public_post(self._public_row(conn, post_id))

    def _site_shell(self) -> str | None:
        """The site's index.html, re-read when its modification time or size changes; None if unreadable."""
        path = self.site_index
        if not path:
            return None
        try:
            stat = os.stat(path)
            stamp = (path, stat.st_mtime_ns, stat.st_size)
            cached = getattr(self, "_site_shell_cache", None)
            if cached is None or cached[0] != stamp:
                with open(path, encoding="utf-8") as handle:
                    cached = (stamp, handle.read())
                self._site_shell_cache = cached
            return cached[1]
        except (OSError, UnicodeError):
            return None

    def showcase_page(self, post_id: str, ip: str, token: str | None = None) -> tuple[int, dict[str, str], bytes]:
        """The site shell for ``/recipes/p/<id>``: 200 with the post's head, 410 gone, 404 plain, 503 no shell."""
        shell = self._site_shell()
        if shell is None:
            return 503, {"Content-Type": "text/plain; charset=utf-8"}, b"The site shell is not available."
        html_type = "text/html; charset=utf-8"
        cache = "private, no-store" if self.showcase_preview else "public, max-age=60"

        def plain(status: int, extra: dict | None = None) -> tuple[int, dict[str, str], bytes]:
            return (status, {"Content-Type": html_type, "Cache-Control": "no-store", **(extra or {})},
                    shell.encode("utf-8"))

        try:
            self._require_showcase_read(token)
            post = self.showcase_post(post_id, ip)
        except self.APIError as error:
            if error.status == 410:
                return (410, {"Content-Type": html_type, "Cache-Control": cache, "X-Robots-Tag": "noindex"},
                        showcase_page.gone_head(shell).encode("utf-8"))
            if error.status == 404 and error.code == "platepal_post_not_found":
                return 404, {"Content-Type": html_type, "Cache-Control": cache}, shell.encode("utf-8")
            if error.status == 429:
                return plain(429, {"Retry-After": str(READ_WINDOW_SECONDS)})
            if self.showcase_preview and error.code == "platepal_showcase_off":
                return plain(200, {"X-Robots-Tag": "noindex"})  # no preview viewer: nothing about the post
            return plain(error.status)         # showcase off or switched off: the SPA still loads
        except Exception:
            return plain(500)
        try:
            body = showcase_page.inject_head(shell, post, self.site_url).encode("utf-8")
        except Exception:
            return plain(500)
        return 200, {"Content-Type": html_type, "Cache-Control": cache}, body

    def showcase_sitemap(self, ip: str) -> bytes:
        self._read_gate(ip)
        with self.db_lock, self._connect() as conn:
            rows = [(r["id"], r["published_at"]) for r in conn.execute(
                "SELECT id, published_at FROM posts WHERE status='published' "
                "ORDER BY published_at DESC, id DESC LIMIT 50000")]
        return showcase_page.sitemap_xml(rows, self.site_url)

    def showcase_author(self, public_id: str, cursor: str | None, ip: str = "") -> dict:
        """One answer for every handle that has nothing to show: unknown or without a published post."""
        if ip:
            self._read_gate(ip)
            self._count_visit(ip)
        with self.db_lock, self._connect() as conn:
            author = conn.execute(
                "SELECT a.id, a.public_id, a.public_name, a.public_avatar, a.kind FROM authors a "
                "WHERE a.public_id=? AND a.public_name IS NOT NULL AND EXISTS "
                "(SELECT 1 FROM posts WHERE author_id=a.id AND status='published')",
                (public_id,)).fetchone()
            if author is None:
                raise self.APIError(404, "Not found.", "platepal_not_found")
            count = conn.execute("SELECT COUNT(*) FROM posts WHERE author_id=? AND status='published'",
                                 (author["id"],)).fetchone()[0]
            page = self._page(conn, "p.author_id=?", [author["id"]], cursor)
        return {"author": {"public_id": author["public_id"], "name": author["public_name"],
                           "avatar": author["public_avatar"], "kind": author["kind"]},
                "count": count, **page}

    def showcase_imported(self, post_id: str, ip: str) -> dict:
        """Count one import per post, address and day; a repeat answers with the current count."""
        self._read_gate(ip)
        key = hmac.new(self._derive_key("showcase:import"), f"{post_id}|{ip}".encode("utf-8"),
                       hashlib.sha256).hexdigest()[:32]
        now = self.clock().timestamp()
        with self.db_lock, self._connect() as conn:
            self._public_row(conn, post_id)
            seen = conn.execute("SELECT 1 FROM throttle_events WHERE scope='showcase:import' AND key=? "
                                "AND ts>?", (key, now - IMPORT_WINDOW_SECONDS)).fetchone()
            if seen is None:
                conn.execute("INSERT INTO throttle_events(scope, key, ts) VALUES ('showcase:import',?,?)",
                             (key, now))
                conn.execute("UPDATE posts SET imports = imports + 1 WHERE id=?", (post_id,))
                conn.commit()
            return {"imports": conn.execute("SELECT imports FROM posts WHERE id=?",
                                            (post_id,)).fetchone()[0]}

    def showcase_transparency(self, ip: str = "") -> dict:
        """Counts of the current month for the public transparency page; no personal data."""
        if ip:
            self._read_gate(ip)
        month = self.clock().strftime("%Y-%m")
        with self.db_lock, self._connect() as conn:
            def one(sql: str, *args: Any) -> int:
                return int(conn.execute(sql, args).fetchone()[0] or 0)

            def grouped(sql: str) -> dict:
                return {key: n for key, n in conn.execute(sql, (month,)) if key}
            in_month = "substr(created_at,1,7)=?"
            decisions = grouped("SELECT reason_code, COUNT(*) FROM moderation_events WHERE actor='admin' "
                                f"AND action IN ('rejected','removed') AND {in_month} GROUP BY reason_code")
            notices = grouped(f"SELECT category, COUNT(*) FROM notices WHERE {in_month} GROUP BY category")
            complaints = {key: one(f"SELECT COUNT(*) FROM complaints WHERE status=? AND {in_month}", key, month)
                          for key in ("open", "upheld", "reversed")}
            hours = [(self._parse_iso(done) - self._parse_iso(made)).total_seconds() / 3600
                     for made, done in conn.execute(
                         f"SELECT created_at, decided_at FROM notices WHERE decided_at IS NOT NULL AND {in_month}",
                         (month,))]
            monthly = [int(r[0]) for r in conn.execute(
                "SELECT recipients FROM showcase_stats WHERE month<>?", (month,))]
            monthly.append(one("SELECT COUNT(*) FROM showcase_visits WHERE month=?", month))
            return {
                "period": month,
                "published": one("SELECT COUNT(*) FROM moderation_events WHERE action IN "
                                 f"('approved','restored') AND {in_month}", month),
                "decisions": decisions,
                "own_initiative": one(
                    "SELECT COUNT(*) FROM moderation_events e WHERE e.actor='admin' AND e.action IN "
                    f"('rejected','removed') AND substr(e.created_at,1,7)=? AND NOT EXISTS "
                    "(SELECT 1 FROM notices n WHERE n.decision_event_id=e.id)", month),
                "notices": notices,
                "median_notice_hours": round(statistics.median(hours), 1) if hours else None,
                "complaints": complaints,
                "automated": {
                    "screened": one("SELECT COUNT(*) FROM moderation_events WHERE action='scan_result' "
                                    f"AND {in_month}", month),
                    "held_then_approved": one(
                        "SELECT COUNT(*) FROM moderation_events WHERE action='approved' "
                        f"AND automated_detection=1 AND {in_month}", month),
                    "clear_then_rejected": one(
                        "SELECT COUNT(*) FROM moderation_events WHERE action='rejected' "
                        f"AND automated_detection=0 AND {in_month}", month)},
                "recipients_monthly_avg": round(sum(monthly) / len(monthly)),
            }


def _integrity_header(handler) -> str | None:
    return handler.headers.get("X-PlatePal-Integrity")


@routes.route("POST", "/v1/social/posts")
def post_submit_route(handler) -> None:
    app = handler.app
    app._require_social("showcase")
    body = handler._read_json()
    app._check_play_integrity(handler._bearer(), _integrity_header(handler), handler._body_hash)
    handler._json(200, app.post_submit(handler._bearer(), body, handler._client_ip()))


@routes.route("GET", "/v1/social/posts/mine")
def posts_mine_route(handler) -> None:
    handler.app._require_social("showcase")
    handler._json(200, handler.app.posts_mine(handler._bearer()))


@routes.route("GET", "/v1/social/posts/<post_id>")
def post_get_route(handler, post_id: str) -> None:
    handler.app._require_social("showcase")
    handler._json(200, handler.app.post_get(handler._bearer(), post_id))


@routes.route("DELETE", "/v1/social/posts/<post_id>")
def post_delete_route(handler, post_id: str) -> None:
    handler.app._require_social("showcase")
    handler._json(200, handler.app.post_delete(handler._bearer(), post_id))


@routes.route("GET", "/v1/showcase/posts")
def showcase_feed_route(handler) -> None:
    handler.app._require_showcase_read(handler._bearer())
    query = handler._query()
    handler._json_public(200, handler.app.showcase_feed(
        query.get("cursor"), query.get("lang"), query.get("origin"), handler._client_ip()))


@routes.route("GET", "/v1/showcase/posts/<post_id>")
def showcase_post_route(handler, post_id: str) -> None:
    handler.app._require_showcase_read(handler._bearer())
    handler._json_public(200, handler.app.showcase_post(post_id, handler._client_ip()))


@routes.route("GET", "/v1/showcase/authors/<public_id>")
def showcase_author_route(handler, public_id: str) -> None:
    handler.app._require_showcase_read(handler._bearer())
    handler._json_public(200, handler.app.showcase_author(
        public_id, handler._query().get("cursor"), handler._client_ip()))


@routes.route("POST", "/v1/showcase/posts/<post_id>/imported")
def showcase_imported_route(handler, post_id: str) -> None:
    handler.app._require_showcase_read(handler._bearer())
    handler._json(200, handler.app.showcase_imported(post_id, handler._client_ip()))


@routes.route("GET", "/v1/showcase/transparency")
def showcase_transparency_route(handler) -> None:
    handler.app._require_showcase_read(handler._bearer())
    handler._json_public(200, handler.app.showcase_transparency(handler._client_ip()))


@routes.route("GET", "/v1/showcase/page/<post_id>")
def showcase_page_route(handler, post_id: str) -> None:
    handler._send(*handler.app.showcase_page(post_id, handler._client_ip(), handler._bearer()))


@routes.route("GET", "/v1/showcase/sitemap.xml")
def showcase_sitemap_route(handler) -> None:
    app = handler.app
    try:
        app._require_showcase_read(handler._bearer())
    except app.APIError as error:
        if error.code != "platepal_showcase_off":
            raise
        raise app.APIError(404, "Not found.", "platepal_not_found") from None  # nothing to find without a viewer
    cache = "private, no-store" if app.showcase_preview else "public, max-age=60"
    handler._send(200, {"Content-Type": "application/xml; charset=utf-8", "Cache-Control": cache},
                  handler.app.showcase_sitemap(handler._client_ip()))
