"""Play Integrity verification (PLATEPAL_TRACKER_PLAY_INTEGRITY=1).

The Android app asks Google Play for a *standard* integrity token bound to the
SHA-256 (lowercase hex) of the exact request body and sends it in
``X-PlatePal-Integrity``. This module decodes the token with Google's
``decodeIntegrityToken`` API (server side, authorised by a service account via the
OAuth2 JWT bearer flow) and checks:

* the request hash equals the hash of the body that was actually received,
* the package name is the PlatePal Tracker app,
* ``appRecognitionVerdict == PLAY_RECOGNIZED``,
* ``deviceRecognitionVerdict`` contains ``MEETS_DEVICE_INTEGRITY``,
* the token timestamp is fresh (and the token was not seen before).

Only the Python standard library and ``python3-cryptography`` are used. With the
flag off nothing here is imported at run time and nothing calls Google.
"""
from __future__ import annotations

import base64
import hashlib
import hmac
import json
import threading
import time
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any, Callable

try:
    from cryptography.hazmat.primitives import hashes, serialization
    from cryptography.hazmat.primitives.asymmetric import padding
except ImportError:  # pragma: no cover - the server refuses to start without it
    hashes = serialization = padding = None  # type: ignore[assignment]

SCOPE = "https://www.googleapis.com/auth/playintegrity"
DEFAULT_TOKEN_URI = "https://oauth2.googleapis.com/token"
DECODE_URL = "https://playintegrity.googleapis.com/v1/{package}:decodeIntegrityToken"
DEFAULT_PACKAGE = "com.platepal.platepaltracker"
FAILED = "platepal_integrity_failed"
UNAVAILABLE = "platepal_integrity_unavailable"

# (url, headers, body) -> (status, response body)
HttpPost = Callable[[str, dict[str, str], bytes], "tuple[int, bytes]"]


class IntegrityError(Exception):
    """Raised by verifiers; the server turns it into an APIError."""

    def __init__(self, status: int, message: str, code: str = FAILED):
        super().__init__(message)
        self.status = status
        self.message = message
        self.code = code


class IntegrityVerifier:
    def verify(self, token: str | None, user_id: int | None = None,
               request_hash: str | None = None) -> None:  # pragma: no cover - interface
        raise NotImplementedError


class DisabledIntegrityVerifier(IntegrityVerifier):
    def verify(self, token: str | None, user_id: int | None = None,
               request_hash: str | None = None) -> None:
        return None


def request_hash_for(body: bytes) -> str:
    """The value the app binds into the token (SHA-256 hex of the request body)."""
    return hashlib.sha256(body).hexdigest()


def _b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def urllib_post(url: str, headers: dict[str, str], body: bytes) -> tuple[int, bytes]:
    request = urllib.request.Request(url, data=body, headers=headers, method="POST")
    try:
        with urllib.request.urlopen(request, timeout=10) as response:
            return response.status, response.read()
    except urllib.error.HTTPError as error:
        return error.code, error.read()


class ServiceAccountTokenSource:
    """OAuth2 JWT bearer flow (RFC 7523) with a cached access token."""

    def __init__(self, info: dict[str, Any], http_post: HttpPost = urllib_post,
                 clock: Callable[[], float] = time.time, scope: str = SCOPE):
        if serialization is None:
            raise IntegrityError(503, "python3-cryptography is required.", UNAVAILABLE)
        try:
            self._email = str(info["client_email"])
            self._key = serialization.load_pem_private_key(
                str(info["private_key"]).encode("utf-8"), password=None)
        except (KeyError, ValueError, TypeError) as exc:
            raise ValueError("invalid service account JSON") from exc
        self._token_uri = str(info.get("token_uri") or DEFAULT_TOKEN_URI)
        self._key_id = str(info.get("private_key_id") or "")
        self._http_post = http_post
        self._clock = clock
        self._scope = scope
        self._lock = threading.Lock()
        self._token = ""
        self._expires_at = 0.0

    def _assertion(self, now: float) -> str:
        header: dict[str, str] = {"alg": "RS256", "typ": "JWT"}
        if self._key_id:
            header["kid"] = self._key_id
        claims = {"iss": self._email, "scope": self._scope, "aud": self._token_uri,
                  "iat": int(now), "exp": int(now) + 3600}
        signing_input = (_b64url(json.dumps(header, separators=(",", ":")).encode()) + "." +
                         _b64url(json.dumps(claims, separators=(",", ":")).encode()))
        signature = self._key.sign(signing_input.encode("ascii"), padding.PKCS1v15(), hashes.SHA256())
        return signing_input + "." + _b64url(signature)

    def access_token(self) -> str:
        with self._lock:
            now = self._clock()
            if self._token and now < self._expires_at - 60:
                return self._token
            form = ("grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=" +
                    self._assertion(now)).encode("ascii")
            try:
                status, raw = self._http_post(
                    self._token_uri, {"Content-Type": "application/x-www-form-urlencoded"}, form)
                data = json.loads(raw.decode("utf-8"))
            except (OSError, ValueError) as exc:
                raise IntegrityError(503, "Play Integrity is temporarily unavailable.", UNAVAILABLE) from exc
            token = data.get("access_token") if isinstance(data, dict) else None
            if status != 200 or not isinstance(token, str) or not token:
                raise IntegrityError(503, "Play Integrity is temporarily unavailable.", UNAVAILABLE)
            try:
                lifetime = float(data.get("expires_in", 3600))
            except (TypeError, ValueError):
                lifetime = 3600.0
            self._token = token
            self._expires_at = now + lifetime
            return token


