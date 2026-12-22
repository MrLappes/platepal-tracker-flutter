"""Notices (DSA Art. 16) and recorded complaints (Art. 20).

``report_create`` is public and unauthenticated on the web path: it is rate limited per
address (keyed hash only), per e-mail and per account, the reporter's text is stored but
never shown publicly and never sent to a model. The admin side of notices lives in
``admin.py``. Methods are a mixin of ``TrackerAIApp``.
"""
from __future__ import annotations

import json
import logging
import re
import sqlite3
from typing import Any

import pages
import routes
from moderation import REASON_CODES

LOG = logging.getLogger("platepal-tracker-ai")

TARGET_TYPES = ("post", "profile")
ILLEGAL_CATEGORIES = ("illegal_content", "sexual_content", "hate_or_harassment")
EXPLANATION_MAX = 2000
LEGAL_REASON_MAX = 500
NAME_MAX = 100
EMAIL_MAX = 254
COMPLAINT_KINDS = ("author", "reporter")
COMPLAINT_TEXT_MAX = 2000
ANSWER_MAX = 4000
REPORT_LIMITS = (("report:ip", 5), ("report:email", 20), ("report:account", 10))
REPORT_WINDOW = 86400
_ID_RE = re.compile(r"^[A-Za-z0-9_-]{1,64}$")
_CONTROL = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f\u2028\u2029]")
_LINE_BREAK = re.compile(r"[\r\n\u2028\u2029]")


def _email_re() -> "re.Pattern[str]":
    from server import EMAIL_RE  # server imports this module
    return EMAIL_RE


