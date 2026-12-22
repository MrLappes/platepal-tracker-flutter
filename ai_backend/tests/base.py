import atexit
import base64
import json
import re
import shutil
import sqlite3
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

import logging

from server import PriceBook, TrackerAIApp, UpstreamResult, create_server

logging.getLogger("platepal-tracker-ai").addHandler(logging.NullHandler())

import server as _server

# production uses n=2**15; tests use a cheap cost factor unless they test the default
PRODUCTION_SCRYPT_N = _server.SCRYPT_N
_server.SCRYPT_N = 2 ** 10


class FakeClient:
    def __init__(self, response=None, stream_chunks=None, fail=False):
        self.response = response or {
            "id": "gen-1",
            "object": "chat.completion",
            "created": 0,
            "model": "google/gemini-3.5-flash-lite",
            "choices": [{"index": 0, "message": {"role": "assistant", "content": "hi"}, "finish_reason": "stop"}],
            "usage": {"prompt_tokens": 1000, "completion_tokens": 1000, "total_tokens": 2000},
        }
        self.stream_chunks = stream_chunks or []
        self.fail = fail
        self.calls = []

    def fetch_models(self):
        return []

    def chat_completion(self, payload, stream=False):
        self.calls.append((payload, stream))
        if self.fail:
            raise RuntimeError("offline")
        if stream:
            def chunks():
                for chunk in self.stream_chunks:
                    yield chunk
            return UpstreamResult(200, {"Content-Type": "text/event-stream"}, stream=chunks())
        return UpstreamResult(200, {"Content-Type": "application/json"},
                              body=json.dumps(self.response).encode())


class FakeModerationClient:
    """Stands in for the pre-screen model: ``answers`` are returned (str) or raised (exception)."""

    def __init__(self, answers):
        self.answers = answers
        self.calls = []

    def complete(self, messages):
        self.calls.append(tuple(messages))
        if not self.answers:
            raise RuntimeError("no answer queued")
        answer = self.answers.pop(0)
        if isinstance(answer, BaseException):
            raise answer
        return answer


class FakeMailer:
    def __init__(self):
        self.configured = True
        self.sent = []
        self.mails = []

    def send_password_reset(self, to_email, code, expires_minutes):
        self.sent.append((to_email, code, expires_minutes))

    def send_mail(self, to_email, subject, body):
        self.mails.append((to_email, subject, body))


BASE_ENV = {"OPENROUTER_API_KEY": "sk-test",
            "PLATEPAL_TRACKER_REGISTRATION_DAILY_LIMIT": "10", "PLATEPAL_TRACKER_FREE_USD": "2.00",
            "PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION": "0"}


def make_app(extra_env=None):
    """Build a TrackerAIApp on a temporary directory removed at exit."""
    data_dir = tempfile.mkdtemp()
    atexit.register(shutil.rmtree, data_dir, True)
    return TrackerAIApp(
        Path(__file__).resolve().parent.parent,
        env={**BASE_ENV, "PLATEPAL_TRACKER_DATA_DIR": data_dir, **(extra_env or {})},
        client=FakeClient(), price_book=PriceBook({}))


class ServerTestCase(unittest.TestCase):
    ENV_EXTRA: dict = {}
    MAILER = None
    FAKE_CLOCK = False
    MODERATION_ANSWERS = None  # a list installs a FakeModerationClient as ``self.moderation``

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(__file__).resolve().parent.parent
        self.fake = FakeClient()
        self.now = datetime(2026, 12, 22, 12, 0, tzinfo=timezone.utc)
        self.mailer = self.MAILER() if self.MAILER else None
        self.moderation = (FakeModerationClient(list(self.MODERATION_ANSWERS))
                           if self.MODERATION_ANSWERS is not None else None)
        self.app = TrackerAIApp(
            self.root,
            env={**BASE_ENV, "PLATEPAL_TRACKER_DATA_DIR": self.tmp.name, **self.ENV_EXTRA},
            client=self.fake,
            price_book=PriceBook({}),
            clock=(lambda: self.now) if self.FAKE_CLOCK else None,
            mailer=self.mailer,
            moderation_client=self.moderation,
        )
        self.app._background = lambda fn: fn()  # deliver mail synchronously in tests
        # copy model info from app so the price book knows the configured model
        self.app.prices.models = self.app.models
        self.server = create_server("127.0.0.1", 0, self.app)
        self.server_port = self.server.server_address[1]
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()
        self.tmp.cleanup()

    def req(self, method, path, body=None, token=None, headers=None):
        url = f"http://127.0.0.1:{self.server_port}{path}"
        data = None if body is None else json.dumps(body).encode()
        request = urllib.request.Request(url, data=data, method=method)
        if body is not None:
            request.add_header("Content-Type", "application/json")
        if token:
            request.add_header("Authorization", "Bearer " + token)
        for key, value in (headers or {}).items():
            request.add_header(key, value)
        try:
            with urllib.request.urlopen(request, timeout=5) as response:
                return response.status, json.loads(response.read().decode() or "{}")
        except urllib.error.HTTPError as error:
            return error.code, json.loads(error.read().decode() or "{}")

    def register_account(self, email="user@example.com", password="password123", ip=None):
        headers = {"X-Forwarded-For": ip} if ip else None
        status, body = self.req("POST", "/v1/auth/register",
                               {"email": email, "password": password}, headers=headers)
        self.assertEqual(status, 200, body)
        return body["token"]



