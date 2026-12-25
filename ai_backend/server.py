#!/usr/bin/env python3
"""PlatePal Tracker AI backend.

A small OpenAI-compatible proxy for the PlatePal Tracker app:

* email/password accounts (``POST /v1/auth/register``, ``/v1/auth/login``) for
  managed PlatePal AI; free monthly usage is tracked per account in SQLite
* optional cloud dishes (``GET/PUT/DELETE /v1/dishes``) and email-based sharing
  (``POST /v1/dishes/<id>/share``); nothing is stored unless the app opts in
* proxies ``POST /v1/chat/completions`` to OpenRouter with the server-side key
* exposes ``GET /v1/auth/me``, ``GET /v1/usage`` and ``GET /v1/models``
* computes spend from OpenRouter's model prices, or its reported usage cost
* never receives or stores a user's own (BYOK) API key

Requires Python 3.12 and ``python3-cryptography`` (AES-256-GCM encryption for
stored cloud dishes). The service is designed to run behind Caddy on loopback
(``127.0.0.1:8092``) as the ``lappy`` user.
"""
from __future__ import annotations

import argparse
import base64
import hashlib
import hmac
import http.client
import ipaddress
import json
import logging
import math
import os
import re
import secrets
import smtplib
import sqlite3
import ssl
import threading
import time
import traceback
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from email.message import EmailMessage
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any, Callable, Iterable
from urllib.parse import parse_qs, unquote, urlsplit

import guard
import pages
import routes
import social_schema
from integrity import (DisabledIntegrityVerifier, IntegrityError, IntegrityVerifier,
                       PlayIntegrityVerifier, request_hash_for)
from admin import AdminMixin
from media import MediaMixin
from food_photo import FoodPhotoMixin
from moderation import ModerationMixin
from notices import NoticesMixin
from platepal_link import PlatePalLinkMixin
from showcase import ShowcaseMixin
from social import SocialMixin

try:
    from cryptography.hazmat.primitives.ciphers.aead import AESGCM
except ImportError:  # pragma: no cover - depends on system package
    AESGCM = None

LOG = logging.getLogger("platepal-tracker-ai")

DEFAULT_MODELS = {
    "default_model": "google/gemini-3.5-flash-lite",
    "models": [
        {
            "id": "google/gemini-3.5-flash-lite",
            "label": "Gemini 3.5 Flash Lite",
            "tier": "cheap",
            "vision": True,
            "fallback_prompt_usd_per_m": 0.30,
            "fallback_completion_usd_per_m": 2.50,
        }
    ],
}