class NoticesMixin:
    def _bad_report(self, message: str) -> Any:
        return self.APIError(400, message, "platepal_bad_report")

    def _report_text(self, body: dict, key: str, limit: int, *, lines: bool, required: bool = False) -> str:
        value = body.get(key)
        if value is None or value == "":
            if required:
                raise self._bad_report(f"{key} is required.")
            return ""
        if not isinstance(value, str):
            raise self._bad_report(f"{key} must be text.")
        value = value.strip()
        if len(value) > limit:
            raise self._bad_report(f"{key}: up to {limit} characters.")
        if _CONTROL.search(value) or (not lines and _LINE_BREAK.search(value)):
            raise self._bad_report(f"{key} contains characters that are not allowed.")
        if required and not value:
            raise self._bad_report(f"{key} is required.")
        return value

    def _mail_later(self, to_email: str, subject: str, text: str) -> None:
        if not to_email or not self.mailer.configured:
            return

        def send() -> None:
            try:
                self.mailer.send_mail(to_email, subject, text)
            except Exception as error:
                LOG.warning("notice mail not sent: %s", type(error).__name__)

        self._background(send)

    def _notice_target(self, conn: sqlite3.Connection, target_type: str, target_id: str) -> dict:
        """The public thing a notice is about, as the reporter saw it; 404 for anything else."""
        missing = self.APIError(404, "Nothing to report there.", "platepal_target_not_found")
        if target_type == "post":
            row = conn.execute("SELECT * FROM posts WHERE id=? AND status='published'", (target_id,)).fetchone()
            if row is None:
                raise missing
            author = conn.execute("SELECT public_id, public_name FROM authors WHERE id=?",
                                  (row["author_id"],)).fetchone()
            payload = self._post_payload(row)
            return {"type": "post", "id": row["id"], "content_hash": row["content_hash"],
                    "published_at": row["published_at"], "title": payload.get("title"),
                    "caption": payload.get("caption"), "ingredients": payload.get("ingredients"),
                    "author": None if author is None else {"public_id": author["public_id"],
                                                           "name": author["public_name"]}}
        author = conn.execute(
            "SELECT id, public_id, public_name, public_avatar FROM authors WHERE public_id=? "
            "AND public_name IS NOT NULL AND EXISTS "
            "(SELECT 1 FROM posts WHERE author_id=authors.id AND status='published')",
            (target_id,)).fetchone()
        if author is None:
            raise missing
        return {"type": "profile", "id": author["public_id"], "name": author["public_name"],
                "avatar": author["public_avatar"]}

    def report_create(self, token: str | None, body: Any, ip: str) -> dict:
        if not isinstance(body, dict):
            raise self._bad_report("Request body must be a JSON object.")
        target_type, target_id = body.get("target_type"), body.get("target_id")
        if target_type not in TARGET_TYPES:
            raise self._bad_report("target_type must be post or profile.")
        if not isinstance(target_id, str) or not _ID_RE.match(target_id):
            raise self._bad_report("target_id is not valid.")
        csam = body.get("csam", False)
        if not isinstance(csam, bool):
            raise self._bad_report("csam must be true or false.")
        category = body.get("category")
        if category is None and csam:
            category = "illegal_content"
        if category not in REASON_CODES:
            raise self._bad_report("Unknown category.")
        if body.get("good_faith") is not True:
            raise self._bad_report("You must confirm that the report is made in good faith.")
        explanation = self._report_text(body, "explanation", EXPLANATION_MAX, lines=True)
        legal_reason = self._report_text(body, "legal_reason", LEGAL_REASON_MAX, lines=False)
        lang = body.get("lang") if isinstance(body.get("lang"), str) else "en"
        lang = lang if lang in ("de", "en", "es") else "en"

        author_id = None
        name = email = ""
        if token:
            user = self._account_for_token(token, touch=True)
            email = user["email"]
            account_key = f"u{user['id']}"
            with self.db_lock, self._connect() as conn:
                found = conn.execute("SELECT id FROM authors WHERE user_id=?", (user["id"],)).fetchone()
            author_id = found["id"] if found else None
        else:
            account_key = ""
            name = self._report_text(body, "name", NAME_MAX, lines=False, required=not csam)
            email = self._report_text(body, "email", EMAIL_MAX, lines=False, required=not csam).lower()
            if email and not _email_re().match(email):
                raise self._bad_report("Enter a valid email address.")

        keys = {"report:ip": self._ip_hash(ip or "-"),
                "report:email": self._email_key(email) if email and not token else "",
                "report:account": account_key}
        for scope, limit in REPORT_LIMITS:
            self._throttle_check(scope, keys[scope], limit, REPORT_WINDOW, "platepal_report_rate_limit",
                                 "Too many reports today. Try again tomorrow.")
        for scope, _limit in REPORT_LIMITS:
            self._throttle_hit(scope, keys[scope])

        now = self._iso(self.clock())
        with self.db_lock, self._connect() as conn:
            conn.execute("BEGIN IMMEDIATE")
            try:
                target = self._notice_target(conn, target_type, target_id)
            except self.APIError:
                if not self.showcase_preview or self._preview_viewer(token):
                    raise
                # preview: a stranger learns nothing about what exists, so the miss looks like a success
                LOG.info("report on a missing target dropped during the preview")
                nxt = conn.execute("SELECT COALESCE(MAX(id), 0) + 1 FROM notices").fetchone()[0]
                conn.rollback()
                return {"id": int(nxt), "received_at": now}
            notice_id = conn.execute(
                "INSERT INTO notices(target_type, target_id, reporter_author_id, category, explanation, "
                "good_faith, status, created_at) VALUES (?,?,?,?,?,1,'open',?)",
                (target_type, target_id, author_id, category,
                 explanation, now)).lastrowid
            snapshot = {"lang": lang, "legal_reason": legal_reason, "csam": csam, "target": target}
            conn.execute(
                "UPDATE notices SET snapshot=?, reporter_email=?, reporter_name=? WHERE id=?",
                (self._seal_text(json.dumps(snapshot, ensure_ascii=False), f"notice:{notice_id}:snapshot"),
                 self._seal_text(email, f"notice:{notice_id}:email") if email else None,
                 self._seal_text(name, f"notice:{notice_id}:name") if name else None, notice_id))
            admins = [r["email"] for r in conn.execute(
                "SELECT u.email FROM users u JOIN admin_accounts a ON a.user_id=u.id")]
            conn.commit()
        if email:
            self._mail_later(email, *pages.notice_receipt_mail(lang, notice_id))
        urgent = csam or category in ILLEGAL_CATEGORIES
        for address in admins:
            self._mail_later(address, *pages.admin_notice_mail(category, urgent))
        return {"id": notice_id, "received_at": now}

    # -- complaints (Art. 20), recorded by the operator -------------------------
    def complaint_record(self, kind: str, event_id: int, text: str) -> int:
        """Record a complaint against the decision ``event_id``; returns its id (status open)."""
        if kind not in COMPLAINT_KINDS:
            raise self.APIError(400, "Unknown complaint kind.", "platepal_bad_request")
        text = (text or "").strip()
        if not text or len(text) > COMPLAINT_TEXT_MAX:
            raise self.APIError(400, f"The complaint text needs 1 to {COMPLAINT_TEXT_MAX} characters.",
                                "platepal_bad_request")
        with self.db_lock, self._connect() as conn:
            event = conn.execute("SELECT id, author_id, post_id FROM moderation_events WHERE id=?",
                                 (event_id,)).fetchone()
            if event is None:
                raise self.APIError(404, "No such decision.", "platepal_not_found")
            conn.execute("BEGIN IMMEDIATE")
            complaint_id = conn.execute(
                "INSERT INTO complaints(kind, event_id, author_id, text, status, created_at) "
                "VALUES (?,?,?,?, 'open', ?)",
                (kind, event["id"], event["author_id"], text, self._iso(self.clock()))).lastrowid
            self._event(conn, event["post_id"], event["author_id"], "system", "complaint_filed",
                        note=f"complaint {complaint_id} ({kind}) against event {event['id']}")
            conn.commit()
        return int(complaint_id)

    def complaint_decide(self, complaint_id: int, outcome: str, answer: str, admin_id: int) -> None:
        """Close a complaint as ``upheld`` or ``reversed``; a reversal restores the post (5.5)."""
        if outcome not in ("upheld", "reversed"):
            raise self.APIError(400, "The outcome is upheld or reversed.", "platepal_bad_request")
        answer = (answer or "").strip()
        if not answer or len(answer) > ANSWER_MAX:
            raise self.APIError(400, f"The answer needs 1 to {ANSWER_MAX} characters.", "platepal_bad_request")
        restored = None
        with self.db_lock, self._connect() as conn:
            conn.execute("BEGIN IMMEDIATE")
            # the CLI skips the second factor (shell access is full control) but not the enrolment
            admin = conn.execute("SELECT * FROM admin_accounts WHERE user_id=? "
                                 "AND totp_confirmed_at IS NOT NULL", (admin_id,)).fetchone()
            if admin is None:
                raise self.APIError(403, "Not an enrolled admin.", "platepal_admin_unauthorized",
                                    "authentication_error")
            row = conn.execute("SELECT * FROM complaints WHERE id=?", (complaint_id,)).fetchone()
            if row is None:
                raise self.APIError(404, "No such complaint.", "platepal_not_found")
            if row["status"] != "open":
                raise self.APIError(409, "This complaint has already been decided.",
                                    "platepal_already_decided")
            event = conn.execute("SELECT post_id, author_id, action FROM moderation_events WHERE id=?",
                                 (row["event_id"],)).fetchone()
            row_post = event["post_id"] if event else None
            row_author = event["author_id"] if event else row["author_id"]
            if outcome == "reversed" and row["kind"] == "author" and event is not None and event["post_id"]:
                # only the author's complaint against the post's latest rejection or removal
                # brings the post back; any other reversal is recorded and nothing more
                latest = conn.execute(
                    "SELECT MAX(id) FROM moderation_events WHERE post_id=? "
                    "AND action IN ('rejected','removed')", (event["post_id"],)).fetchone()[0]
                post = conn.execute("SELECT * FROM posts WHERE id=?", (event["post_id"],)).fetchone()
                if (post is not None and post["status"] in ("rejected", "removed")
                        and event["action"] in ("rejected", "removed") and latest == row["event_id"]):
                    restore = {"action": "restore", "scope": "showcase", "reason_code": None,
                               "facts": None, "content_hash": None}
                    self._decide_post(conn, admin, post, restore, check_hash=False)
                    restored = post["id"]
            self._event(conn, row_post, row_author, "admin", "complaint_decided", admin_id=admin_id,
                        note=f"complaint {complaint_id}: {outcome}")
            conn.execute("UPDATE complaints SET decided_at=?, admin_id=?, answer=?, "
                         "status=CASE ? WHEN 'reversed' THEN 'reversed' ELSE 'upheld' END WHERE id=?",
                         (self._iso(self.clock()), admin_id, answer, outcome, complaint_id))
            conn.commit()
        if restored:
            self._apply_media_state(restored, "published")


@routes.route("POST", "/v1/reports")
def report_route(handler) -> None:
    handler.app._require_social("showcase")
    handler._json(200, handler.app.report_create(handler._bearer(), handler._read_json(),
                                                handler._client_ip()))