def jpeg(width=800, height=600, exif=False, orientation=None) -> bytes:
    """A JPEG built with Pillow (imported lazily: only media tests need it).

    ``exif=True`` adds GPS, a camera make, a comment, an XMP packet and an ICC profile;
    ``orientation`` sets the EXIF orientation tag.
    """
    import io
    from PIL import Image, ImageCms
    image = Image.new("RGB", (width, height))
    pixels = image.load()
    for x in range(0, width, 7):  # a gradient, so the average colour is not a corner case
        for y in range(0, height, 7):
            pixels[x, y] = (x * 255 // max(1, width - 1), y * 255 // max(1, height - 1), 90)
    save: dict = {"format": "JPEG", "quality": 90}
    tags = Image.Exif()
    if orientation is not None:
        tags[0x0112] = orientation
    if exif:
        tags[0x010F] = "SecretCam"
        gps = tags.get_ifd(0x8825)
        gps[1], gps[2], gps[3], gps[4] = "N", (52.0, 31.0, 12.0), "E", (13.0, 24.0, 18.0)
        save["comment"] = b"secret-comment"
        save["xmp"] = b"<x:xmpmeta>secret-xmp</x:xmpmeta>"
        save["icc_profile"] = ImageCms.ImageCmsProfile(ImageCms.createProfile("sRGB")).tobytes()
    if orientation is not None or exif:
        save["exif"] = tags
    out = io.BytesIO()
    image.save(out, **save)
    return out.getvalue()


class ShowcaseTestCase(ServerTestCase):
    FAKE_CLOCK = True
    MAILER = FakeMailer
    ENV_EXTRA = {"PLATEPAL_TRACKER_SOCIAL": "showcase",
                 "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS": "admin"}

    def raw(self, method, path, data=None, headers=None, token=None):
        """Bytes in, bytes out: (status, response headers, body)."""
        request = urllib.request.Request(f"http://127.0.0.1:{self.server_port}{path}",
                                         data=data, method=method)
        if token:
            request.add_header("Authorization", "Bearer " + token)
        for key, value in (headers or {}).items():
            request.add_header(key, value)
        try:
            with urllib.request.urlopen(request, timeout=5) as response:
                return response.status, dict(response.headers), response.read()
        except urllib.error.HTTPError as error:
            return error.code, dict(error.headers), error.read()

    def verify(self, email):
        with self.app._connect() as conn:
            conn.execute("UPDATE users SET email_verified_at=? WHERE email=?",
                         (self.now.strftime("%Y-%m-%dT%H:%M:%SZ"), email))
            conn.commit()

    def count(self, table, where="1"):
        with self.app._connect() as conn:
            return conn.execute(f"SELECT COUNT(*) FROM {table} WHERE {where}").fetchone()[0]

    def join(self, token, handle="mike", name="Mike"):
        """Create the community profile of an account that may join; returns the /me payload."""
        import social
        status, body = self.req("PUT", "/v1/social/profile", {
            "handle": handle, "display_name": name, "avatar": "tilli-1", "locale": "en",
            "rules_version": social.RULES_VERSION, "age_16": True}, token=token)
        self.assertEqual(status, 200, body)
        return body

    def make_admin(self, email="admin@example.com"):
        """Register, verify, enrol and log in an admin: returns (bearer, ppad_ token).

        Keeps ``admin_secret`` (bytes), ``admin_recovery`` (codes), ``admin_email`` and
        ``admin_password`` on the test case for tests that log in again.
        """
        from urllib.parse import parse_qs, urlsplit
        import admin
        bearer = self.register_account(email)
        self.verify(email)
        enrolled = self.app.admin_enroll(email)
        secret_b32 = parse_qs(urlsplit(enrolled["otpauth_uri"]).query)["secret"][0]
        self.admin_secret = base64.b32decode(secret_b32 + "=" * (-len(secret_b32) % 8))
        self.admin_recovery = enrolled["recovery_codes"]
        self.admin_email, self.admin_password = email, "password123"
        status, body = self.req("POST", "/v1/admin/login", {
            "email": email, "password": self.admin_password,
            "code": admin.totp_code(self.admin_secret, int(self.now.timestamp() // 30))})
        self.assertEqual(status, 200, body)
        return bearer, body["token"]

    def submit(self, token, expect=200, **over) -> dict:
        """POST a valid post (a fresh upload as photo unless ``media_id`` is given).

        ``payload`` may be a dict of top-level overrides merged into ``sample_payload``. Returns the
        answer body; with ``expect`` the status is asserted, ``expect=None`` returns (status, body).
        """
        body = {"audience": "everyone", "include_nutrition": True, "rights_confirmed": True,
                "dish_ref": over.pop("dish_ref", None)}
        payload = over.pop("payload", None)
        body["payload"] = sample_payload(**(payload or {})) if isinstance(payload, (dict, type(None))) else payload
        body["media_id"] = over.pop("media_id") if "media_id" in over else self.upload_image(token)
        body.update(over)
        status, answer = self.req("POST", "/v1/social/posts", body, token=token)
        if expect is None:
            return status, answer
        self.assertEqual(status, expect, answer)
        return answer

    def status_of(self, post_id) -> str:
        with self.app._connect() as conn:
            return conn.execute("SELECT status FROM posts WHERE id=?", (post_id,)).fetchone()[0]

    def decide(self, admin_token, post_id, action, **over) -> tuple[int, dict]:
        """POST a decision with the post's current content hash; ``over`` replaces body keys."""
        with self.app._connect() as conn:
            digest = conn.execute("SELECT content_hash FROM posts WHERE id=?", (post_id,)).fetchone()[0]
        body = {"action": action, "content_hash": digest, **over}
        return self.req("POST", f"/v1/admin/posts/{post_id}/decision", body, token=admin_token)

    def approve(self, admin_token, post_id) -> None:
        status, body = self.decide(admin_token, post_id, "approve")
        self.assertEqual(status, 200, body)

    def published_post(self) -> tuple[str, str, str]:
        """An admin joins, posts and approves: (bearer, admin token, post id)."""
        bearer, admin_token = self.make_admin()
        self.join(bearer)
        post = self.submit(bearer)["id"]
        self.approve(admin_token, post)
        return bearer, admin_token, post

    def feed(self, query="", ip=None, expect=200) -> dict:
        """GET the public feed (``query`` without the question mark) and return the body."""
        headers = {"X-Forwarded-For": ip} if ip else None
        status, body = self.req("GET", "/v1/showcase/posts" + ("?" + query if query else ""),
                                headers=headers)
        self.assertEqual(status, expect, body)
        return body

    def upload_image(self, token, raw=None) -> str:
        """Upload ``raw`` (default: a small JPEG) as the account of ``token``; returns the media id."""
        status, _headers, body = self.raw("POST", "/v1/social/media", data=raw or jpeg(),
                                          headers={"Content-Type": "image/jpeg"}, token=token)
        self.assertEqual(status, 200, body)
        return json.loads(body)["id"]


SAMPLE_NUTRITION = {"calories": 353, "protein": 24, "carbs": 50, "fat": 2, "fiber": 11,
                    "sugar": 2, "sodium": 0.01}


def sample_payload(**over) -> dict:
    """The post payload v1 example of spec 5.2; keyword arguments replace top-level keys."""
    payload = {
        "v": 1, "title": "Linsen-Dal mit Reis", "caption": "Schnell, g\u00fcnstig, s\u00e4ttigend.",
        "lang": "de", "servings": 2, "category": "dinner",
        "ingredients": [{"name": "Rote Linsen", "amount": 160, "unit": "g",
                         "nutrition": dict(SAMPLE_NUTRITION), "barcode": None}],
        "nutrition": {"calories": 1130, "protein": 52, "carbs": 190, "fat": 14, "fiber": 26,
                      "sugar": 9, "sodium": 1.2},
    }
    payload.update(over)
    return payload


def public_post(**over) -> dict:
    """The public post object (spec 5.24) for the sample payload, id ``abcdefghijkl``."""
    payload = sample_payload()
    post = {
        "id": "abcdefghijkl", "origin": "tracker", "lang": payload["lang"], "title": payload["title"],
        "caption": payload["caption"], "servings": payload["servings"], "category": payload["category"],
        "ingredients": payload["ingredients"], "nutrition": payload["nutrition"],
        "author": {"public_id": "mike", "name": "Mike", "avatar": None, "kind": "operator"},
        "image": {"card": "https://tracker.plate-pal.de/v1/media/m1/card",
                  "full": "https://tracker.plate-pal.de/v1/media/m1/full",
                  "og": "https://tracker.plate-pal.de/v1/media/m1/og",
                  "width": 1280, "height": 960, "colour": "#aabbcc"},
        "published_at": "2026-12-22T12:00:00Z", "stats": {"imports": 0}, "can": [],
    }
    post.update(over)
    return post