TOKEN_PREFIX = "pptr_"
TOKEN_RE = re.compile(r"^pptr_[A-Za-z0-9_-]{20,128}$")
EMAIL_RE = re.compile(r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$")
TERMS_VERSION_RE = re.compile(r"^[0-9A-Za-z._-]{1,32}$")
CODE_RE = re.compile(r"^[0-9]{6}$")
LINK_TOKEN_RE = re.compile(r"^[A-Za-z0-9_-]{20,128}$")
DISH_ID_RE = re.compile(r"^[A-Za-z0-9._:-]{1,128}$")
SCRYPT_N = 2 ** 15
SCRYPT_R = 8
SCRYPT_P = 1
SCRYPT_MAXMEM = 96 * 1024 * 1024
SENSITIVE_DISH_KEYS = {
    "api_key", "apikey", "openai_api_key", "openaiapikey",
    "password", "token", "authorization", "secret",
}


def normalize_email(value: Any) -> str:
    email = str(value or "").strip().lower()
    if not email or len(email) > 254 or not EMAIL_RE.match(email):
        raise APIError(400, "Enter a valid email address.", "platepal_invalid_email")
    return email


def validate_password(value: Any) -> str:
    password = str(value or "")
    if len(password) < 8 or len(password) > 200:
        raise APIError(400, "Password must be 8 to 200 characters.", "platepal_invalid_password")
    return password


_HASH_SLOTS = threading.BoundedSemaphore(4)  # scrypt needs ~32 MiB per hash
_DUMMY_HASH: list[str] = []


def hash_password(password: str) -> str:
    salt = secrets.token_bytes(16)
    with _HASH_SLOTS:
        digest = hashlib.scrypt(password.encode("utf-8"), salt=salt, n=SCRYPT_N, r=SCRYPT_R,
                                p=SCRYPT_P, maxmem=SCRYPT_MAXMEM, dklen=32)
    return f"scrypt${SCRYPT_N}${SCRYPT_R}${SCRYPT_P}${salt.hex()}${digest.hex()}"


def verify_password(password: str, stored: str | None) -> bool:
    try:
        parts = str(stored or "").split("$")
        if parts[0] == "scrypt" and len(parts) == 6:
            n, r, p = int(parts[1]), int(parts[2]), int(parts[3])
            if n > 2 ** 20 or r > 32 or p > 8:
                return False
            with _HASH_SLOTS:
                digest = hashlib.scrypt(password.encode("utf-8"), salt=bytes.fromhex(parts[4]),
                                        n=n, r=r, p=p, maxmem=SCRYPT_MAXMEM, dklen=len(parts[5]) // 2)
            return hmac.compare_digest(digest.hex(), parts[5])
        if parts[0] == "pbkdf2_sha256" and len(parts) == 4:
            digest = hashlib.pbkdf2_hmac(
                "sha256", password.encode("utf-8"), bytes.fromhex(parts[2]), int(parts[1]))
            return hmac.compare_digest(digest.hex(), parts[3])
    except (TypeError, ValueError, MemoryError):
        return False
    return False


def password_needs_rehash(stored: str | None) -> bool:
    parts = str(stored or "").split("$")
    return not (len(parts) == 6 and parts[0] == "scrypt" and
                (int(parts[1]) if parts[1].isdigit() else 0) >= SCRYPT_N)


def burn_password_check(password: str) -> None:
    """Spend the same time as a real verification (unknown email, unknown hash)."""
    if not _DUMMY_HASH:
        _DUMMY_HASH.append(hash_password("platepal-dummy-password"))
    verify_password(password, _DUMMY_HASH[0])


def _has_sensitive_key(value: Any) -> bool:
    if isinstance(value, dict):
        for key, item in value.items():
            if str(key).strip().lower() in SENSITIVE_DISH_KEYS:
                return True
            if _has_sensitive_key(item):
                return True
    elif isinstance(value, list):
        return any(_has_sensitive_key(item) for item in value)
    return False


class ConfigError(ValueError):
    pass


def load_dotenv(path: Path) -> None:
    """Load simple KEY=VALUE lines into os.environ without overriding existing env."""
    if not path.is_file():
        return
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        key = key.strip()
        value = value.strip().strip('"').strip("'")
        if key and key not in os.environ:
            os.environ[key] = value


def _json_load(path: Path, default: Any) -> Any:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return default


@dataclass
class ModelInfo:
    id: str
    label: str
    tier: str = "cheap"
    vision: bool = True
    prompt_usd_per_token: float = 0.0
    completion_usd_per_token: float = 0.0
    price_source: str = "fallback"


class PriceBook:
    """Caches per-model prices from OpenRouter's public models endpoint."""

    def __init__(self, models: dict[str, ModelInfo], fetcher: Callable[[], list[dict]] | None = None,
                 ttl_seconds: int = 3600):
        self.models = models
        self.fetcher = fetcher
        self.ttl_seconds = ttl_seconds
        self.lock = threading.Lock()
        self.fetched_at = 0.0

    def add(self, info: ModelInfo) -> None:
        self.models[info.id] = info

    def get(self, model_id: str) -> ModelInfo | None:
        return self.models.get(model_id)

    def refresh(self, force: bool = False) -> None:
        if not self.fetcher:
            return
        now = time.time()
        if not force and now - self.fetched_at < self.ttl_seconds:
            return
        with self.lock:
            if not force and time.time() - self.fetched_at < self.ttl_seconds:
                return
            try:
                rows = self.fetcher()
            except Exception as exc:  # network or bad payload: keep fallback prices
                LOG.warning("could not refresh OpenRouter prices: %s", type(exc).__name__)
                return
            for row in rows:
                model_id = str(row.get("id") or "")
                if model_id not in self.models:
                    continue
                pricing = row.get("pricing") or {}
                try:
                    prompt = float(pricing.get("prompt") or 0)
                    completion = float(pricing.get("completion") or 0)
                except (TypeError, ValueError):
                    continue
                if prompt <= 0 and completion <= 0:
                    continue
                info = self.models[model_id]
                info.prompt_usd_per_token = prompt
                info.completion_usd_per_token = completion
                info.price_source = "openrouter"
                if row.get("name") and info.label == info.id:
                    info.label = str(row["name"])
            self.fetched_at = time.time()

    def ensure(self, model_id: str) -> ModelInfo | None:
        self.refresh()
        return self.models.get(model_id)

    def cost(self, model_id: str, prompt_tokens: int, completion_tokens: int) -> float:
        info = self.models.get(model_id)
        if not info:
            raise ConfigError(f"unknown model: {model_id}")
        return max(0.0, prompt_tokens * info.prompt_usd_per_token +
                   completion_tokens * info.completion_usd_per_token)


@dataclass
class UpstreamResult:
    status: int
    headers: dict[str, str]
    body: bytes = b""
    stream: Iterable[bytes] | None = None
    close: Callable[[], None] | None = None

    def close_quietly(self) -> None:
        if self.close:
            try:
                self.close()
            except Exception:
                pass


class OpenRouterClient:
    """Minimal HTTPS client for OpenRouter chat completions and model prices."""

    def __init__(self, base_url: str, api_key: str, timeout: float = 90.0):
        parsed = urlsplit(base_url.rstrip("/"))
        if parsed.scheme != "https" or not parsed.hostname:
            raise ConfigError("OPENROUTER_BASE_URL must be an https:// URL")
        if parsed.username or parsed.password or parsed.query or parsed.fragment:
            raise ConfigError("OPENROUTER_BASE_URL must not contain credentials or a query")
        self.host = parsed.hostname
        self.port = parsed.port or 443
        self.path_prefix = parsed.path.rstrip("/")
        self.api_key = api_key
        self.timeout = timeout

    def _connect(self) -> http.client.HTTPSConnection:
        context = ssl.create_default_context()
        return http.client.HTTPSConnection(self.host, self.port, timeout=self.timeout, context=context)

    def fetch_models(self) -> list[dict]:
        conn = self._connect()
        try:
            conn.request("GET", self.path_prefix + "/models", headers={
                "Accept": "application/json",
                "HTTP-Referer": "https://plate-pal.de",
                "X-Title": "PlatePal Tracker",
            })
            response = conn.getresponse()
            body = response.read()
            if response.status != 200:
                raise RuntimeError(f"models endpoint returned {response.status}")
            data = json.loads(body.decode("utf-8"))
            rows = data.get("data")
            if not isinstance(rows, list):
                raise RuntimeError("unexpected models response")
            return rows
        finally:
            conn.close()

    def chat_completion(self, payload: dict, stream: bool = False) -> UpstreamResult:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        headers = {
            "Authorization": "Bearer " + self.api_key,
            "Content-Type": "application/json",
            "Accept": "text/event-stream" if stream else "application/json",
            "HTTP-Referer": "https://plate-pal.de",
            "X-Title": "PlatePal Tracker",
        }
        conn = self._connect()
        try:
            conn.request("POST", self.path_prefix + "/chat/completions", body=body, headers=headers)
            response = conn.getresponse()
            result_headers = {key: value for key, value in response.getheaders()
                              if key.lower() in ("content-type", "retry-after", "x-request-id")}
            if stream and response.status == 200:
                def chunks():
                    try:
                        while True:
                            chunk = response.read(8192)
                            if not chunk:
                                break
                            yield chunk
                    finally:
                        try:
                            response.close()
                        finally:
                            conn.close()
                return UpstreamResult(response.status, result_headers, stream=chunks(),
                                      close=lambda: (response.close(), conn.close()))
            data = response.read()
            response.close()
            conn.close()
            return UpstreamResult(response.status, result_headers, body=data)
        except Exception:
            try:
                conn.close()
            except Exception:
                pass
            raise


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


def iso(dt: datetime) -> str:
    return dt.astimezone(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def parse_iso(value: Any) -> datetime | None:
    try:
        parsed = datetime.fromisoformat(str(value).replace("Z", "+00:00"))
    except (TypeError, ValueError):
        return None
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)
    return parsed.astimezone(timezone.utc)


def month_key(dt: datetime | None = None) -> str:
    dt = dt or utcnow()
    return dt.astimezone(timezone.utc).strftime("%Y-%m")


def next_reset(dt: datetime | None = None) -> str:
    dt = (dt or utcnow()).astimezone(timezone.utc)
    if dt.month == 12:
        return iso(datetime(dt.year + 1, 1, 1, tzinfo=timezone.utc))
    return iso(datetime(dt.year, dt.month + 1, 1, tzinfo=timezone.utc))


class APIError(Exception):
    def __init__(self, status: int, message: str, code: str = "error", error_type: str = "invalid_request_error"):
        super().__init__(message)
        self.status = status
        self.message = message
        self.code = code
        self.error_type = error_type


class Mailer:
    """Minimal SMTP sender for password reset codes."""

    def __init__(self, host: str = "", port: int = 587, username: str = "",
                 password: str = "", sender: str = "", use_tls: bool = True,
                 use_ssl: bool = False):
        self.host = host.strip()
        self.port = port
        self.username = username.strip()
        self.password = password
        self.sender = sender.strip()
        self.use_tls = use_tls
        self.use_ssl = use_ssl

    @classmethod
    def from_env(cls, env: dict[str, str]) -> "Mailer":
        def flag(name: str, default: bool) -> bool:
            raw = str(env.get(name, "")).strip().lower()
            if not raw:
                return default
            return raw in ("1", "true", "yes", "on")

        try:
            port = int(env.get("PLATEPAL_TRACKER_SMTP_PORT", "587"))
        except ValueError:
            port = 587
        use_ssl = flag("PLATEPAL_TRACKER_SMTP_SSL", False)
        use_tls = flag("PLATEPAL_TRACKER_SMTP_STARTTLS", not use_ssl)
        return cls(
            host=str(env.get("PLATEPAL_TRACKER_SMTP_HOST", "")),
            port=port,
            username=str(env.get("PLATEPAL_TRACKER_SMTP_USER", "")),
            password=str(env.get("PLATEPAL_TRACKER_SMTP_PASSWORD", "")),
            sender=str(env.get("PLATEPAL_TRACKER_SMTP_FROM", "PlatePal Tracker <no-reply@plate-pal.de>")),
            use_tls=use_tls,
            use_ssl=use_ssl,
        )

    @property
    def configured(self) -> bool:
        return bool(self.host and self.sender)

    def send_password_reset(self, to_email: str, code: str, expires_minutes: int) -> None:
        self.send_mail(
            to_email, "PlatePal Tracker password reset",
            "Someone requested a password reset for your PlatePal Tracker account.\n\n"
            f"Reset code: {code}\n\n"
            f"The code is valid for {expires_minutes} minutes. If you did not request "
            "this, you can ignore this email.\n")

    def send_mail(self, to_email: str, subject: str, body: str) -> None:
        if not self.configured:
            raise ConfigError("SMTP is not configured")
        message = EmailMessage()
        message["Subject"] = subject
        message["From"] = self.sender
        message["To"] = to_email
        message.set_content(body)
        if self.use_ssl:
            smtp: smtplib.SMTP = smtplib.SMTP_SSL(self.host, self.port, timeout=15)
        else:
            smtp = smtplib.SMTP(self.host, self.port, timeout=15)
        try:
            if self.use_tls and not self.use_ssl:
                smtp.starttls(context=ssl.create_default_context())
            if self.username:
                smtp.login(self.username, self.password)
            smtp.send_message(message)
        finally:
            try:
                smtp.quit()
            except Exception:
                pass


class TrackerAIApp(PlatePalLinkMixin, SocialMixin, AdminMixin, MediaMixin, ShowcaseMixin, ModerationMixin,
                   FoodPhotoMixin, NoticesMixin):
    APIError = APIError
    ConfigError = ConfigError
    _iso = staticmethod(iso)
    _parse_iso = staticmethod(parse_iso)
    _verify_password = staticmethod(verify_password)
    _burn_password_check = staticmethod(burn_password_check)

    def __init__(self, root: Path, env: dict[str, str] | None = None,
                 client: Any | None = None, price_book: PriceBook | None = None,
                 clock: Callable[[], datetime] | None = None,
                 mailer: Mailer | None = None,
                 integrity_verifier: IntegrityVerifier | None = None,
                 moderation_client: Any | None = None,
                 local_storage_key: bool = True):
        self.root = Path(root)
        env = env if env is not None else os.environ
        self.clock = clock or utcnow
        config = _json_load(self.root / "models.json", DEFAULT_MODELS)
        self.default_model = (env.get("PLATEPAL_TRACKER_DEFAULT_MODEL") or
                              config.get("default_model") or DEFAULT_MODELS["default_model"]).strip()
        model_rows = config.get("models") if isinstance(config.get("models"), list) else []
        self.models: dict[str, ModelInfo] = {}
        for row in model_rows:
            try:
                model_id = str(row["id"]).strip()
            except (KeyError, TypeError):
                continue
            self.models[model_id] = ModelInfo(
                id=model_id,
                label=str(row.get("label") or model_id),
                tier=str(row.get("tier") or "cheap"),
                vision=bool(row.get("vision", True)),
                prompt_usd_per_token=float(row.get("fallback_prompt_usd_per_m") or 0) / 1_000_000,
                completion_usd_per_token=float(row.get("fallback_completion_usd_per_m") or 0) / 1_000_000,
            )
        if self.default_model not in self.models:
            self.models[self.default_model] = ModelInfo(
                id=self.default_model, label=self.default_model,
                prompt_usd_per_token=1.0 / 1_000_000, completion_usd_per_token=3.0 / 1_000_000)
        allowed_env = env.get("PLATEPAL_TRACKER_ALLOWED_MODELS", "").strip()
        if allowed_env:
            allowed = [item.strip() for item in allowed_env.split(",") if item.strip()]
            if self.default_model not in allowed:
                allowed.insert(0, self.default_model)
            for model_id in allowed:
                if model_id not in self.models:
                    self.models[model_id] = ModelInfo(
                        id=model_id, label=model_id,
                        prompt_usd_per_token=1.0 / 1_000_000,
                        completion_usd_per_token=3.0 / 1_000_000)
            self.allowed_models = allowed
        else:
            self.allowed_models = list(self.models)

        self.free_usd = float(env.get("PLATEPAL_TRACKER_FREE_USD", "2.00"))
        if not math.isfinite(self.free_usd) or self.free_usd <= 0:
            raise ConfigError("PLATEPAL_TRACKER_FREE_USD must be a positive number")
        self.session_ttl = timedelta(days=int(env.get("PLATEPAL_TRACKER_SESSION_TTL_DAYS", "90")))
        self.session_idle_ttl = timedelta(days=int(env.get("PLATEPAL_TRACKER_SESSION_IDLE_DAYS", "30")))
        self.max_sessions_per_user = max(1, int(env.get("PLATEPAL_TRACKER_MAX_SESSIONS", "10")))
        self.max_output_tokens = int(env.get("PLATEPAL_TRACKER_MAX_OUTPUT_TOKENS", "2048"))
        self.max_body_bytes = int(env.get("PLATEPAL_TRACKER_MAX_BODY_BYTES", str(8 * 1024 * 1024)))
        self.cors_origins = {item.strip().rstrip("/") for item in
                             env.get("PLATEPAL_TRACKER_CORS_ORIGINS", "").split(",") if item.strip()}
        admin = env.get("PLATEPAL_TRACKER_ADMIN_TOKEN", "").strip()
        self._admin_token = admin if len(admin) >= 24 else ""
        self.trusted_proxies = _parse_networks(
            env.get("PLATEPAL_TRACKER_TRUSTED_PROXIES", "127.0.0.1,::1"))
        self.global_daily_usd = float(env.get("PLATEPAL_TRACKER_GLOBAL_DAILY_USD", "5"))
        self.global_monthly_usd = float(env.get("PLATEPAL_TRACKER_GLOBAL_MONTHLY_USD", "60"))
        self.account_requests_per_10min = int(env.get("PLATEPAL_TRACKER_ACCOUNT_REQUESTS_PER_10MIN", "30"))
        self.ip_requests_per_10min = int(env.get("PLATEPAL_TRACKER_IP_REQUESTS_PER_10MIN", "60"))
        self.max_inflight_per_account = max(1, int(env.get("PLATEPAL_TRACKER_MAX_INFLIGHT_PER_ACCOUNT", "2")))
        self.require_email_verification = str(
            env.get("PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION", "1")).strip().lower() in (
            "1", "true", "yes", "on")
        self._buckets: dict[tuple[str, str], tuple[float, float]] = {}
        self._bucket_lock = threading.Lock()
        self._inflight: dict[int, list[float]] = {}
        self._inflight_lock = threading.Lock()
        if str(env.get("PLATEPAL_TRACKER_PLAY_INTEGRITY", "0")).strip().lower() in ("1", "true", "yes", "on"):
            if integrity_verifier is None:
                try:
                    integrity_verifier = PlayIntegrityVerifier.from_env(env)
                except ValueError as exc:
                    raise ConfigError(str(exc)) from exc
            self.integrity = integrity_verifier
        else:
            self.integrity = DisabledIntegrityVerifier()
        self.public_base_url = env.get("PLATEPAL_TRACKER_PUBLIC_BASE_URL",
                                       "https://tracker.plate-pal.de").rstrip("/")
        self.site_url = env.get("PLATEPAL_TRACKER_SITE_URL", "https://plate-pal.de").rstrip("/")
        self.site_index = env.get("PLATEPAL_TRACKER_SITE_INDEX", "").strip()
        self.email_token_ttl = timedelta(hours=24)
        self.guard_limits = guard.Limits(
            max_messages=int(env.get("PLATEPAL_TRACKER_MAX_MESSAGES", "60")),
            max_text_chars=int(env.get("PLATEPAL_TRACKER_MAX_TEXT_CHARS", "100000")),
            max_images=int(env.get("PLATEPAL_TRACKER_MAX_IMAGES", "4")),
            max_image_bytes=int(env.get("PLATEPAL_TRACKER_MAX_IMAGE_BYTES", str(4 * 1024 * 1024))))
        self.provider_data_collection = env.get(
            "PLATEPAL_TRACKER_PROVIDER_DATA_COLLECTION", "deny").strip().lower()
        if self.provider_data_collection not in ("deny", "allow"):
            raise ConfigError("PLATEPAL_TRACKER_PROVIDER_DATA_COLLECTION must be deny or allow")
        self.inactive_days = int(env.get("PLATEPAL_TRACKER_INACTIVE_DAYS", "730"))
        self.inactive_notice_days = int(env.get("PLATEPAL_TRACKER_INACTIVE_NOTICE_DAYS", "30"))
        self.max_concurrent_requests = max(1, int(env.get("PLATEPAL_TRACKER_MAX_CONCURRENT_REQUESTS", "32")))
        self.registration_daily_limit = int(env.get("PLATEPAL_TRACKER_REGISTRATION_DAILY_LIMIT", "5"))
        self.login_failure_limit = int(env.get("PLATEPAL_TRACKER_LOGIN_FAILURE_LIMIT", "10"))
        self.login_failure_window = int(env.get("PLATEPAL_TRACKER_LOGIN_FAILURE_WINDOW_SECONDS", "900"))
        self.base_url = env.get("OPENROUTER_BASE_URL", "https://openrouter.ai/api/v1").rstrip("/")
        self.api_key = env.get("OPENROUTER_API_KEY", "").strip()
        self.data_dir = Path(env.get("PLATEPAL_TRACKER_DATA_DIR") or (self.root / "data"))
        self.data_dir.mkdir(parents=True, exist_ok=True)
        self.db_path = Path(env.get("PLATEPAL_TRACKER_DB") or (self.data_dir / "usage.sqlite3"))
        self.db_lock = threading.RLock()
        self.login_email_failure_limit = int(env.get("PLATEPAL_TRACKER_LOGIN_EMAIL_FAILURE_LIMIT", "10"))
        self.password_reset_email_hourly_limit = int(
            env.get("PLATEPAL_TRACKER_PASSWORD_RESET_EMAIL_HOURLY_LIMIT", "3"))
        self.password_reset_hourly_limit = int(
            env.get("PLATEPAL_TRACKER_PASSWORD_RESET_HOURLY_LIMIT", "5"))
        self._enc_prefix = "enc:v2:"
        self._enc_prefix_v1 = "enc:v1:"
        self._enc_aad_v1 = b"platepal-dish-v1"
        self._aes = self._load_storage_cipher(env, local_storage_key)
        self.password_reset_ttl_minutes = int(
            env.get("PLATEPAL_TRACKER_PASSWORD_RESET_TTL_MINUTES", "30"))
        self.mailer = mailer or Mailer.from_env(env)
        self.client = client or OpenRouterClient(self.base_url, self.api_key,
                                                 timeout=float(env.get("PLATEPAL_TRACKER_REQUEST_TIMEOUT", "90")))
        if price_book is None:
            price_book = PriceBook(self.models, fetcher=self.client.fetch_models)
        self.prices = price_book
        self._init_link(env)
        self._init_social(env)
        self._init_media(env)
        self._init_moderation(env, moderation_client)
        self._init_food_photo(env)
        self._init_db()

    # -- web access policy -------------------------------------------------
    PUBLIC_FORM_ORIGINS = frozenset({"https://plate-pal.de", "https://www.plate-pal.de"})
    PUBLIC_FORM_PATHS = frozenset({"/v1/auth/delete-request"})
    CORS_PUBLIC_PREFIXES = ("/v1/showcase/", "/v1/reports", "/v1/admin/")

    def cors_allows(self, origin: str, path: str) -> bool:
        """No wildcard CORS: only configured origins, plus the website's deletion form."""
        origin = origin.rstrip("/")
        if origin in self.cors_origins:
            return True
        if origin not in self.PUBLIC_FORM_ORIGINS:
            return False
        return path in self.PUBLIC_FORM_PATHS or path.startswith(self.CORS_PUBLIC_PREFIXES)

    def is_admin(self, token: str | None) -> bool:
        return bool(self._admin_token and token and
                    hmac.compare_digest(token.encode("utf-8"), self._admin_token.encode("utf-8")))

    # -- encrypted storage -------------------------------------------------
    def _load_storage_cipher(self, env: dict[str, str], local_storage_key: bool = True) -> Any:
        """Load the AES-256-GCM key.

        Order: PLATEPAL_TRACKER_STORAGE_KEY, ``$CREDENTIALS_DIRECTORY/storage_key``
        (systemd credentials), then the legacy ``data/storage.key`` file (created on
        first start, with a warning because it sits next to the database).

        With ``local_storage_key=False`` (the admin command line tools) only the first
        two sources count: a tool must never generate a key or fall back to a file
        that the service may not be using.
        """
        if AESGCM is None:
            raise ConfigError("python3-cryptography is required for encrypted storage")

        def decode(raw: str, origin: str) -> bytes:
            try:
                return base64.urlsafe_b64decode(raw + "=" * (-len(raw) % 4))
            except Exception as exc:
                raise ConfigError(f"{origin} must be url-safe base64") from exc

        raw = str(env.get("PLATEPAL_TRACKER_STORAGE_KEY", "")).strip()
        credentials_dir = str(env.get("CREDENTIALS_DIRECTORY", "")).strip()
        credential_path = Path(credentials_dir) / "storage_key" if credentials_dir else None
        if raw:
            key = decode(raw, "PLATEPAL_TRACKER_STORAGE_KEY")
        elif credential_path and credential_path.is_file():
            try:
                key = decode(credential_path.read_text(encoding="utf-8").strip(), "storage_key credential")
            except OSError as exc:
                raise ConfigError("Unreadable storage_key credential") from exc
        elif not local_storage_key:
            raise ConfigError(
                "No storage key available: set PLATEPAL_TRACKER_STORAGE_KEY or run the tool under "
                "the service's systemd credential (see deploy/README.md). Refusing to create a key.")
        else:
            key_path = self.data_dir / "storage.key"
            if key_path.exists():
                try:
                    key = decode(key_path.read_text(encoding="utf-8").strip(), "storage.key")
                except OSError as exc:
                    raise ConfigError(f"Unreadable storage key at {key_path}") from exc
                LOG.warning("Using the storage key file next to the database. Move it to "
                            "PLATEPAL_TRACKER_STORAGE_KEY or a systemd credential.")
            else:
                key = secrets.token_bytes(32)
                fd = os.open(key_path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
                try:
                    os.write(fd, base64.urlsafe_b64encode(key))
                finally:
                    os.close(fd)
                LOG.warning("Generated local storage encryption key at %s. Move it to "
                            "PLATEPAL_TRACKER_STORAGE_KEY or a systemd credential.", key_path)
        if len(key) != 32:
            raise ConfigError("Storage encryption key must decode to 32 bytes")
        self._storage_key = key
        return AESGCM(key)

    def _derive_key(self, label: str) -> bytes:
        """Independent sub-keys (ledger, token hashing, IP hashing) from the storage key."""
        return hmac.new(self._storage_key, b"platepal-tracker:" + label.encode("ascii"),
                        hashlib.sha256).digest()

    def _dish_aad(self, owner_id: int, dish_id: str) -> bytes:
        return f"platepal-dish-v2:{int(owner_id)}:{dish_id}".encode("utf-8")

    def _seal(self, data: bytes, aad: str) -> bytes:
        """AES-256-GCM with the storage key; 12-byte nonce prefix. ``aad`` binds the blob to its row."""
        nonce = secrets.token_bytes(12)
        return nonce + self._aes.encrypt(nonce, data, aad.encode("utf-8"))

    def _open(self, blob: bytes, aad: str) -> bytes:
        if len(blob) < 13:
            raise ValueError("sealed value is truncated")
        return self._aes.decrypt(blob[:12], blob[12:], aad.encode("utf-8"))

    def _seal_text(self, text: str, aad: str) -> str:
        return self._enc_prefix + base64.urlsafe_b64encode(
            self._seal(text.encode("utf-8"), aad)).decode("ascii")

    def _open_text(self, value: str, aad: str) -> str:
        if not value.startswith(self._enc_prefix):
            raise ValueError("not an enc:v2 value")
        body = value[len(self._enc_prefix):]
        return self._open(base64.urlsafe_b64decode(body + "=" * (-len(body) % 4)), aad).decode("utf-8")

    def _encrypt_text(self, text: str, owner_id: int, dish_id: str) -> str:
        return self._seal_text(text, self._dish_aad(owner_id, dish_id).decode("utf-8"))

    def _decrypt_text(self, value: Any, owner_id: int, dish_id: str) -> str:
        """Decrypt a stored payload. ``enc:v2`` binds ciphertext to its row; ``enc:v1`` is read-only legacy."""
        text = str(value or "")
        if text.startswith(self._enc_prefix):
            prefix, aad = self._enc_prefix, self._dish_aad(owner_id, dish_id)
        elif text.startswith(self._enc_prefix_v1):
            prefix, aad = self._enc_prefix_v1, self._enc_aad_v1
        else:
            return text
        body = text[len(prefix):]
        raw = base64.urlsafe_b64decode(body + "=" * (-len(body) % 4))
        if len(raw) < 13:
            raise ValueError("encrypted value is truncated")
        return self._aes.decrypt(raw[:12], raw[12:], aad).decode("utf-8")

    def _migrate_dish_payloads(self, conn: sqlite3.Connection) -> None:
        """Rewrite plaintext and enc:v1 payloads as row-bound enc:v2."""
        rows = conn.execute("SELECT owner_id, dish_id, payload FROM cloud_dishes").fetchall()
        for row in rows:
            payload = row["payload"]
            if isinstance(payload, str) and payload.startswith(self._enc_prefix):
                continue
            try:
                plain = self._decrypt_text(payload, row["owner_id"], row["dish_id"])
            except Exception:
                LOG.warning("Could not migrate an undecryptable dish payload")
                continue
            conn.execute(
                "UPDATE cloud_dishes SET payload=? WHERE owner_id=? AND dish_id=?",
                (self._encrypt_text(plain, row["owner_id"], row["dish_id"]),
                 row["owner_id"], row["dish_id"]),
            )

    # -- database ---------------------------------------------------------
    def _connect(self) -> sqlite3.Connection:
        conn = sqlite3.connect(self.db_path, timeout=15)
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA journal_mode=WAL")
        conn.execute("PRAGMA foreign_keys=ON")
        return conn

    def _init_db(self) -> None:
        with self.db_lock, self._connect() as conn:
            conn.executescript(
                """
                CREATE TABLE IF NOT EXISTS users (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    token_hash TEXT NOT NULL UNIQUE,
                    created_at TEXT NOT NULL,
                    ip_hash TEXT NOT NULL
                );
                CREATE TABLE IF NOT EXISTS requests (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    month TEXT NOT NULL,
                    ts TEXT NOT NULL,
                    model TEXT NOT NULL,
                    status TEXT NOT NULL,
                    prompt_tokens INTEGER NOT NULL DEFAULT 0,
                    completion_tokens INTEGER NOT NULL DEFAULT 0,
                    cost_usd REAL NOT NULL DEFAULT 0,
                    upstream_id TEXT NOT NULL DEFAULT ''
                );
                CREATE INDEX IF NOT EXISTS idx_requests_user_month
                    ON requests(user_id, month, status);
                CREATE INDEX IF NOT EXISTS idx_users_ip_created
                    ON users(ip_hash, created_at);
                CREATE TABLE IF NOT EXISTS auth_sessions (
                    token_hash TEXT PRIMARY KEY,
                    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    created_at TEXT NOT NULL,
                    last_seen_at TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_auth_sessions_user
                    ON auth_sessions(user_id);
                CREATE TABLE IF NOT EXISTS cloud_dishes (
                    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    dish_id TEXT NOT NULL,
                    payload TEXT NOT NULL,
                    updated_at TEXT NOT NULL,
                    PRIMARY KEY (owner_id, dish_id)
                );
                CREATE TABLE IF NOT EXISTS dish_shares (
                    owner_id INTEGER NOT NULL,
                    dish_id TEXT NOT NULL,
                    recipient_email TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    PRIMARY KEY (owner_id, dish_id, recipient_email),
                    FOREIGN KEY (owner_id, dish_id)
                        REFERENCES cloud_dishes(owner_id, dish_id) ON DELETE CASCADE
                );
                CREATE INDEX IF NOT EXISTS idx_dish_shares_recipient
                    ON dish_shares(recipient_email);
                CREATE TABLE IF NOT EXISTS password_resets (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    code_hash TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    expires_at TEXT NOT NULL,
                    used_at TEXT
                );
                CREATE INDEX IF NOT EXISTS idx_password_resets_user
                    ON password_resets(user_id);
                CREATE TABLE IF NOT EXISTS usage_ledger (
                    email_key TEXT NOT NULL,
                    month TEXT NOT NULL,
                    spent_usd REAL NOT NULL DEFAULT 0,
                    updated_at TEXT NOT NULL,
                    PRIMARY KEY (email_key, month)
                );
                CREATE TABLE IF NOT EXISTS registration_log (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    ip_hash TEXT NOT NULL,
                    ts TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_registration_log_ip
                    ON registration_log(ip_hash, ts);
                CREATE TABLE IF NOT EXISTS email_tokens (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    kind TEXT NOT NULL,
                    token_hash TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    expires_at TEXT NOT NULL,
                    used_at TEXT,
                    attempts INTEGER NOT NULL DEFAULT 0
                );
                CREATE INDEX IF NOT EXISTS idx_email_tokens_hash ON email_tokens(token_hash);
                CREATE INDEX IF NOT EXISTS idx_email_tokens_user ON email_tokens(user_id, kind);
                CREATE TABLE IF NOT EXISTS ai_reports (
                    id TEXT PRIMARY KEY,
                    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                    request_id TEXT,
                    model TEXT,
                    category TEXT NOT NULL,
                    comment TEXT,
                    message_excerpt TEXT,
                    app_version TEXT,
                    locale TEXT,
                    created_at TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_ai_reports_created ON ai_reports(created_at);
                CREATE INDEX IF NOT EXISTS idx_ai_reports_user ON ai_reports(user_id);
                CREATE TABLE IF NOT EXISTS spend_daily (
                    day TEXT PRIMARY KEY,
                    usd REAL NOT NULL DEFAULT 0
                );
                CREATE TABLE IF NOT EXISTS throttle_events (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    scope TEXT NOT NULL,
                    key TEXT NOT NULL,
                    ts REAL NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_throttle_lookup
                    ON throttle_events(scope, key, ts);
                """
            )
            conn.executescript(self.LINK_SCHEMA)
            social_schema.init_schema(conn)
            self._add_columns(conn, "users", (
                ("email", "TEXT"),
                ("password_hash", "TEXT"),
                ("plan", "TEXT NOT NULL DEFAULT 'free'"),
                ("email_verified_at", "TEXT"),
                ("terms_version", "TEXT"),
                ("terms_accepted_at", "TEXT"),
                ("age_confirmed", "INTEGER"),
                ("last_active_at", "TEXT"),
                ("inactivity_notice_at", "TEXT"),
            ))
            self._add_columns(conn, "requests", (("public_id", "TEXT"),))
            conn.execute(
                "UPDATE users SET last_active_at = COALESCE("
                "(SELECT MAX(last_seen_at) FROM auth_sessions WHERE user_id=users.id), created_at) "
                "WHERE last_active_at IS NULL")
            conn.execute(
                "CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email "
                "ON users(email) WHERE email IS NOT NULL"
            )
            self._migrate_dish_payloads(conn)
            conn.commit()

    @staticmethod
    def _add_columns(conn: sqlite3.Connection, table: str, columns: Iterable[tuple[str, str]]) -> None:
        """Idempotent ``ALTER TABLE ADD COLUMN`` that only skips already existing columns."""
        existing = {row[1] for row in conn.execute(f"PRAGMA table_info({table})")}
        for name, ddl in columns:
            if name not in existing:
                conn.execute(f"ALTER TABLE {table} ADD COLUMN {name} {ddl}")

    # -- tokens & accounts ------------------------------------------------
    @staticmethod
    def token_hash(token: str) -> str:
        return hashlib.sha256(token.encode("utf-8")).hexdigest()

    def _ip_hash(self, ip: str) -> str:
        """Keyed hash: the stored value cannot be reversed by enumerating IPv4 space."""
        return hmac.new(self._derive_key("ip"), ip.encode("utf-8"), hashlib.sha256).hexdigest()[:32]

    def _ledger_key(self, email: str) -> str:
        """HMAC-SHA256(server secret, normalized email): the ledger never stores the address."""
        return hmac.new(self._derive_key("ledger-email"), email.strip().lower().encode("utf-8"),
                        hashlib.sha256).hexdigest()

    def _email_key(self, email: str) -> str:
        return hmac.new(self._derive_key("email"), email.strip().lower().encode("utf-8"),
                        hashlib.sha256).hexdigest()[:32]

    # -- persisted throttles ---------------------------------------------
    def _throttle_check(self, scope: str, key: str, limit: int, window: int,
                        code: str, message: str) -> bool:
        """Raise 429 once ``limit`` events happened in ``window`` seconds."""
        if limit <= 0 or not key:
            return False
        cutoff = self.clock().timestamp() - max(1, window)
        with self.db_lock, self._connect() as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM throttle_events WHERE scope=? AND key=? AND ts>=?",
                (scope, key, cutoff)).fetchone()[0]
        if count >= limit:
            raise APIError(429, message, code, "rate_limit_error")
        return False

    def _throttle_hit(self, scope: str, key: str) -> None:
        if not key:
            return
        with self.db_lock, self._connect() as conn:
            conn.execute("INSERT INTO throttle_events(scope, key, ts) VALUES (?,?,?)",
                         (scope, key, self.clock().timestamp()))
            conn.commit()

    def _throttle_clear(self, scope: str, key: str) -> None:
        with self.db_lock, self._connect() as conn:
            conn.execute("DELETE FROM throttle_events WHERE scope=? AND key=?", (scope, key))
            conn.commit()

    def register(self, ip: str) -> dict:
        raise APIError(
            410,
            "Anonymous AI accounts are retired. Sign in with a PlatePal account.",
            "platepal_login_required",
            "invalid_request_error",
        )

    def _create_session(self, conn: sqlite3.Connection, user_id: int, now: datetime) -> str:
        token = TOKEN_PREFIX + secrets.token_urlsafe(24)
        conn.execute(
            "INSERT INTO auth_sessions(token_hash, user_id, created_at, last_seen_at) "
            "VALUES (?,?,?,?)",
            (self.token_hash(token), user_id, iso(now), iso(now)))
        # keep the newest sessions only; the oldest ones are revoked
        conn.execute(
            "DELETE FROM auth_sessions WHERE user_id=? AND token_hash NOT IN ("
            "SELECT token_hash FROM auth_sessions WHERE user_id=? "
            "ORDER BY created_at DESC, rowid DESC LIMIT ?)",
            (user_id, user_id, self.max_sessions_per_user))
        return token

    def _session_expired(self, created_at: str, last_seen_at: str, now: datetime) -> bool:
        created = parse_iso(created_at)
        last_seen = parse_iso(last_seen_at)
        if created is None or last_seen is None:
            return True
        return now - created > self.session_ttl or now - last_seen > self.session_idle_ttl

    def prune_sessions(self) -> int:
        """Delete sessions past their absolute or idle lifetime."""
        now = self.clock()
        absolute = iso(now - self.session_ttl)
        idle = iso(now - self.session_idle_ttl)
        with self.db_lock, self._connect() as conn:
            cur = conn.execute(
                "DELETE FROM auth_sessions WHERE created_at<? OR last_seen_at<?", (absolute, idle))
            conn.commit()
            return cur.rowcount

    def _account_for_token(self, token: str | None, touch: bool = False) -> sqlite3.Row:
        if not token or not TOKEN_RE.match(token):
            raise APIError(401, "Sign in to use PlatePal AI.", "platepal_login_required",
                           "authentication_error")
        token_hash = self.token_hash(token)
        now = iso(self.clock())
        with self.db_lock, self._connect() as conn:
            row = conn.execute(
                "SELECT u.*, s.created_at AS session_created_at, s.last_seen_at AS session_seen_at "
                "FROM auth_sessions s JOIN users u ON u.id = s.user_id "
                "WHERE s.token_hash=?",
                (token_hash,)).fetchone()
            if row and self._session_expired(row["session_created_at"], row["session_seen_at"],
                                             self.clock()):
                conn.execute("DELETE FROM auth_sessions WHERE token_hash=?", (token_hash,))
                conn.commit()
                row = None
                expired = True
            else:
                expired = False
            if row:
                if touch:
                    conn.execute("UPDATE auth_sessions SET last_seen_at=? WHERE token_hash=?",
                                 (now, token_hash))
                    active = parse_iso(row["last_active_at"])
                    if active is None or self.clock() - active > timedelta(hours=1):
                        conn.execute("UPDATE users SET last_active_at=?, inactivity_notice_at=NULL "
                                     "WHERE id=?", (now, row["id"]))
                    conn.commit()
                return row
            legacy = None if expired else conn.execute(
                "SELECT 1 FROM users WHERE token_hash=?", (token_hash,)).fetchone()
        if legacy:
            raise APIError(401, "Sign in to use PlatePal AI.", "platepal_login_required",
                           "authentication_error")
        raise APIError(401, "Your session expired. Sign in again.", "platepal_invalid_token",
                       "authentication_error")

    def _user_for_token(self, token: str | None) -> sqlite3.Row:
        return self._account_for_token(token, touch=True)

    def _account_data(self, user: sqlite3.Row) -> dict:
        data = {
            "email": user["email"],
            "plan": user["plan"] or "free",
            "created_at": user["created_at"],
            "email_verified": bool(user["email_verified_at"]),
        }
        if self._food_photo_permitted(user):  # the key is absent for everyone else
            data["food_photo"] = True
        return data

    def _auth_payload(self, user: sqlite3.Row, token: str) -> dict:
        return {
            "token": token,
            "account": self._account_data(user),
            "usage": self._usage_payload(user),
        }

    def _check_registration_limit(self, conn: sqlite3.Connection, ip_hash: str, now: datetime) -> None:
        if self.registration_daily_limit <= 0:
            return
        cutoff = iso(now - timedelta(days=1))
        count = conn.execute(
            "SELECT COUNT(*) FROM registration_log WHERE ip_hash=? AND ts>=?",
            (ip_hash, cutoff)).fetchone()[0]
        if count >= self.registration_daily_limit:
            raise APIError(429, "Too many new accounts from this network. Try again later.",
                           "platepal_registration_rate_limit", "rate_limit_error")

    def auth_register(self, body: Any, ip: str, integrity_token: str | None = None,
                      request_hash: str | None = None) -> dict:
        self.check_integrity(integrity_token, None, request_hash)
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        email = normalize_email(body.get("email"))
        password_hash = hash_password(validate_password(body.get("password")))
        terms_version = body.get("accepted_terms_version")
        if terms_version is not None and (
                not isinstance(terms_version, str) or not TERMS_VERSION_RE.match(terms_version)):
            raise APIError(400, "Invalid terms version.", "platepal_bad_request")
        age_confirmed = body.get("age_confirmed")
        if age_confirmed is not None and not isinstance(age_confirmed, bool):
            raise APIError(400, "age_confirmed must be a boolean.", "platepal_bad_request")
        now = self.clock()
        ip_hash = self._ip_hash(ip)
        with self.db_lock, self._connect() as conn:
            existing = conn.execute("SELECT id FROM users WHERE email=?", (email,)).fetchone()
            if existing:
                raise APIError(409, "An account with this email already exists.",
                               "platepal_account_exists", "invalid_request_error")
            self._check_registration_limit(conn, ip_hash, now)
            cursor = conn.execute(
                "INSERT INTO users(token_hash, created_at, ip_hash, email, password_hash, plan, "
                "terms_version, terms_accepted_at, age_confirmed, last_active_at) "
                "VALUES (?,?,?,?,?,?,?,?,?,?)",
                ("account:" + secrets.token_hex(16), iso(now), ip_hash, email,
                 password_hash, "free", terms_version,
                 iso(now) if terms_version else None,
                 None if age_confirmed is None else int(age_confirmed), iso(now)))
            user_id = cursor.lastrowid
            conn.execute("INSERT INTO registration_log(ip_hash, ts) VALUES (?,?)",
                         (ip_hash, iso(now)))
            self._inherit_ledger(conn, int(user_id), email, now)
            token = self._create_session(conn, int(user_id), now)
            conn.commit()
            user = conn.execute("SELECT * FROM users WHERE id=?", (user_id,)).fetchone()
        try:
            self.send_verification_email(user)
        except Exception as exc:  # registration must not fail because mail is down
            LOG.warning("verification mail not sent: %s", type(exc).__name__)
        return self._auth_payload(user, token)

    def auth_login(self, body: Any, ip: str = "", integrity_token: str | None = None,
                   request_hash: str | None = None) -> dict:
        self.check_integrity(integrity_token, None, request_hash)
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        email = str(body.get("email") or "").strip().lower()
        password = str(body.get("password") or "")
        ip_key = self._ip_hash(ip) if ip else ""
        email_key = self._email_key(email) if email else ""
        message = "Too many sign-in attempts. Try again later."
        self._throttle_check("login_fail:ip", ip_key, self.login_failure_limit,
                             self.login_failure_window, "platepal_login_rate_limit", message)
        self._throttle_check("login_fail:email", email_key, self.login_email_failure_limit,
                             self.login_failure_window, "platepal_login_rate_limit", message)
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            user = conn.execute(
                "SELECT * FROM users WHERE email=? AND password_hash IS NOT NULL",
                (email,)).fetchone()
            if user:
                valid = verify_password(password, user["password_hash"])
            else:
                burn_password_check(password)
                valid = False
            if not valid:
                self._throttle_hit("login_fail:ip", ip_key)
                self._throttle_hit("login_fail:email", email_key)
                raise APIError(401, "Wrong email or password.", "platepal_invalid_credentials",
                               "authentication_error")
            if password_needs_rehash(user["password_hash"]):
                conn.execute("UPDATE users SET password_hash=? WHERE id=?",
                             (hash_password(password), user["id"]))
            token = self._create_session(conn, int(user["id"]), now)
            conn.commit()
        self._throttle_clear("login_fail:email", email_key)
        return self._auth_payload(user, token)

    # -- email verification -------------------------------------------------
    def _token_mac(self, kind: str, value: str) -> str:
        return hmac.new(self._derive_key("email-token"), f"{kind}:{value}".encode("utf-8"),
                        hashlib.sha256).hexdigest()

    def _issue_email_tokens(self, conn: sqlite3.Connection, user_id: int, now: datetime) -> tuple[str, str]:
        code = f"{secrets.randbelow(1_000_000):06d}"
        link_token = secrets.token_urlsafe(24)
        conn.execute("DELETE FROM email_tokens WHERE user_id=? AND kind IN ('verify_code','verify_link')",
                     (user_id,))
        expires = iso(now + self.email_token_ttl)
        conn.execute(
            "INSERT INTO email_tokens(user_id, kind, token_hash, created_at, expires_at) VALUES (?,?,?,?,?)",
            (user_id, "verify_code", self._token_mac("verify_code", f"{user_id}:{code}"), iso(now), expires))
        conn.execute(
            "INSERT INTO email_tokens(user_id, kind, token_hash, created_at, expires_at) VALUES (?,?,?,?,?)",
            (user_id, "verify_link", self._token_mac("verify_link", link_token), iso(now), expires))
        return code, link_token

    def send_verification_email(self, user: sqlite3.Row) -> bool:
        """Create a fresh code and link and mail them. Returns False if mail is not configured."""
        if user["email_verified_at"] or not self.mailer.configured:
            return False
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            code, link_token = self._issue_email_tokens(conn, int(user["id"]), now)
            conn.commit()
        link = f"{self.public_base_url}/v1/auth/verify-email?token={link_token}"
        subject, body = pages.verification_mail(code, link)
        self.mailer.send_mail(user["email"], subject, body)
        return True

    def auth_request_verification(self, token: str | None, ip: str = "") -> dict:
        user = self._account_for_token(token, touch=True)
        if user["email_verified_at"]:
            return {"sent": False, "email_verified": True}
        if not self.mailer.configured:
            raise APIError(503, "Email is not configured yet.", "platepal_mail_unavailable", "server_error")
        too_many = "Too many confirmation emails requested. Try again tomorrow."
        account_key = f"u{user['id']}"
        self._throttle_check("verify_req:account", account_key, 5, 86400,
                             "platepal_verification_rate_limit", too_many)
        if ip:
            self._throttle_check("verify_req:ip", self._ip_hash(ip), 20, 86400,
                                 "platepal_verification_rate_limit", too_many)
            self._throttle_hit("verify_req:ip", self._ip_hash(ip))
        self._throttle_hit("verify_req:account", account_key)
        try:
            self.send_verification_email(user)
        except Exception as exc:
            LOG.warning("verification mail failed: %s", type(exc).__name__)
            raise APIError(503, "Could not send the confirmation email. Try again later.",
                           "platepal_mail_failed", "server_error") from exc
        return {"sent": True}

    def _mark_verified(self, conn: sqlite3.Connection, user_id: int, now: datetime) -> None:
        conn.execute("UPDATE users SET email_verified_at=? WHERE id=? AND email_verified_at IS NULL",
                     (iso(now), user_id))
        conn.execute("UPDATE email_tokens SET used_at=? WHERE user_id=? "
                     "AND kind IN ('verify_code','verify_link') AND used_at IS NULL", (iso(now), user_id))

    def auth_verify_email(self, token: str | None, body: Any, ip: str = "") -> dict:
        user = self._account_for_token(token, touch=True)
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        if user["email_verified_at"]:
            return {"email_verified": True}
        code = str(body.get("code") or "").strip()
        ip_key = self._ip_hash(ip) if ip else ""
        account_key = f"u{user['id']}"
        too_many = "Too many wrong codes. Request a new code later."
        self._throttle_check("verify_fail:account", account_key, 10, 3600,
                             "platepal_verification_rate_limit", too_many)
        self._throttle_check("verify_fail:ip", ip_key, 30, 3600,
                             "platepal_verification_rate_limit", too_many)
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            row = conn.execute(
                "SELECT id, token_hash, expires_at, attempts FROM email_tokens "
                "WHERE user_id=? AND kind='verify_code' AND used_at IS NULL ORDER BY id DESC LIMIT 1",
                (user["id"],)).fetchone()
            valid = False
            if row and CODE_RE.match(code) and int(row["attempts"]) < 5:
                expires = parse_iso(row["expires_at"])
                expected = self._token_mac("verify_code", f"{user['id']}:{code}")
                valid = bool(expires and expires >= now and hmac.compare_digest(expected, row["token_hash"]))
            if not valid:
                if row:
                    conn.execute("UPDATE email_tokens SET attempts=attempts+1 WHERE id=?", (row["id"],))
                    conn.commit()
                self._throttle_hit("verify_fail:account", account_key)
                self._throttle_hit("verify_fail:ip", ip_key)
                raise APIError(400, "Invalid or expired confirmation code.",
                               "platepal_invalid_verification_code")
            self._mark_verified(conn, int(user["id"]), now)
            conn.commit()
        return {"email_verified": True}

    def verify_email_link(self, link_token: str, ip: str = "") -> bool:
        """Link flavour of the confirmation (works for old app versions and mail clients)."""
        ip_key = self._ip_hash(ip) if ip else ""
        try:
            self._throttle_check("verify_fail:ip", ip_key, 30, 3600, "platepal_verification_rate_limit", "")
        except APIError:
            return False
        now = self.clock()
        row = None
        if LINK_TOKEN_RE.match(link_token or ""):
            with self.db_lock, self._connect() as conn:
                row = conn.execute(
                    "SELECT id, user_id, expires_at FROM email_tokens WHERE token_hash=? "
                    "AND kind='verify_link'", (self._token_mac("verify_link", link_token),)
                ).fetchone()
                expires = parse_iso(row["expires_at"]) if row else None
                if row and expires and expires >= now:
                    self._mark_verified(conn, int(row["user_id"]), now)
                    conn.commit()
                    return True
        self._throttle_hit("verify_fail:ip", ip_key)
        return False

    def auth_logout(self, token: str | None) -> dict:
        if token and TOKEN_RE.match(token):
            with self.db_lock, self._connect() as conn:
                conn.execute("DELETE FROM auth_sessions WHERE token_hash=?",
                             (self.token_hash(token),))
                conn.commit()
        return {"ok": True}

    def auth_me(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        return {"account": self._account_data(user), "usage": self._usage_payload(user),
                "email_verified": bool(user["email_verified_at"])}

    def auth_change_password(self, token: str | None, body: Any) -> dict:
        user = self._account_for_token(token, touch=True)
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        current = str(body.get("current_password") or "")
        new_password = validate_password(body.get("new_password"))
        if not verify_password(current, user["password_hash"]):
            raise APIError(400, "Current password is wrong.", "platepal_invalid_current_password")
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            conn.execute("UPDATE users SET password_hash=? WHERE id=?",
                         (hash_password(new_password), user["id"]))
            conn.execute("DELETE FROM auth_sessions WHERE user_id=?", (user["id"],))
            conn.execute("DELETE FROM admin_sessions WHERE user_id=?", (user["id"],))
            conn.execute("UPDATE password_resets SET used_at=? WHERE user_id=? AND used_at IS NULL",
                         (iso(now), user["id"]))
            new_token = self._create_session(conn, int(user["id"]), now)
            conn.commit()
            updated = conn.execute("SELECT * FROM users WHERE id=?", (user["id"],)).fetchone()
        return self._auth_payload(updated, new_token)

    @staticmethod
    def _reset_code_hash(code: str) -> str:
        return hashlib.sha256(("platepal-reset:" + code.strip().lower()).encode("utf-8")).hexdigest()

    def auth_request_password_reset(self, body: Any, ip: str = "") -> dict:
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        email = normalize_email(body.get("email"))
        if not self.mailer.configured:
            raise APIError(503, "Password reset email is not configured yet.",
                           "platepal_mail_unavailable", "server_error")
        if ip:
            self._throttle_check("forgot:ip", self._ip_hash(ip), self.password_reset_hourly_limit,
                                 3600, "platepal_reset_rate_limit",
                                 "Too many password reset requests. Try again later.")
            self._throttle_hit("forgot:ip", self._ip_hash(ip))
        email_key = self._email_key(email)
        try:
            self._throttle_check("forgot:email", email_key, self.password_reset_email_hourly_limit,
                                 3600, "platepal_reset_rate_limit", "")
        except APIError:
            return {"ok": True}  # silent: do not reveal that this address exists
        self._throttle_hit("forgot:email", email_key)
        now = self.clock()
        code = secrets.token_hex(16)
        expires = now + timedelta(minutes=self.password_reset_ttl_minutes)
        with self.db_lock, self._connect() as conn:
            user = conn.execute(
                "SELECT id, email FROM users WHERE email=? AND password_hash IS NOT NULL",
                (email,)).fetchone()
            if user:
                conn.execute("DELETE FROM password_resets WHERE user_id=?", (user["id"],))
                conn.execute(
                    "INSERT INTO password_resets(user_id, code_hash, created_at, expires_at) "
                    "VALUES (?,?,?,?)",
                    (user["id"], self._reset_code_hash(code), iso(now), iso(expires)))
                conn.commit()
        if user:
            try:
                self.mailer.send_password_reset(
                    email, code, self.password_reset_ttl_minutes)
            except Exception as exc:
                LOG.warning("password reset mail failed: %s", type(exc).__name__)
                with self.db_lock, self._connect() as conn:
                    conn.execute("DELETE FROM password_resets WHERE user_id=?", (user["id"],))
                    conn.commit()
                raise APIError(503, "Could not send the reset email. Try again later.",
                               "platepal_mail_failed", "server_error") from exc
        return {"ok": True}

    def auth_reset_password(self, body: Any, ip: str = "") -> dict:
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        email = normalize_email(body.get("email"))
        code = str(body.get("code") or "").strip()
        new_password = validate_password(body.get("new_password"))
        if not code:
            raise APIError(400, "Invalid or expired reset code.",
                           "platepal_invalid_reset_code")
        ip_key = self._ip_hash(ip) if ip else ""
        email_key = self._email_key(email)
        too_many = "Too many reset attempts. Try again later."
        self._throttle_check("reset_fail:ip", ip_key, 30, 3600, "platepal_reset_rate_limit", too_many)
        self._throttle_check("reset_fail:email", email_key, 10, 3600,
                             "platepal_reset_rate_limit", too_many)
        now = self.clock()
        if now.tzinfo is None:
            now = now.replace(tzinfo=timezone.utc)
        now_utc = now.astimezone(timezone.utc)
        with self.db_lock, self._connect() as conn:
            user = conn.execute(
                "SELECT id FROM users WHERE email=? AND password_hash IS NOT NULL",
                (email,)).fetchone()
            reset = None
            if user:
                reset = conn.execute(
                    "SELECT id, expires_at FROM password_resets "
                    "WHERE user_id=? AND code_hash=? AND used_at IS NULL "
                    "ORDER BY id DESC LIMIT 1",
                    (user["id"], self._reset_code_hash(code))).fetchone()
            if not user or not reset:
                self._throttle_hit("reset_fail:ip", ip_key)
                self._throttle_hit("reset_fail:email", email_key)
                raise APIError(400, "Invalid or expired reset code.",
                               "platepal_invalid_reset_code")
            try:
                expires = datetime.fromisoformat(str(reset["expires_at"]).replace("Z", "+00:00"))
                if expires.tzinfo is None:
                    expires = expires.replace(tzinfo=timezone.utc)
            except ValueError as exc:
                raise APIError(400, "Invalid or expired reset code.",
                               "platepal_invalid_reset_code") from exc
            if expires.astimezone(timezone.utc) < now_utc:
                raise APIError(400, "Invalid or expired reset code.",
                               "platepal_invalid_reset_code")
            conn.execute("UPDATE users SET password_hash=? WHERE id=?",
                         (hash_password(new_password), user["id"]))
            conn.execute("UPDATE password_resets SET used_at=? WHERE user_id=?",
                         (iso(now_utc), user["id"]))
            conn.execute("DELETE FROM auth_sessions WHERE user_id=?", (user["id"],))
            conn.execute("DELETE FROM admin_sessions WHERE user_id=?", (user["id"],))
            conn.commit()
        return {"ok": True}

    def auth_delete_account(self, token: str | None, body: Any) -> dict:
        user = self._account_for_token(token, touch=True)
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        password = str(body.get("password") or "")
        if not verify_password(password, user["password_hash"]):
            raise APIError(400, "Password is wrong.", "platepal_invalid_current_password")
        with self.db_lock, self._connect() as conn:
            media_ids = self._purge_user(conn, user)
            conn.commit()
        self._media_delete_all(media_ids)
        return {"ok": True}

    def _inherit_ledger(self, conn: sqlite3.Connection, user_id: int, email: str,
                        now: datetime) -> None:
        """A re-registered address starts the month with what its deleted account spent."""
        row = conn.execute(
            "SELECT spent_usd FROM usage_ledger WHERE email_key=? AND month=?",
            (self._ledger_key(email), month_key(now))).fetchone()
        if row and float(row["spent_usd"]) > 0:
            conn.execute(
                "INSERT INTO requests(user_id, month, ts, model, status, cost_usd) "
                "VALUES (?,?,?,?,?,?)",
                (user_id, month_key(now), iso(now), LEDGER_MODEL, "settled", float(row["spent_usd"])))

    def _purge_user(self, conn: sqlite3.Connection, user: sqlite3.Row) -> list[str]:
        """Delete an account and everything tied to it, keeping only the pseudonymous usage ledger.

        Returns the media ids of the community content; the caller deletes their files after the commit.
        """
        media_ids: list[str] = []
        author = conn.execute("SELECT id FROM authors WHERE user_id=?", (user["id"],)).fetchone()
        if author is not None:
            media_ids = self._erase_author(conn, author["id"])
        self._erase_reporter(conn, user)
        now = self.clock()
        email = str(user["email"] or "")
        if email:
            spent = conn.execute(
                "SELECT month, COALESCE(SUM(cost_usd),0) AS spent FROM requests "
                "WHERE user_id=? AND status IN ('pending','settled') GROUP BY month",
                (user["id"],)).fetchall()
            for row in spent:
                if float(row["spent"]) <= 0:
                    continue
                conn.execute(
                    "INSERT INTO usage_ledger(email_key, month, spent_usd, updated_at) VALUES (?,?,?,?) "
                    "ON CONFLICT(email_key, month) DO UPDATE SET "
                    "spent_usd=MAX(spent_usd, excluded.spent_usd), updated_at=excluded.updated_at",
                    (self._ledger_key(email), row["month"], float(row["spent"]), iso(now)))
            conn.execute("DELETE FROM dish_shares WHERE recipient_email=?", (email,))
        conn.execute("DELETE FROM admin_sessions WHERE user_id=?", (user["id"],))
        conn.execute("DELETE FROM auth_sessions WHERE user_id=?", (user["id"],))
        conn.execute("DELETE FROM password_resets WHERE user_id=?", (user["id"],))
        self._delete_link(conn, int(user["id"]))
        conn.execute("DELETE FROM admin_recovery_codes WHERE user_id=?", (user["id"],))
        conn.execute("DELETE FROM admin_accounts WHERE user_id=?", (user["id"],))
        conn.execute("DELETE FROM users WHERE id=?", (user["id"],))
        return media_ids

    # -- AI malfunction reports ---------------------------------------------
    REPORT_CATEGORIES = ("incorrect_nutrition", "harmful_advice", "offensive", "other")

    @staticmethod
    def _optional_text(body: dict, key: str, limit: int) -> str | None:
        value = body.get(key)
        if value is None:
            return None
        if not isinstance(value, str):
            raise APIError(400, f"{key} must be a string.", "platepal_bad_request")
        value = value.strip()
        if len(value) > limit:
            raise APIError(400, f"{key} is too long (max {limit} characters).", "platepal_bad_request")
        return value or None

    def ai_report(self, token: str | None, body: Any) -> dict:
        user = self._account_for_token(token, touch=True)
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        category = body.get("category")
        if category not in self.REPORT_CATEGORIES:
            raise APIError(400, "Unknown report category.", "platepal_bad_request")
        values = {
            "request_id": self._optional_text(body, "request_id", 64),
            "model": self._optional_text(body, "model", 100),
            "comment": self._optional_text(body, "comment", 1000),
            "message_excerpt": self._optional_text(body, "message_excerpt", 2000),
            "app_version": self._optional_text(body, "app_version", 32),
            "locale": self._optional_text(body, "locale", 16),
        }
        self._throttle_check("report:account", f"u{user['id']}", 20, 86400,
                             "platepal_report_rate_limit", "Too many reports today. Try again tomorrow.")
        self._throttle_hit("report:account", f"u{user['id']}")
        report_id = "rep_" + secrets.token_hex(8)
        with self.db_lock, self._connect() as conn:
            conn.execute(
                "INSERT INTO ai_reports(id, user_id, request_id, model, category, comment, "
                "message_excerpt, app_version, locale, created_at) VALUES (?,?,?,?,?,?,?,?,?,?)",
                (report_id, user["id"], values["request_id"], values["model"], category,
                 values["comment"], values["message_excerpt"], values["app_version"],
                 values["locale"], iso(self.clock())))
            conn.commit()
        return {"id": report_id}

    # -- account export (GDPR Art. 15 / 20) -----------------------------------
    def account_export(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        self._throttle_check("export:account", f"u{user['id']}", 10, 86400,
                             "platepal_export_rate_limit", "Too many exports today. Try again tomorrow.")
        self._throttle_hit("export:account", f"u{user['id']}")
        conn = self._connect()
        try:
            usage = conn.execute(
                "SELECT month, SUM(model != 'ledger') AS requests, "
                "SUM(CASE WHEN model != 'ledger' THEN cost_usd ELSE 0 END) AS spent_usd, "
                "SUM(CASE WHEN model = 'ledger' THEN cost_usd ELSE 0 END) AS carried_over_usd "
                "FROM requests WHERE user_id=? AND status IN ('pending','settled') "
                "GROUP BY month ORDER BY month", (user["id"],)).fetchall()
            own_rows = conn.execute(
                "SELECT d.*, u.email AS owner_email FROM cloud_dishes d JOIN users u ON u.id=d.owner_id "
                "WHERE d.owner_id=? ORDER BY d.dish_id", (user["id"],)).fetchall()
            dishes = [self._dish_record(row, self._shares_for(conn, int(user["id"]), row["dish_id"]))
                      for row in own_rows]
            given = conn.execute(
                "SELECT dish_id, recipient_email, created_at FROM dish_shares WHERE owner_id=? "
                "ORDER BY created_at", (user["id"],)).fetchall()
            received = conn.execute(
                "SELECT s.dish_id, u.email AS owner_email, s.created_at FROM dish_shares s "
                "JOIN users u ON u.id=s.owner_id WHERE s.recipient_email=? AND s.owner_id<>? "
                "ORDER BY s.created_at", (user["email"], user["id"])).fetchall()
            reports = conn.execute(
                "SELECT id, request_id, model, category, comment, message_excerpt, app_version, "
                "locale, created_at FROM ai_reports WHERE user_id=? ORDER BY created_at",
                (user["id"],)).fetchall()
            platepal = self.link_export(conn, int(user["id"]))
            community = self.social_export(conn, int(user["id"]))
        finally:
            conn.close()
        return {
            "exported_at": iso(self.clock()),
            "account": {
                "email": user["email"],
                "created_at": user["created_at"],
                "plan": user["plan"] or "free",
                "email_verified": bool(user["email_verified_at"]),
                "email_verified_at": user["email_verified_at"],
                "terms_version": user["terms_version"],
                "terms_accepted_at": user["terms_accepted_at"],
                "age_confirmed": None if user["age_confirmed"] is None else bool(user["age_confirmed"]),
                "last_active_at": user["last_active_at"],
            },
            "usage_by_month": [{
                "month": row["month"], "requests": int(row["requests"] or 0),
                "spent_usd": round(float(row["spent_usd"] or 0), 6),
                "carried_over_usd": round(float(row["carried_over_usd"] or 0), 6),
            } for row in usage],
            "dishes": dishes,
            "shares": {
                "given": [dict(row) for row in given],
                "received": [dict(row) for row in received],
            },
            "reports": [dict(row) for row in reports],
            "platepal_link": platepal,
            "community": community,
        }

    # -- web account deletion (enumeration safe) ---------------------------------
    def _background(self, fn: Callable[[], None]) -> None:
        """Run mail delivery off the request thread so timing does not reveal accounts."""
        threading.Thread(target=fn, daemon=True).start()

    def auth_delete_request(self, body: Any, ip: str = "") -> dict:
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        email = normalize_email(body.get("email"))
        if ip:
            self._throttle_check("delete_req:ip", self._ip_hash(ip), 5, 3600,
                                 "platepal_rate_limit", "Too many requests. Try again later.")
            self._throttle_hit("delete_req:ip", self._ip_hash(ip))
        email_key = self._email_key(email)
        try:
            self._throttle_check("delete_req:email", email_key, 3, 86400, "platepal_rate_limit", "")
        except APIError:
            return {"accepted": True}  # silent: identical answer for every address
        self._throttle_hit("delete_req:email", email_key)
        now = self.clock()
        with self.db_lock, self._connect() as conn:
            user = conn.execute("SELECT id FROM users WHERE email=?", (email,)).fetchone()
            link_token = None
            if user:
                link_token = secrets.token_urlsafe(24)
                conn.execute("DELETE FROM email_tokens WHERE user_id=? AND kind='delete'", (user["id"],))
                conn.execute(
                    "INSERT INTO email_tokens(user_id, kind, token_hash, created_at, expires_at) "
                    "VALUES (?,?,?,?,?)",
                    (user["id"], "delete", self._token_mac("delete", link_token), iso(now),
                     iso(now + self.email_token_ttl)))
                conn.commit()
        if link_token:
            if not self.mailer.configured:
                LOG.warning("deletion requested but SMTP is not configured")
            else:
                subject, text = pages.deletion_mail(
                    f"{self.public_base_url}/v1/auth/delete-confirm?token={link_token}")

                def send() -> None:
                    try:
                        self.mailer.send_mail(email, subject, text)
                    except Exception as exc:
                        LOG.warning("deletion mail failed: %s", type(exc).__name__)

                self._background(send)
        return {"accepted": True}

    def _delete_token_row(self, conn: sqlite3.Connection, link_token: str) -> sqlite3.Row | None:
        if not LINK_TOKEN_RE.match(link_token or ""):
            return None
        row = conn.execute(
            "SELECT t.id, t.user_id, t.expires_at FROM email_tokens t "
            "WHERE t.token_hash=? AND t.kind='delete' AND t.used_at IS NULL",
            (self._token_mac("delete", link_token),)).fetchone()
        expires = parse_iso(row["expires_at"]) if row else None
        if row and expires and expires >= self.clock():
            return row
        return None

    def delete_confirm_valid(self, link_token: str, ip: str = "") -> bool:
        """GET step: only checks the token, never deletes (mail scanners open links)."""
        ip_key = self._ip_hash(ip) if ip else ""
        try:
            self._throttle_check("delete_fail:ip", ip_key, 30, 3600, "platepal_rate_limit", "")
        except APIError:
            return False
        with self.db_lock, self._connect() as conn:
            valid = self._delete_token_row(conn, link_token) is not None
        if not valid:
            self._throttle_hit("delete_fail:ip", ip_key)
        return valid

    def delete_confirm(self, link_token: str, ip: str = "") -> bool:
        ip_key = self._ip_hash(ip) if ip else ""
        try:
            self._throttle_check("delete_fail:ip", ip_key, 30, 3600, "platepal_rate_limit", "")
        except APIError:
            return False
        with self.db_lock, self._connect() as conn:
            row = self._delete_token_row(conn, link_token)
            if row:
                user = conn.execute("SELECT * FROM users WHERE id=?", (row["user_id"],)).fetchone()
                if user:
                    media_ids = self._purge_user(conn, user)
                    conn.commit()
                    self._media_delete_all(media_ids)
                    return True
        self._throttle_hit("delete_fail:ip", ip_key)
        return False

    # -- retention ------------------------------------------------------------
    LEDGER_RETENTION_MONTHS = 13
    REPORT_RETENTION_DAYS = 183  # six months

    @staticmethod
    def _month_offset(dt: datetime, months: int) -> str:
        index = dt.year * 12 + (dt.month - 1) - months
        return f"{index // 12:04d}-{index % 12 + 1:02d}"

    def run_retention(self) -> dict[str, int]:
        """Delete expired data. Safe to run at any time and as often as needed."""
        now = self.clock()
        ledger_cutoff = self._month_offset(now, self.LEDGER_RETENTION_MONTHS)
        counts: dict[str, int] = {}
        with self.db_lock, self._connect() as conn:
            def purge(name: str, sql: str, *params: Any) -> None:
                counts[name] = conn.execute(sql, params).rowcount

            purge("ledger", "DELETE FROM usage_ledger WHERE month<?", ledger_cutoff)
            purge("requests", "DELETE FROM requests WHERE month<?", ledger_cutoff)
            purge("spend_daily", "DELETE FROM spend_daily WHERE day<?", ledger_cutoff + "-01")
            purge("reports", "DELETE FROM ai_reports WHERE created_at<?",
                  iso(now - timedelta(days=self.REPORT_RETENTION_DAYS)))
            purge("email_tokens", "DELETE FROM email_tokens WHERE expires_at<?", iso(now))
            purge("password_resets", "DELETE FROM password_resets WHERE expires_at<?", iso(now))
            purge("throttle_events", "DELETE FROM throttle_events WHERE ts<?",
                  now.timestamp() - 2 * 86400)
            counts.update(self.link_retention(conn))
            doomed: list[str] = []
            counts.update(self.social_retention(conn, now, doomed))
            purge("registration_log", "DELETE FROM registration_log WHERE ts<?",
                  iso(now - timedelta(days=7)))
            conn.commit()
        self._media_delete_all(doomed)
        counts.update(self.social_sweep_files(now))
        counts["sessions"] = self.prune_sessions()
        counts.update(self._expire_inactive_accounts(now))
        return counts

    def _expire_inactive_accounts(self, now: datetime) -> dict[str, int]:
        """Notify, then delete accounts unused for ``inactive_days`` (default 24 months)."""
        cutoff = iso(now - timedelta(days=self.inactive_days))
        notice_from = iso(now - timedelta(days=self.inactive_days - self.inactive_notice_days))
        notices, deleted = [], 0
        with self.db_lock, self._connect() as conn:
            if self.mailer.configured:
                notices = conn.execute(
                    "SELECT id, email FROM users WHERE email IS NOT NULL AND inactivity_notice_at IS NULL "
                    "AND COALESCE(last_active_at, created_at)<?", (notice_from,)).fetchall()
        notified = 0
        for row in notices:
            try:
                subject, body = pages.inactivity_mail(self.inactive_notice_days)
                self.mailer.send_mail(row["email"], subject, body)
            except Exception as exc:
                LOG.warning("inactivity notice failed: %s", type(exc).__name__)
                continue
            with self.db_lock, self._connect() as conn:
                conn.execute("UPDATE users SET inactivity_notice_at=? WHERE id=?", (iso(now), row["id"]))
                conn.commit()
            notified += 1
        with self.db_lock, self._connect() as conn:
            due = conn.execute(
                "SELECT * FROM users WHERE COALESCE(last_active_at, created_at)<? AND ("
                "email IS NULL OR ? = 0 OR (inactivity_notice_at IS NOT NULL AND inactivity_notice_at<=?))",
                (cutoff, 1 if self.mailer.configured else 0,
                 iso(now - timedelta(days=self.inactive_notice_days)))).fetchall()
            media_ids: list[str] = []
            for user in due:
                media_ids += self._purge_user(conn, user)
                deleted += 1
            conn.commit()
            self._media_delete_all(media_ids)
        return {"inactive_notified": notified, "inactive_deleted": deleted}

    def start_retention_thread(self, interval_seconds: float = 86400.0) -> threading.Thread:
        def loop() -> None:
            while True:
                try:
                    counts = self.run_retention()
                    LOG.info("retention run: %s", {k: v for k, v in counts.items() if v})
                except Exception as exc:
                    LOG.error("retention run failed: %s", type(exc).__name__)
                time.sleep(interval_seconds)

        thread = threading.Thread(target=loop, name="retention", daemon=True)
        thread.start()
        return thread

    # -- cloud dishes -----------------------------------------------------
    @staticmethod
    def _validate_dish_id(dish_id: Any) -> str:
        value = str(dish_id or "").strip()
        if not DISH_ID_RE.match(value):
            raise APIError(400, "Invalid dish id.", "platepal_invalid_dish_id")
        return value

    def _validate_shared_emails(self, value: Any) -> list[str]:
        if value is None:
            return []
        if not isinstance(value, list) or len(value) > 50:
            raise APIError(400, "shared_with must be a list of up to 50 emails.",
                           "platepal_invalid_share_list")
        result: list[str] = []
        for item in value:
            email = normalize_email(item)
            if email not in result:
                result.append(email)
        return result

    def _dish_record(self, row: sqlite3.Row, shares: list[str], shared: bool = False) -> dict:
        try:
            payload = json.loads(self._decrypt_text(row["payload"], row["owner_id"], row["dish_id"]))
        except Exception:
            LOG.warning("Could not decrypt a stored dish payload")
            payload = {}
        record = {
            "id": row["dish_id"],
            "dish": payload,
            "updated_at": row["updated_at"],
            "shared_with": shares,
            "owner_email": row["owner_email"] if shared else None,
        }
        if shared:
            record["shared_with_me"] = True
        return record

    def _shares_for(self, conn: sqlite3.Connection, owner_id: int, dish_id: str) -> list[str]:
        rows = conn.execute(
            "SELECT recipient_email FROM dish_shares WHERE owner_id=? AND dish_id=? "
            "ORDER BY recipient_email",
            (owner_id, dish_id)).fetchall()
        return [row["recipient_email"] for row in rows]

    def cloud_list_dishes(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        conn = self._connect()
        try:
            own_rows = conn.execute(
                "SELECT d.*, u.email AS owner_email FROM cloud_dishes d "
                "JOIN users u ON u.id = d.owner_id WHERE d.owner_id=? "
                "ORDER BY d.updated_at DESC", (user["id"],)).fetchall()
            own = [self._dish_record(row, self._shares_for(conn, int(user["id"]), row["dish_id"]))
                   for row in own_rows]
            shared_rows = conn.execute(
                "SELECT d.*, u.email AS owner_email FROM dish_shares s "
                "JOIN cloud_dishes d ON d.owner_id=s.owner_id AND d.dish_id=s.dish_id "
                "JOIN users u ON u.id=d.owner_id "
                "WHERE s.recipient_email=? AND d.owner_id<>? "
                "ORDER BY d.updated_at DESC",
                (user["email"], user["id"])).fetchall()
            shared = [self._dish_record(row, [], shared=True) for row in shared_rows]
        finally:
            conn.close()
        return {"account": self._account_data(user), "dishes": own, "shared_with_me": shared}

    def _owned_dish_row(self, conn: sqlite3.Connection, owner_id: int, dish_id: str) -> sqlite3.Row | None:
        return conn.execute(
            "SELECT d.*, u.email AS owner_email FROM cloud_dishes d "
            "JOIN users u ON u.id=d.owner_id WHERE d.owner_id=? AND d.dish_id=?",
            (owner_id, dish_id)).fetchone()

    def cloud_put_dish(self, token: str | None, dish_id: str, body: Any) -> dict:
        user = self._account_for_token(token, touch=True)
        dish_id = self._validate_dish_id(dish_id)
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        dish = body.get("dish")
        if not isinstance(dish, dict):
            raise APIError(400, "dish must be a JSON object.", "platepal_bad_request")
        if _has_sensitive_key(dish):
            raise APIError(400, "Dishes cannot contain API keys or credentials.",
                           "platepal_sensitive_field")
        if "id" in dish and str(dish.get("id")) != dish_id:
            raise APIError(400, "Dish id does not match the URL.", "platepal_invalid_dish_id")
        dish = dict(dish)
        dish["id"] = dish_id
        if not isinstance(dish.get("name"), str) or not dish["name"].strip():
            raise APIError(400, "Dish needs a name.", "platepal_bad_request")
        payload = json.dumps(dish, ensure_ascii=False, separators=(",", ":"))
        if len(payload.encode("utf-8")) > 500_000:
            raise APIError(413, "Dish is too large to save online.", "platepal_dish_too_large")
        encrypted_payload = self._encrypt_text(payload, int(user["id"]), dish_id)
        shared_with = None
        if "shared_with" in body:
            shared_with = self._validate_shared_emails(body.get("shared_with"))
        now = iso(self.clock())
        with self.db_lock, self._connect() as conn:
            conn.execute(
                "INSERT INTO cloud_dishes(owner_id, dish_id, payload, updated_at) "
                "VALUES (?,?,?,?) ON CONFLICT(owner_id, dish_id) DO UPDATE SET "
                "payload=excluded.payload, updated_at=excluded.updated_at",
                (user["id"], dish_id, encrypted_payload, now))
            if shared_with is not None:
                conn.execute("DELETE FROM dish_shares WHERE owner_id=? AND dish_id=?",
                             (user["id"], dish_id))
                for email in shared_with:
                    if email != (user["email"] or ""):
                        conn.execute(
                            "INSERT OR IGNORE INTO dish_shares(owner_id, dish_id, recipient_email, created_at) "
                            "VALUES (?,?,?,?)", (user["id"], dish_id, email, now))
            conn.commit()
            row = self._owned_dish_row(conn, int(user["id"]), dish_id)
            shares = self._shares_for(conn, int(user["id"]), dish_id)
        return self._dish_record(row, shares)

    def cloud_delete_dish(self, token: str | None, dish_id: str) -> dict:
        user = self._account_for_token(token, touch=True)
        dish_id = self._validate_dish_id(dish_id)
        with self.db_lock, self._connect() as conn:
            conn.execute("DELETE FROM cloud_dishes WHERE owner_id=? AND dish_id=?",
                         (user["id"], dish_id))
            conn.commit()
        return {"ok": True}

    def cloud_share_dish(self, token: str | None, dish_id: str, body: Any, share: bool) -> dict:
        user = self._account_for_token(token, touch=True)
        dish_id = self._validate_dish_id(dish_id)
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        email = normalize_email(body.get("email"))
        now = iso(self.clock())
        with self.db_lock, self._connect() as conn:
            row = conn.execute(
                "SELECT 1 FROM cloud_dishes WHERE owner_id=? AND dish_id=?",
                (user["id"], dish_id)).fetchone()
            if not row:
                raise APIError(404, "Save the dish online before sharing it.",
                               "platepal_dish_not_found")
            if share:
                if email == (user["email"] or ""):
                    raise APIError(400, "You cannot share a dish with your own email.",
                                   "platepal_bad_request")
                conn.execute(
                    "INSERT OR IGNORE INTO dish_shares(owner_id, dish_id, recipient_email, created_at) "
                    "VALUES (?,?,?,?)", (user["id"], dish_id, email, now))
            else:
                conn.execute(
                    "DELETE FROM dish_shares WHERE owner_id=? AND dish_id=? AND recipient_email=?",
                    (user["id"], dish_id, email))
            conn.commit()
            shares = self._shares_for(conn, int(user["id"]), dish_id)
        return {"id": dish_id, "shared_with": shares}

    # -- usage ------------------------------------------------------------
    def _month_usage(self, conn: sqlite3.Connection, user_id: int, month: str) -> tuple[float, int]:
        row = conn.execute(
            "SELECT COALESCE(SUM(cost_usd),0) AS cost, "
            "COALESCE(SUM(model != 'ledger'),0) AS count FROM requests "
            "WHERE user_id=? AND month=? AND status IN ('pending','settled')",
            (user_id, month)).fetchone()
        return float(row["cost"]), int(row["count"])

    def _usage_payload(self, user: sqlite3.Row) -> dict:
        now = self.clock()
        month = month_key(now)
        with self.db_lock, self._connect() as conn:
            used, count = self._month_usage(conn, user["id"], month)
        return {
            "month": month,
            "limit_usd": round(self.free_usd, 2),
            "used_usd": round(used, 6),
            "remaining_usd": round(max(0.0, self.free_usd - used), 6),
            "request_count": count,
            "resets_at": next_reset(now),
            "default_model": self.default_model,
            "service_available": bool(self.api_key),
            "free_tier": (user["plan"] or "free") == "free",
            "plan": user["plan"] or "free",
            "upgrade_available": False,
            "email_verified": bool(user["email_verified_at"]),
        }

    def usage(self, token: str | None) -> dict:
        user = self._account_for_token(token, touch=True)
        return self._usage_payload(user)

    def models_payload(self) -> dict:
        data = []
        for model_id in self.allowed_models:
            info = self.models[model_id]
            data.append({
                "id": info.id,
                "object": "model",
                "owned_by": "platepal",
                "name": info.label,
                "tier": info.tier,
                "vision": info.vision,
                "prompt_usd_per_m": round(info.prompt_usd_per_token * 1_000_000, 4),
                "completion_usd_per_m": round(info.completion_usd_per_token * 1_000_000, 4),
            })
        return {"object": "list", "data": data, "default_model": self.default_model}

    # -- request helpers --------------------------------------------------
    def _resolve_model(self, requested: Any) -> str:
        requested = str(requested or "").strip()
        if not requested or requested in ("auto", "platepal-default", self.default_model):
            return self.default_model
        if requested not in self.allowed_models:
            raise APIError(400, f"Model '{requested}' is not available in PlatePal AI. Use your own API key for custom models.",
                           "platepal_model_not_allowed")
        return requested

    @staticmethod
    def _estimate_prompt_tokens(messages: list) -> int:
        chars = 0
        images = 0
        for message in messages:
            if not isinstance(message, dict):
                continue
            content = message.get("content")
            if isinstance(content, str):
                chars += len(content)
            elif isinstance(content, list):
                for part in content:
                    if not isinstance(part, dict):
                        continue
                    if part.get("type") == "text":
                        chars += len(str(part.get("text") or ""))
                    elif part.get("type") == "image_url":
                        images += 1
                        url = (part.get("image_url") or {}).get("url") if isinstance(part.get("image_url"), dict) else ""
                        if isinstance(url, str) and url.startswith("data:"):
                            # a 1024px image is roughly 1-2k tokens; estimate conservatively
                            chars += 4_000
            for tool in message.get("tool_calls") or []:
                chars += len(json.dumps(tool, ensure_ascii=False))
        return max(16, math.ceil(chars / 4) + images * 200)

    def _spend_adjust(self, conn: sqlite3.Connection, day: str, delta: float) -> None:
        if delta == 0:
            return
        conn.execute(
            "INSERT INTO spend_daily(day, usd) VALUES (?,?) "
            "ON CONFLICT(day) DO UPDATE SET usd = MAX(0, usd + excluded.usd)",
            (day, delta))

    def _check_capacity(self, conn: sqlite3.Connection, now: datetime, estimate: float) -> None:
        """Global free-tier circuit breaker, independent of any single account."""
        day = now.astimezone(timezone.utc).strftime("%Y-%m-%d")
        if self.global_daily_usd > 0:
            used = conn.execute("SELECT COALESCE(SUM(usd),0) FROM spend_daily WHERE day=?",
                                (day,)).fetchone()[0]
            if used + estimate > self.global_daily_usd:
                LOG.warning("daily free-tier spend cap reached (%.2f of %.2f USD)", used,
                            self.global_daily_usd)
                raise APIError(503, "PlatePal AI is at capacity for today. Try again tomorrow or use your own API key.",
                               "platepal_capacity", "server_error")
        if self.global_monthly_usd > 0:
            used = conn.execute("SELECT COALESCE(SUM(usd),0) FROM spend_daily WHERE day LIKE ?",
                                (day[:7] + "-%",)).fetchone()[0]
            if used + estimate > self.global_monthly_usd:
                LOG.warning("monthly free-tier spend cap reached (%.2f of %.2f USD)", used,
                            self.global_monthly_usd)
                raise APIError(503, "PlatePal AI is at capacity for this month. Use your own API key or try again next month.",
                               "platepal_capacity", "server_error")

    def _begin_request(self, user_id: int, model: str, payload: dict) -> tuple[int, str]:
        now = self.clock()
        month = month_key(now)
        info = self.prices.ensure(model)
        if not info or (info.prompt_usd_per_token <= 0 and info.completion_usd_per_token <= 0):
            raise APIError(503, "Model pricing is not available right now. Try again in a moment.",
                           "platepal_pricing_unavailable", "server_error")
        max_out = payload.get("max_completion_tokens") or payload.get("max_tokens") or 1024
        try:
            max_out = max(1, min(self.max_output_tokens, int(max_out)))
        except (TypeError, ValueError):
            max_out = self.max_output_tokens
        payload["max_tokens"] = max_out
        payload.pop("max_completion_tokens", None)
        prompt_tokens = self._estimate_prompt_tokens(payload.get("messages") or [])
        estimate = (prompt_tokens * info.prompt_usd_per_token +
                    max_out * info.completion_usd_per_token) * 1.25
        estimate = round(max(estimate, 0.0001), 6)
        public_id = "req_" + secrets.token_urlsafe(12)
        with self.db_lock, self._connect() as conn:
            conn.execute("BEGIN IMMEDIATE")
            used, _ = self._month_usage(conn, user_id, month)
            if used + estimate > self.free_usd + 1e-9:
                conn.rollback()
                raise APIError(
                    402,
                    "Monthly free PlatePal AI usage is used up. Add your own API key in settings or wait for the next month.",
                    "platepal_budget_exhausted",
                    "insufficient_quota",
                )
            try:
                self._check_capacity(conn, now, estimate)
            except APIError:
                conn.rollback()
                raise
            cur = conn.execute(
                "INSERT INTO requests(user_id, month, ts, model, status, cost_usd, public_id) "
                "VALUES (?,?,?,?,?,?,?)",
                (user_id, month, iso(now), model, "pending", estimate, public_id))
            request_id = cur.lastrowid
            self._spend_adjust(conn, iso(now)[:10], estimate)
            conn.commit()
        return int(request_id), public_id

    def _settle_request(self, request_id: int, model: str, prompt_tokens: int,
                        completion_tokens: int, reported_cost: float | None,
                        upstream_id: str = "") -> float:
        if reported_cost is not None and math.isfinite(reported_cost) and reported_cost >= 0:
            cost = float(reported_cost)
        else:
            cost = self.prices.cost(model, prompt_tokens, completion_tokens)
        cost = round(max(0.0, cost), 8)
        with self.db_lock, self._connect() as conn:
            row = conn.execute("SELECT ts, cost_usd, status FROM requests WHERE id=?",
                               (request_id,)).fetchone()
            conn.execute(
                "UPDATE requests SET status='settled', prompt_tokens=?, completion_tokens=?, "
                "cost_usd=?, upstream_id=? WHERE id=?",
                (int(prompt_tokens), int(completion_tokens), cost, upstream_id[:128], request_id))
            if row and row["status"] == "pending":
                self._spend_adjust(conn, str(row["ts"])[:10], cost - float(row["cost_usd"]))
            conn.commit()
        return cost

    def _settle_estimated(self, request_id: int, model: str, prompt_tokens: int,
                          output_chars: int) -> float:
        """Settle a request whose upstream answered but never reported usage."""
        completion_tokens = max(1, math.ceil(output_chars / 4))
        cost = self.prices.cost(model, prompt_tokens, completion_tokens)
        with self.db_lock, self._connect() as conn:
            row = conn.execute("SELECT ts, cost_usd, status FROM requests WHERE id=?",
                               (request_id,)).fetchone()
            if not row or row["status"] != "pending":
                return 0.0
            reservation = float(row["cost_usd"])
            cost = round(min(reservation, max(cost, MIN_RESERVATION_USD)), 8)
            conn.execute(
                "UPDATE requests SET status='settled', prompt_tokens=?, completion_tokens=?, "
                "cost_usd=? WHERE id=?",
                (int(prompt_tokens), completion_tokens, cost, request_id))
            self._spend_adjust(conn, str(row["ts"])[:10], cost - reservation)
            conn.commit()
        return cost

    def _cancel_request(self, request_id: int) -> None:
        with self.db_lock, self._connect() as conn:
            row = conn.execute("SELECT ts, cost_usd FROM requests WHERE id=? AND status='pending'",
                               (request_id,)).fetchone()
            if row:
                conn.execute("DELETE FROM requests WHERE id=?", (request_id,))
                self._spend_adjust(conn, str(row["ts"])[:10], -float(row["cost_usd"]))
            conn.commit()

    def _apply_usage(self, request: dict, model: str, request_id: int,
                     prompt_estimate: int = 16) -> float:
        usage = request.get("usage")
        usage = usage if isinstance(usage, dict) else {}
        prompt_tokens = int(usage.get("prompt_tokens") or usage.get("input_tokens") or 0)
        completion_tokens = int(usage.get("completion_tokens") or usage.get("output_tokens") or 0)
        reported_cost = usage.get("cost")
        try:
            reported_cost = float(reported_cost) if reported_cost is not None else None
        except (TypeError, ValueError):
            reported_cost = None
        if prompt_tokens == 0 and completion_tokens == 0 and reported_cost is None:
            # Never leave a pending reservation behind on an unexpected response.
            chars = 0
            for choice in request.get("choices") or []:
                message = choice.get("message") if isinstance(choice, dict) else None
                if isinstance(message, dict):
                    chars += len(str(message.get("content") or ""))
            return self._settle_estimated(request_id, model, prompt_estimate, chars)
        return self._settle_request(request_id, model, prompt_tokens, completion_tokens,
                                    reported_cost, str(request.get("id") or ""))

    # -- request limits ----------------------------------------------------
    def resolve_client_ip(self, peer: str, forwarded_for: str = "", real_ip: str = "") -> str:
        """Client address for rate limits.

        Forwarding headers are honoured only when the TCP peer is a trusted proxy.
        X-Forwarded-For is read from the right: the first entry that is not a
        trusted proxy is the client; anything left of it is attacker controlled.
        """
        peer_ip = _parse_ip(peer)
        if peer_ip is None or not self._is_trusted_proxy(peer_ip):
            return _bucket_ip(peer_ip) if peer_ip else peer
        if forwarded_for:
            for entry in reversed([e.strip() for e in forwarded_for.split(",")]):
                candidate = _parse_ip(entry)
                if candidate is None:
                    break  # garbage: do not trust anything further left
                if not self._is_trusted_proxy(candidate):
                    return _bucket_ip(candidate)
            else:
                first = _parse_ip(forwarded_for.split(",")[0].strip())
                if first is not None:
                    return _bucket_ip(first)
        elif real_ip:
            candidate = _parse_ip(real_ip.strip())
            if candidate is not None:
                return _bucket_ip(candidate)
        return _bucket_ip(peer_ip)

    def _is_trusted_proxy(self, ip: Any) -> bool:
        return any(ip in network for network in self.trusted_proxies)

    def _take_rate_token(self, scope: str, key: str, capacity: int) -> None:
        """In-memory token bucket: ``capacity`` requests per 10 minutes, smooth refill."""
        if capacity <= 0 or not key:
            return
        now = time.monotonic()
        refill_per_second = capacity / 600.0
        with self._bucket_lock:
            if len(self._buckets) > 20000:
                self._buckets = {k: v for k, v in self._buckets.items() if now - v[1] < 600}
            tokens, last = self._buckets.get((scope, key), (float(capacity), now))
            tokens = min(float(capacity), tokens + (now - last) * refill_per_second)
            if tokens < 1.0:
                self._buckets[(scope, key)] = (tokens, now)
                raise APIError(429, "Too many AI requests. Wait a moment and try again.",
                               "platepal_rate_limit", "rate_limit_error")
            self._buckets[(scope, key)] = (tokens - 1.0, now)

    def _acquire_inflight(self, user_id: int) -> None:
        now = time.monotonic()
        with self._inflight_lock:
            active = [t for t in self._inflight.get(user_id, []) if now - t < 300]
            if len(active) >= self.max_inflight_per_account:
                self._inflight[user_id] = active
                raise APIError(429, "Another AI request is still running. Wait for it to finish.",
                               "platepal_concurrency_limit", "rate_limit_error")
            active.append(now)
            self._inflight[user_id] = active

    def _release_inflight(self, user_id: int) -> None:
        with self._inflight_lock:
            active = self._inflight.get(user_id, [])
            if active:
                active.pop(0)
            if not active:
                self._inflight.pop(user_id, None)

    # -- chat completions -------------------------------------------------
    def check_integrity(self, integrity_token: str | None, user_id: int | None = None,
                        request_hash: str | None = None) -> None:
        try:
            self.integrity.verify(integrity_token, user_id=user_id, request_hash=request_hash)
        except IntegrityError as exc:
            raise APIError(exc.status, exc.message, exc.code, "permission_error") from exc

    def prepare_chat(self, token: str | None, body: Any, ip: str = "",
                     integrity_token: str | None = None, request_hash: str | None = None) -> ChatContext:
        user = self._user_for_token(token)
        if self.require_email_verification and not user["email_verified_at"]:
            raise APIError(403, "Confirm your email address to use PlatePal AI.",
                           "platepal_email_unverified", "permission_error")
        if not self.api_key:
            raise APIError(503,
                           "PlatePal AI is not configured yet. Add your own API key in settings.",
                           "platepal_not_configured", "service_unavailable")
        self.check_integrity(integrity_token, int(user["id"]), request_hash)
        self._take_rate_token("account", str(user["id"]), self.account_requests_per_10min)
        if ip:
            self._take_rate_token("ip", self._ip_hash(ip), self.ip_requests_per_10min)
        self._acquire_inflight(int(user["id"]))
        try:
            model, payload = self._build_payload(body)
            request_id, public_id = self._begin_request(user["id"], model, payload)
        except BaseException:
            self._release_inflight(int(user["id"]))
            raise
        return ChatContext(user, payload, request_id, model, public_id)

    def _build_payload(self, body: Any) -> tuple[str, dict]:
        if not isinstance(body, dict):
            raise APIError(400, "Request body must be a JSON object.", "platepal_bad_request")
        model = self._resolve_model(body.get("model"))
        try:
            payload = guard.build_chat_payload(body, model, self.guard_limits,
                                               self.provider_data_collection)
        except guard.RequestRejected as exc:
            raise APIError(exc.status, exc.message, exc.code) from exc
        if payload.get("stream"):
            payload["stream_options"] = {"include_usage": True}
        return model, payload

    @staticmethod
    def _upstream_error(result: UpstreamResult) -> tuple[int, dict[str, str], bytes]:
        message = "The AI provider rejected the request."
        try:
            parsed = json.loads(result.body.decode("utf-8"))
            message = str(((parsed.get("error") or {}).get("message")) or message)[:500]
        except Exception:
            pass
        status = result.status if 400 <= result.status < 600 else 502
        content = json.dumps({"error": {"message": message, "type": "upstream_error",
                                        "code": f"platepal_upstream_{result.status}"}}).encode()
        return status, {"Content-Type": "application/json; charset=utf-8"}, content

    def chat_completion(self, token: str | None, body: Any, ip: str = "",
                        integrity_token: str | None = None,
                        request_hash: str | None = None) -> tuple[int, dict[str, str], bytes]:
        ctx = self.prepare_chat(token, body, ip, integrity_token, request_hash)
        try:
            return self._run_chat(ctx)
        finally:
            self._release_inflight(int(ctx.user["id"]))

    def _run_chat(self, ctx: ChatContext) -> tuple[int, dict[str, str], bytes]:
        request_id, model, payload = ctx.request_id, ctx.model, ctx.payload
        try:
            result = self.client.chat_completion(payload, stream=False)
        except Exception as exc:
            self._cancel_request(request_id)
            LOG.warning("upstream request failed: %s", type(exc).__name__)
            raise APIError(502, "PlatePal AI could not reach the model provider. Try again.",
                           "platepal_upstream_unreachable", "server_error") from exc
        try:
            data = result.body
            if result.status != 200:
                self._cancel_request(request_id)
                status, headers, content = self._upstream_error(result)
                headers["X-PlatePal-Request-Id"] = ctx.public_id
                return status, headers, content
            prompt_estimate = self._estimate_prompt_tokens(payload.get("messages") or [])
            try:
                parsed = json.loads(data.decode("utf-8"))
            except Exception as exc:
                # upstream answered 200, so the work was done: keep the minimum charge
                self._settle_estimated(request_id, model, prompt_estimate, 0)
                raise APIError(502, "The AI provider returned an unreadable response.",
                               "platepal_bad_upstream", "server_error") from exc
            if not isinstance(parsed, dict):
                self._settle_estimated(request_id, model, prompt_estimate, 0)
                raise APIError(502, "The AI provider returned an unreadable response.",
                               "platepal_bad_upstream", "server_error")
            self._apply_usage(parsed, model, request_id, prompt_estimate)
            headers = {"Content-Type": "application/json; charset=utf-8",
                       "X-PlatePal-Request-Id": ctx.public_id}
            return 200, headers, data
        finally:
            result.close_quietly()

    def chat_completion_stream(self, token: str | None, body: Any, ip: str = "",
                               integrity_token: str | None = None,
                               request_hash: str | None = None):
        ctx = self.prepare_chat(token, body, ip, integrity_token, request_hash)
        user_id = int(ctx.user["id"])
        try:
            result = self.client.chat_completion(ctx.payload, stream=True)
        except Exception as exc:
            self._cancel_request(ctx.request_id)
            self._release_inflight(user_id)
            LOG.warning("upstream stream failed: %s", type(exc).__name__)
            raise APIError(502, "PlatePal AI could not reach the model provider. Try again.",
                           "platepal_upstream_unreachable", "server_error") from exc
        if result.status != 200 or result.stream is None:
            result.close_quietly()
            self._cancel_request(ctx.request_id)
            self._release_inflight(user_id)
            status, headers, content = self._upstream_error(result)
            headers["X-PlatePal-Request-Id"] = ctx.public_id
            return status, headers, content
        stream_body = StreamSettler(
            self, result, ctx.request_id, ctx.model,
            self._estimate_prompt_tokens(ctx.payload.get("messages") or []),
            on_close=lambda: self._release_inflight(user_id))
        return 200, {"Content-Type": "text/event-stream; charset=utf-8", "Cache-Control": "no-cache",
                     "X-PlatePal-Request-Id": ctx.public_id}, stream_body


@dataclass
class ChatContext:
    user: sqlite3.Row
    payload: dict
    request_id: int
    model: str
    public_id: str


def _parse_ip(value: str) -> Any:
    try:
        parsed = ipaddress.ip_address(str(value).strip())
    except ValueError:
        return None
    if isinstance(parsed, ipaddress.IPv6Address) and parsed.ipv4_mapped:
        return parsed.ipv4_mapped
    return parsed


def _bucket_ip(ip: Any) -> str:
    """IPv6 clients rotate addresses inside their /64, so rate limits use the /64."""
    if isinstance(ip, ipaddress.IPv6Address):
        return str(ipaddress.ip_network(f"{ip}/64", strict=False).network_address)
    return str(ip)


def _parse_networks(raw: str) -> list:
    networks = []
    for item in raw.split(","):
        item = item.strip()
        if not item:
            continue
        try:
            networks.append(ipaddress.ip_network(item, strict=False))
        except ValueError as exc:
            raise ConfigError(f"invalid trusted proxy network: {item}") from exc
    return networks


MIN_RESERVATION_USD = 0.0001
LEDGER_MODEL = "ledger"


class StreamSettler:
    """Iterates an upstream SSE stream, tracks usage and always settles the request.

    The upstream already answered 200, so the request is never cancelled: a
    completed stream settles with the reported usage, an aborted or broken one
    settles with the prompt estimate plus the output seen so far (never less
    than the minimum reservation and never more than the original reservation).
    """

    def __init__(self, app: "TrackerAIApp", result: UpstreamResult, request_id: int,
                 model: str, prompt_estimate: int, on_close: Callable[[], None] | None = None):
        self.app = app
        self.result = result
        self.request_id = request_id
        self.model = model
        self.prompt_estimate = prompt_estimate
        self.on_close = on_close
        self.usage: dict = {}
        self.output_chars = 0
        self.buffer = ""
        self.finished = False
        self._iter = iter(result.stream or [])

    def __iter__(self) -> "StreamSettler":
        return self

    def __next__(self) -> bytes:
        if self.finished:
            raise StopIteration
        try:
            chunk = next(self._iter)
        except StopIteration:
            self._finish(completed=True)
            raise
        except Exception:
            self._finish(completed=False)
            raise
        self._consume(chunk)
        return chunk

    def close(self) -> None:
        """Called by the handler when the client went away or the stream ended."""
        if not self.finished:
            self._finish(completed=False)

    def _consume(self, chunk: bytes) -> None:
        try:
            self.buffer += chunk.decode("utf-8", errors="ignore")
            if len(self.buffer) > 1_000_000:
                self.buffer = self.buffer[-100_000:]
            while "\n" in self.buffer:
                line, self.buffer = self.buffer.split("\n", 1)
                line = line.strip()
                if not line.startswith("data:"):
                    continue
                raw = line[5:].strip()
                if raw == "[DONE]":
                    continue
                obj = json.loads(raw)
                if not isinstance(obj, dict):
                    continue
                if isinstance(obj.get("usage"), dict):
                    self.usage = obj["usage"]
                    self.usage.setdefault("id", obj.get("id") or "")
                for choice in obj.get("choices") or []:
                    delta = choice.get("delta") if isinstance(choice, dict) else None
                    if isinstance(delta, dict):
                        self.output_chars += len(str(delta.get("content") or ""))
                        for call in delta.get("tool_calls") or []:
                            fn = call.get("function") if isinstance(call, dict) else None
                            if isinstance(fn, dict):
                                self.output_chars += len(str(fn.get("arguments") or ""))
        except Exception:
            return

    def _finish(self, completed: bool) -> None:
        if self.finished:
            return
        self.finished = True
        try:
            reported = self.usage.get("cost")
            try:
                reported = float(reported) if reported is not None else None
            except (TypeError, ValueError):
                reported = None
            prompt_tokens = _as_int(self.usage.get("prompt_tokens") or self.usage.get("input_tokens"))
            completion_tokens = _as_int(self.usage.get("completion_tokens") or self.usage.get("output_tokens"))
            has_usage = bool(prompt_tokens or completion_tokens or reported is not None)
            if completed and has_usage:
                self.app._settle_request(self.request_id, self.model, prompt_tokens,
                                         completion_tokens, reported, str(self.usage.get("id") or ""))
            else:
                self.app._settle_estimated(self.request_id, self.model, self.prompt_estimate,
                                           self.output_chars)
        except Exception as exc:
            LOG.error("could not settle stream: %s", type(exc).__name__)
        finally:
            self.result.close_quietly()
            if self.on_close:
                try:
                    self.on_close()
                except Exception:
                    pass


def _as_int(value: Any) -> int:
    try:
        return max(0, int(value or 0))
    except (TypeError, ValueError):
        return 0


class Handler(BaseHTTPRequestHandler):
    _body_hash: str | None = None
    server_version = "PlatePal"
    sys_version = ""
    protocol_version = "HTTP/1.1"
    # socket timeout for reads and writes: drops slowloris clients and idle keep-alives
    timeout = 20
    BODY_READ_SECONDS = 30.0

    @property
    def app(self) -> TrackerAIApp:
        return self.server.app  # type: ignore[attr-defined]

    def _log_ip(self) -> str:
        """Pseudonymous client id for logs: a keyed hash prefix, never the address."""
        try:
            return self.app._ip_hash(self._client_ip())[:10]
        except Exception:
            return "unknown"

    def _log_path(self) -> str:
        return urlsplit(self.path).path[:120] if getattr(self, "path", "") else "-"

    def log_request(self, code: Any = "-", size: Any = "-") -> None:
        # method, path (no query string: it can hold tokens) and status only
        LOG.info("ip=%s %s %s -> %s", self._log_ip(), getattr(self, "command", "-"),
                 self._log_path(), code)

    def log_message(self, fmt: str, *args: Any) -> None:
        text = re.sub(r"\?\S*", "?", fmt % args)  # drop query strings from request lines
        LOG.info("ip=%s %s", self._log_ip(), text[:200])

    def version_string(self) -> str:
        return "PlatePal"

    def _security_headers(self, cacheable: bool = False, cache_control: str = "no-store") -> None:
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        self.send_header("Strict-Transport-Security", "max-age=31536000; includeSubDomains")
        if not cacheable:
            self.send_header("Cache-Control", cache_control)
        origin = self.headers.get("Origin", "")
        path = urlsplit(self.path).path
        allowed = bool(origin) and self.app.cors_allows(origin, path)
        if allowed or cacheable:
            # a cached public answer must not be reused for an origin the CORS check treats differently
            self.send_header("Vary", "Origin")
        if allowed:
            self.send_header("Access-Control-Allow-Origin", origin)
            self.send_header("Access-Control-Allow-Headers", "Authorization, Content-Type")
            self.send_header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")

    def _send(self, status: int, headers: dict[str, str], body: bytes) -> None:
        self.send_response(status)
        self.send_header("Content-Length", str(len(body)))
        # only public showcase answers and the owner's private media may be cached;
        # any other Cache-Control stays no-store
        cacheable = headers.get("Cache-Control", "").startswith(("public", "private, max-age="))
        # the preview's answers say so: a shared cache must never keep them
        control = "private, no-store" if headers.get("Cache-Control") == "private, no-store" else "no-store"
        self._security_headers(cacheable=cacheable, cache_control=control)
        for key, value in headers.items():
            if key.lower() == "cache-control" and not cacheable:
                continue
            self.send_header(key, value)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def _log_failure(self, method: str, exc: Exception) -> None:
        # class name only: exception text can carry emails, SQL values or prompts
        LOG.error("ip=%s %s %s failed: %s", self._log_ip(), method, self._log_path(), type(exc).__name__)
        # frames only: the exception text itself may contain personal data
        LOG.debug("frames: %s", " <- ".join(
            f"{Path(f.filename).name}:{f.lineno}" for f in reversed(traceback.extract_tb(exc.__traceback__))))

    def _html(self, status: int, body: bytes) -> None:
        self._send(status, {"Content-Type": "text/html; charset=utf-8",
                            "Content-Security-Policy": pages.CSP}, body)

    def _query(self) -> dict[str, str]:
        parsed = parse_qs(urlsplit(self.path).query, keep_blank_values=True)
        return {key: values[0] for key, values in parsed.items() if values}

    def _lang(self) -> str:
        return pages.pick_language(self.headers.get("Accept-Language"), self._query().get("lang"))

    def _json(self, status: int, payload: Any) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self._send(status, {"Content-Type": "application/json; charset=utf-8"}, body)

    def _json_public(self, status: int, payload: Any, max_age: int = 60) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        cache = ("private, no-store" if getattr(self.app, "showcase_preview", None)
                 else f"public, max-age={int(max_age)}")
        self._send(status, {"Content-Type": "application/json; charset=utf-8",
                            "Cache-Control": cache}, body)

    def _dispatch(self, method: str) -> bool:
        """Run a route-table handler; False when no route matches (old if-chains follow)."""
        found = routes.match(method, urlsplit(self.path).path)
        if found is None:
            return False
        fn, params = found
        fn(self, **params)
        return True

    def _error(self, error: APIError) -> None:
        self._json(error.status, {"error": {
            "message": error.message,
            "type": error.error_type,
            "code": error.code,
        }})

    def _bearer(self) -> str | None:
        value = self.headers.get("Authorization", "")
        if not value.startswith("Bearer "):
            return None
        return value[7:].strip() or None

    def _client_ip(self) -> str:
        return self.app.resolve_client_ip(
            self.client_address[0], self.headers.get("X-Forwarded-For", ""),
            self.headers.get("X-Real-IP", ""))

    def _read_exact(self, length: int) -> bytes:
        """Read the body in chunks under an overall deadline (slow-body protection)."""
        deadline = time.monotonic() + self.BODY_READ_SECONDS
        parts: list[bytes] = []
        remaining = length
        while remaining > 0:
            if time.monotonic() > deadline:
                self.close_connection = True
                raise APIError(408, "Request body took too long.", "platepal_request_timeout")
            try:
                chunk = self.rfile.read(min(65536, remaining))
            except OSError as exc:
                self.close_connection = True
                raise APIError(408, "Request body took too long.", "platepal_request_timeout") from exc
            if not chunk:
                self.close_connection = True
                raise APIError(400, "Request body ended early.", "platepal_bad_request")
            parts.append(chunk)
            remaining -= len(chunk)
        return b"".join(parts)

    def _read_raw(self, limit: int) -> bytes:
        try:
            length = int(self.headers.get("Content-Length", ""))
        except ValueError:
            raise APIError(411, "Content-Length required.", "platepal_length_required")
        if length < 0 or length > limit:
            raise APIError(413, "Request body is too large.", "platepal_body_too_large")
        return self._read_exact(length)

    def _read_json(self) -> Any:
        length_raw = self.headers.get("Content-Length")
        if length_raw is None:
            raise APIError(411, "Content-Length required.", "platepal_length_required")
        try:
            length = int(length_raw)
        except ValueError:
            raise APIError(400, "Invalid Content-Length.", "platepal_bad_request")
        if length < 0 or length > self.app.max_body_bytes:
            raise APIError(413, "Request body is too large.", "platepal_body_too_large")
        raw = self._read_exact(length)
        try:
            self._body_hash = request_hash_for(raw)
            return json.loads(raw.decode("utf-8"))
        except Exception as exc:
            raise APIError(400, "Request body must be valid JSON.", "platepal_bad_request") from exc

    def _with_integrity(self, body: Any) -> tuple[Any, str, str | None, str | None]:
        return body, self._client_ip(), self.headers.get("X-PlatePal-Integrity"), self._body_hash

    def do_OPTIONS(self) -> None:
        self._send(204, {}, b"")

    def do_HEAD(self) -> None:
        self.do_GET()

    def do_GET(self) -> None:
        started = time.monotonic()
        try:
            path = urlsplit(self.path).path
            if self._dispatch("GET"):
                return
            if path == "/healthz":
                payload: dict[str, Any] = {"status": "ok"}
                if self.app.is_admin(self._bearer()):
                    payload.update({
                        "service": "platepal-tracker-ai",
                        "openrouter_configured": bool(self.app.api_key),
                        "default_model": self.app.default_model,
                        "free_monthly_usd": round(self.app.free_usd, 2),
                    })
                self._json(200, payload)
                return
            if path == "/v1/models":
                self.app.prices.refresh()
                self._json(200, self.app.models_payload())
                return
            if path == "/v1/usage":
                self._json(200, self.app.usage(self._bearer()))
                return
            if path == "/v1/auth/me":
                self._json(200, self.app.auth_me(self._bearer()))
                return
            if path == "/v1/dishes":
                self._json(200, self.app.cloud_list_dishes(self._bearer()))
                return
            if path == "/v1/link":
                self._json(200, self.app.link_status(self._bearer()))
                return
            if path == "/v1/link/hint":
                self._json(200, self.app.link_hint(self._query().get("lid", ""), self._client_ip()))
                return
            if path == "/v1/inbox":
                self._json(200, self.app.inbox_list(self._bearer()))
                return
            if path == "/v1/account/export":
                data = self.app.account_export(self._bearer())
                self._send(200, {"Content-Type": "application/json; charset=utf-8",
                                 "Content-Disposition": 'attachment; filename="platepal-export.json"'},
                           json.dumps(data, ensure_ascii=False, indent=2).encode("utf-8"))
                return
            if path == "/v1/auth/delete-confirm":
                token = self._query().get("token", "")
                if self.app.delete_confirm_valid(token, self._client_ip()):
                    self._html(200, pages.render_page(
                        self._lang(), "delete_title", "delete_text",
                        form_action="/v1/auth/delete-confirm", token=token, button_key="delete_button"))
                else:
                    self._html(400, pages.render_page(self._lang(), "delete_failed_title",
                                                      "delete_failed_text"))
                return
            if path == "/v1/auth/verify-email":
                ok = self.app.verify_email_link(self._query().get("token", ""), self._client_ip())
                if ok:
                    self._html(200, pages.render_page(self._lang(), "verified_title", "verified_text"))
                else:
                    self._html(400, pages.render_page(self._lang(), "verify_failed_title",
                                                      "verify_failed_text"))
                return
            raise APIError(404, "Not found.", "platepal_not_found")
        except APIError as error:
            self._error(error)
        except Exception as exc:
            self._log_failure("GET", exc)
            self._error(APIError(500, "Internal server error.", "platepal_internal", "server_error"))
        finally:
            LOG.debug("GET %s %.0fms", self._log_path(), (time.monotonic() - started) * 1000)

    def do_POST(self) -> None:
        try:
            path = urlsplit(self.path).path
            if self._dispatch("POST"):
                return
            if path == "/v1/register":
                self._read_json()
                self._json(200, self.app.register(self._client_ip()))
                return
            if path == "/v1/auth/register":
                self._json(200, self.app.auth_register(*self._with_integrity(self._read_json())))
                return
            if path == "/v1/auth/login":
                self._json(200, self.app.auth_login(*self._with_integrity(self._read_json())))
                return
            if path == "/v1/auth/verify-email/request":
                self._json(200, self.app.auth_request_verification(self._bearer(), self._client_ip()))
                return
            if path == "/v1/auth/verify-email":
                self._json(200, self.app.auth_verify_email(
                    self._bearer(), self._read_json(), self._client_ip()))
                return
            if path == "/v1/ai/report":
                self._json(201, self.app.ai_report(self._bearer(), self._read_json()))
                return
            if path == "/v1/auth/delete-request":
                self._json(202, self.app.auth_delete_request(self._read_json(), self._client_ip()))
                return
            if path == "/v1/auth/delete-confirm":
                form = parse_qs(self._read_raw(4096).decode("utf-8", errors="ignore"))
                token = (form.get("token") or [""])[0]
                if self.app.delete_confirm(token, self._client_ip()):
                    self._html(200, pages.render_page(self._lang(), "deleted_title", "deleted_text"))
                else:
                    self._html(400, pages.render_page(self._lang(), "delete_failed_title",
                                                      "delete_failed_text"))
                return
            if path == "/v1/auth/logout":
                self._json(200, self.app.auth_logout(self._bearer()))
                return
            if path == "/v1/auth/password":
                self._json(200, self.app.auth_change_password(
                    self._bearer(), self._read_json()))
                return
            if path == "/v1/auth/password/forgot":
                self._json(200, self.app.auth_request_password_reset(
                    self._read_json(), self._client_ip()))
                return
            if path == "/v1/auth/password/reset":
                self._json(200, self.app.auth_reset_password(self._read_json(), self._client_ip()))
                return
            if path == "/v1/link/start":
                self._json(200, self.app.link_start(self._bearer(), self._read_json(), self._client_ip()))
                return
            if path == "/v1/link/complete":
                self._json(200, self.app.link_complete(self._read_json(), self._client_ip()))
                return
            if path == "/v1/link/confirm":
                self._json(200, self.app.link_confirm(self._bearer(), self._read_json()))
                return
            if path == "/v1/link/unlink":
                self._json(200, self.app.link_unlink_from_platepal(self._read_json(), self._client_ip()))
                return
            if path == "/v1/inbox/push":
                self._json(200, self.app.inbox_push(self._read_json(), self._client_ip()))
                return
            if path == "/v1/auth/delete":
                self._json(200, self.app.auth_delete_account(
                    self._bearer(), self._read_json()))
                return
            match = re.fullmatch(r"/v1/dishes/([^/]+)/(share|unshare)", path)
            if match:
                dish_id = unquote(match.group(1))
                self._json(200, self.app.cloud_share_dish(
                    self._bearer(), dish_id, self._read_json(),
                    share=match.group(2) == "share"))
                return
            if path == "/v1/chat/completions":
                body = self._read_json()
                stream = isinstance(body, dict) and bool(body.get("stream"))
                if stream:
                    status, headers, payload = self.app.chat_completion_stream(
                        self._bearer(), body, self._client_ip(), self.headers.get("X-PlatePal-Integrity"),
                        self._body_hash)
                    if isinstance(payload, bytes):
                        self._send(status, headers, payload)
                        return
                    self.send_response(status)
                    self.send_header("Content-Type", headers.get("Content-Type", "text/event-stream; charset=utf-8"))
                    self._security_headers()
                    if headers.get("X-PlatePal-Request-Id"):
                        self.send_header("X-PlatePal-Request-Id", headers["X-PlatePal-Request-Id"])
                    self.send_header("X-Accel-Buffering", "no")
                    self.send_header("Connection", "close")
                    self.end_headers()
                    try:
                        for chunk in payload:
                            self.wfile.write(chunk)
                            self.wfile.flush()
                    except OSError:
                        pass
                    finally:
                        payload.close()
                    self.close_connection = True
                    return
                status, headers, data = self.app.chat_completion(
                    self._bearer(), body, self._client_ip(), self.headers.get("X-PlatePal-Integrity"),
                        self._body_hash)
                self._send(status, headers, data)
                return
            raise APIError(404, "Not found.", "platepal_not_found")
        except APIError as error:
            self._error(error)
        except Exception as exc:
            self._log_failure("POST", exc)
            self._error(APIError(500, "Internal server error.", "platepal_internal", "server_error"))

    def do_PUT(self) -> None:
        try:
            path = urlsplit(self.path).path
            if self._dispatch("PUT"):
                return
            match = re.fullmatch(r"/v1/dishes/([^/]+)", path)
            if match:
                dish_id = unquote(match.group(1))
                self._json(200, self.app.cloud_put_dish(
                    self._bearer(), dish_id, self._read_json()))
                return
            raise APIError(404, "Not found.", "platepal_not_found")
        except APIError as error:
            self._error(error)
        except Exception as exc:
            self._log_failure("PUT", exc)
            self._error(APIError(500, "Internal server error.", "platepal_internal", "server_error"))

    def do_DELETE(self) -> None:
        try:
            path = urlsplit(self.path).path
            if self._dispatch("DELETE"):
                return
            match = re.fullmatch(r"/v1/dishes/([^/]+)", path)
            if match:
                dish_id = unquote(match.group(1))
                self._json(200, self.app.cloud_delete_dish(self._bearer(), dish_id))
                return
            if path == "/v1/link":
                self._json(200, self.app.link_unlink(self._bearer()))
                return
            match = re.fullmatch(r"/v1/inbox/([A-Za-z0-9_-]{1,64})", path)
            if match:
                self._json(200, self.app.inbox_delete(self._bearer(), match.group(1)))
                return
            raise APIError(404, "Not found.", "platepal_not_found")
        except APIError as error:
            self._error(error)
        except Exception as exc:
            self._log_failure("DELETE", exc)
            self._error(APIError(500, "Internal server error.", "platepal_internal", "server_error"))


class BoundedThreadingHTTPServer(ThreadingHTTPServer):
    """Thread-per-request server with a hard cap on concurrently handled connections."""

    daemon_threads = True
    request_queue_size = 64

    def __init__(self, server_address, handler_class, max_concurrent: int = 32):
        self._slots = threading.BoundedSemaphore(max_concurrent)
        super().__init__(server_address, handler_class)

    def process_request(self, request, client_address):
        if not self._slots.acquire(blocking=False):
            try:
                request.settimeout(2)
                request.sendall(b"HTTP/1.1 503 Service Unavailable\r\nRetry-After: 5\r\n"
                                b"Content-Length: 0\r\nConnection: close\r\n\r\n")
            except OSError:
                pass
            self.shutdown_request(request)
            return
        try:
            super().process_request(request, client_address)
        except BaseException:
            self._slots.release()
            raise

    def process_request_thread(self, request, client_address):
        try:
            super().process_request_thread(request, client_address)
        finally:
            self._slots.release()


def create_server(host: str, port: int, app: TrackerAIApp) -> ThreadingHTTPServer:
    server = BoundedThreadingHTTPServer((host, port), Handler, app.max_concurrent_requests)
    server.app = app  # type: ignore[attr-defined]
    return server


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--host", default=os.environ.get("PLATEPAL_TRACKER_AI_HOST", "127.0.0.1"))
    parser.add_argument("--port", type=int, default=int(os.environ.get("PLATEPAL_TRACKER_AI_PORT", "8092")))
    parser.add_argument("--env-file", default=os.environ.get("PLATEPAL_TRACKER_AI_ENV_FILE", ""))
    args = parser.parse_args()
    if args.env_file:
        load_dotenv(Path(args.env_file))
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
    app = TrackerAIApp(Path(__file__).resolve().parent)
    server = create_server(args.host, args.port, app)
    app.start_retention_thread()
    if app.social_mode == "showcase":
        app.start_moderation_thread()
    LOG.info("PlatePal Tracker AI listening on http://%s:%d (model=%s, free=$%.2f/month, configured=%s)",
             args.host, args.port, app.default_model, app.free_usd, bool(app.api_key))
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