class PlayIntegrityVerifier(IntegrityVerifier):
    def __init__(self, token_source: ServiceAccountTokenSource, package_name: str = DEFAULT_PACKAGE,
                 http_post: HttpPost = urllib_post, clock: Callable[[], float] = time.time,
                 max_age_seconds: int = 600):
        self._tokens = token_source
        self._package = package_name
        self._http_post = http_post
        self._clock = clock
        self._max_age = max_age_seconds
        self._seen: dict[str, float] = {}
        self._seen_lock = threading.Lock()

    @classmethod
    def from_env(cls, env: Any, http_post: HttpPost = urllib_post) -> "PlayIntegrityVerifier":
        path = (env.get("PLATEPAL_TRACKER_PLAY_INTEGRITY_CREDENTIALS") or "").strip()
        if not path:
            directory = (env.get("CREDENTIALS_DIRECTORY") or "").strip()
            if directory:
                path = str(Path(directory) / "play_integrity_sa.json")
        if not path:
            raise ValueError("PLATEPAL_TRACKER_PLAY_INTEGRITY=1 needs "
                             "PLATEPAL_TRACKER_PLAY_INTEGRITY_CREDENTIALS (service account JSON) "
                             "or a systemd credential play_integrity_sa.json")
        try:
            info = json.loads(Path(path).read_text(encoding="utf-8"))
        except (OSError, ValueError) as exc:
            raise ValueError(f"cannot read the Play Integrity service account file: {path}") from exc
        package = (env.get("PLATEPAL_TRACKER_PLAY_INTEGRITY_PACKAGE") or DEFAULT_PACKAGE).strip()
        max_age = int(env.get("PLATEPAL_TRACKER_PLAY_INTEGRITY_MAX_AGE_SECONDS", "600"))
        return cls(ServiceAccountTokenSource(info, http_post), package, http_post, max_age_seconds=max_age)

    def _decode(self, token: str) -> dict[str, Any]:
        url = DECODE_URL.format(package=self._package)
        body = json.dumps({"integrity_token": token}).encode("utf-8")
        headers = {"Content-Type": "application/json",
                   "Authorization": "Bearer " + self._tokens.access_token()}
        try:
            status, raw = self._http_post(url, headers, body)
        except OSError as exc:
            raise IntegrityError(503, "Play Integrity is temporarily unavailable.", UNAVAILABLE) from exc
        if status in (400, 403) or 400 <= status < 500 and status not in (401, 429):
            raise IntegrityError(403, "The app could not be verified.")
        if status != 200:
            raise IntegrityError(503, "Play Integrity is temporarily unavailable.", UNAVAILABLE)
        try:
            payload = json.loads(raw.decode("utf-8"))["tokenPayloadExternal"]
        except (ValueError, KeyError, TypeError) as exc:
            raise IntegrityError(403, "The app could not be verified.") from exc
        if not isinstance(payload, dict):
            raise IntegrityError(403, "The app could not be verified.")
        return payload

    def verify(self, token: str | None, user_id: int | None = None,
               request_hash: str | None = None) -> None:
        if not token or len(token) > 20000:
            raise IntegrityError(403, "The app could not be verified.")
        digest = hashlib.sha256(token.encode("utf-8")).hexdigest()
        now = self._clock()
        with self._seen_lock:
            if digest in self._seen and self._seen[digest] > now:
                raise IntegrityError(403, "The app could not be verified.")
        payload = self._decode(token)
        details = payload.get("requestDetails") or {}
        app = payload.get("appIntegrity") or {}
        device = payload.get("deviceIntegrity") or {}
        bound = str(details.get("requestHash") or "")
        if not request_hash or not hmac.compare_digest(bound.encode(), request_hash.encode()):
            raise IntegrityError(403, "The app could not be verified.")
        if details.get("requestPackageName") != self._package:
            raise IntegrityError(403, "The app could not be verified.")
        if app.get("appRecognitionVerdict") != "PLAY_RECOGNIZED" or app.get("packageName") != self._package:
            raise IntegrityError(403, "The app could not be verified.")
        verdicts = device.get("deviceRecognitionVerdict") or []
        if not isinstance(verdicts, list) or "MEETS_DEVICE_INTEGRITY" not in verdicts:
            raise IntegrityError(403, "The app could not be verified.")
        try:
            issued = int(details.get("timestampMillis")) / 1000.0
        except (TypeError, ValueError):
            raise IntegrityError(403, "The app could not be verified.")
        if now - issued > self._max_age or issued - now > 60:
            raise IntegrityError(403, "The app could not be verified.")
        with self._seen_lock:
            self._seen = {k: v for k, v in self._seen.items() if v > now}
            self._seen[digest] = now + self._max_age + 60
