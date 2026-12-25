"""Food photo estimate for admin accounts: ``POST /v1/food-photo``.

``PLATEPAL_TRACKER_FOOD_PHOTO``: unset (off, the default) or ``admin``; anything else is a configuration error.
``PLATEPAL_TRACKER_FOOD_PHOTO_URL``: the local model service, loopback ``http`` only (default http://127.0.0.1:8093).
``PLATEPAL_TRACKER_FOOD_PHOTO_TIMEOUT``: seconds for the whole call to the service (default 25).

The photo is held in memory only: it is forwarded to the model service and neither stored nor logged,
and neither are the ingredient names of the answer. This module needs only the standard library; the
model itself runs in ``food_model/service.py``. Methods are a mixin of ``TrackerAIApp`` and raise
``self.APIError`` and ``self.ConfigError``.
"""
from __future__ import annotations

import base64
import binascii
import http.client
import ipaddress
import json
import logging
import math
import re
import time
from typing import Any
from urllib.parse import urlsplit

import guard
import routes

LOG = logging.getLogger("platepal-tracker-ai")

MODES = ("off", "admin")
DEFAULT_URL = "http://127.0.0.1:8093"
DEFAULT_TIMEOUT = 25.0
MAX_IMAGE_BYTES = 5 * 1024 * 1024
MIN_TOTAL_GRAMS, MAX_TOTAL_GRAMS = 1.0, 5000.0
MAX_INGREDIENTS = 24
MAX_ANSWER_BYTES = 256 * 1024
MODEL_NAME = "calorie-lens"
LANGUAGES = ("en", "de", "es")
VALUES = ("grams", "kcal", "protein_g", "carb_g", "fat_g")
_ID_RE = re.compile(r"^[a-z0-9_]{1,64}$")


class FoodPhotoError(Exception):
    """The model service failed; ``invalid`` when it refused the photo itself."""

    def __init__(self, reason: str, invalid: bool = False):
        super().__init__(reason)
        self.reason, self.invalid = reason, invalid


def _loopback(host: str) -> bool:
    if host == "localhost":
        return True
    try:
        return ipaddress.ip_address(host).is_loopback
    except ValueError:
        return False


def parse_service_url(value: str) -> tuple[str, int]:
    """(host, port) of a loopback ``http://`` URL without path, credentials or query; else ValueError."""
    parsed = urlsplit(value.strip())
    problem = "PLATEPAL_TRACKER_FOOD_PHOTO_URL must be a loopback http:// URL such as http://127.0.0.1:8093"
    if parsed.scheme != "http" or not parsed.hostname or not _loopback(parsed.hostname):
        raise ValueError(problem)
    if parsed.username or parsed.password or parsed.query or parsed.fragment or parsed.path not in ("", "/"):
        raise ValueError(problem)
    try:
        port = parsed.port or 80
    except ValueError:
        raise ValueError(problem) from None
    return parsed.hostname, port


class FoodPhotoClient:
    """One request to the model service under a deadline for the whole call."""

    def __init__(self, host: str, port: int, timeout: float):
        self.host, self.port, self.timeout = host, port, float(timeout)

    def analyze(self, image: bytes, total_grams: float | None) -> Any:
        deadline = time.monotonic() + self.timeout
        path = "/analyze" + (f"?total_grams={total_grams:g}" if total_grams is not None else "")
        conn = http.client.HTTPConnection(self.host, self.port, timeout=self.timeout)
        try:
            conn.request("POST", path, body=image, headers={
                "Content-Type": "application/octet-stream", "Accept": "application/json"})
            response = conn.getresponse()
            chunks, size = [], 0
            while True:
                remaining = deadline - time.monotonic()
                if remaining <= 0:
                    raise FoodPhotoError("timeout")
                if conn.sock is not None:
                    conn.sock.settimeout(remaining)
                chunk = response.read(65536)
                if not chunk:
                    break
                size += len(chunk)
                if size > MAX_ANSWER_BYTES:
                    raise FoodPhotoError("answer too large")
                chunks.append(chunk)
            status, data = response.status, b"".join(chunks)
        except FoodPhotoError:
            raise
        except (OSError, http.client.HTTPException) as error:
            raise FoodPhotoError(type(error).__name__) from None
        finally:
            conn.close()
        if status == 400:
            raise FoodPhotoError("service refused the photo", invalid=True)
        if status != 200:
            raise FoodPhotoError(f"service answered {status}")
        try:
            return json.loads(data.decode("utf-8"))
        except ValueError:
            raise FoodPhotoError("unreadable answer") from None


def _number(value: Any, high: float | None = None) -> float:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise FoodPhotoError("bad number")
    number = float(value)
    if not math.isfinite(number) or number < 0 or (high is not None and number > high):
        raise FoodPhotoError("bad number")
    return number


def validate_answer(answer: Any) -> dict:
    """The model service's answer rebuilt from known fields only; FoodPhotoError for anything else."""
    if not isinstance(answer, dict) or answer.get("model") != MODEL_NAME or not isinstance(
            answer.get("recognized"), bool):
        raise FoodPhotoError("unknown shape")
    rows, totals = answer.get("ingredients"), answer.get("totals")
    if not isinstance(rows, list) or len(rows) > MAX_INGREDIENTS or not isinstance(totals, dict):
        raise FoodPhotoError("unknown shape")
    if answer["recognized"] != bool(rows):
        raise FoodPhotoError("recognized does not match the list")
    cleaned = []
    for row in rows:
        if not isinstance(row, dict) or not isinstance(row.get("id"), str) or not _ID_RE.match(row["id"]):
            raise FoodPhotoError("bad ingredient")
        names = row.get("name")
        if not isinstance(names, dict):
            raise FoodPhotoError("bad ingredient")
        name = {}
        for lang in LANGUAGES:
            text = names.get(lang)
            if not isinstance(text, str) or not text.strip() or len(text) > 80 or not text.isprintable():
                raise FoodPhotoError("bad ingredient name")
            name[lang] = text.strip()
        item = {"id": row["id"], "name": name}
        for key in VALUES:
            item[key] = _number(row.get(key), 100000)
        item["confidence"] = _number(row.get("confidence"), 1)
        cleaned.append(item)
    summed = {key: round(sum(item[key] for item in cleaned), 1) for key in VALUES}
    result_totals = {}
    for key in VALUES:
        given = _number(totals.get(key), 1000000)
        if abs(given - summed[key]) > max(1.0, 0.02 * summed[key]):
            raise FoodPhotoError("totals do not match the list")
        result_totals[key] = summed[key]
    return {"model": MODEL_NAME, "recognized": answer["recognized"], "ingredients": cleaned,
            "totals": result_totals}


def decode_photo(value: Any) -> bytes:
    """The bytes of a JPEG, PNG or WebP data URL of at most 5 MB; ValueError with a short reason otherwise."""
    if not isinstance(value, str) or not value.startswith("data:image/"):
        raise ValueError("image must be an inline image")
    header, sep, encoded = value.partition(",")
    if not sep or not header.endswith(";base64"):
        raise ValueError("image must be a base64 data URL")
    encoded = encoded.strip()
    if len(encoded) * 3 // 4 > MAX_IMAGE_BYTES + 3:  # before decoding: 4 base64 characters carry 3 bytes
        raise ValueError("image is larger than 5 MB")
    try:
        data = base64.b64decode(encoded, validate=True)
    except (binascii.Error, ValueError):
        raise ValueError("image is not valid base64") from None
    if not data or len(data) > MAX_IMAGE_BYTES:
        raise ValueError("image is empty or larger than 5 MB")
    if guard._sniff_image(data) not in guard.ALLOWED_IMAGE_MIMES:  # magic bytes only, never the label
        raise ValueError("only JPEG, PNG and WebP images are supported")
    return data


class FoodPhotoMixin:
    food_photo_mode: str = "off"
    food_photo_client: Any = None

    def _init_food_photo(self, env: Any) -> None:
        mode = str(env.get("PLATEPAL_TRACKER_FOOD_PHOTO", "") or "").strip().lower() or "off"
        if mode not in MODES:
            raise self.ConfigError("PLATEPAL_TRACKER_FOOD_PHOTO must be unset or admin")
        self.food_photo_mode = mode
        self.food_photo_client = None
        if mode == "off":
            return
        try:
            timeout = float(str(env.get("PLATEPAL_TRACKER_FOOD_PHOTO_TIMEOUT", "") or DEFAULT_TIMEOUT))
        except ValueError:
            raise self.ConfigError("PLATEPAL_TRACKER_FOOD_PHOTO_TIMEOUT must be a number") from None
        if not math.isfinite(timeout) or not 0 < timeout <= 120:
            raise self.ConfigError("PLATEPAL_TRACKER_FOOD_PHOTO_TIMEOUT must be above 0 and at most 120")
        try:
            host, port = parse_service_url(str(env.get("PLATEPAL_TRACKER_FOOD_PHOTO_URL", "") or DEFAULT_URL))
        except ValueError as error:
            raise self.ConfigError(str(error)) from None
        self.food_photo_client = FoodPhotoClient(host, port, timeout)

    def _food_photo_permitted(self, user: Any) -> bool:
        """True when this account may use the food photo model (switched on, admin, e-mail confirmed if required)."""
        if self.food_photo_mode != "admin":
            return False
        if self.require_email_verification and not user["email_verified_at"]:
            return False
        with self.db_lock, self._connect() as conn:
            return self._is_admin_user(conn, user["id"])

    def food_photo(self, token: str | None, body: Any, ip: str = "", integrity_token: str | None = None,
                   request_hash: str | None = None) -> dict:
        # the same checks as prepare_chat, in the same order
        user = self._user_for_token(token)
        if self.require_email_verification and not user["email_verified_at"]:
            raise self.APIError(403, "Confirm your email address to use PlatePal AI.",
                                "platepal_email_unverified", "permission_error")
        self.check_integrity(integrity_token, int(user["id"]), request_hash)
        self._take_rate_token("account", str(user["id"]), self.account_requests_per_10min)
        if ip:
            self._take_rate_token("ip", self._ip_hash(ip), self.ip_requests_per_10min)
        self._acquire_inflight(int(user["id"]))
        try:
            if not self._food_photo_permitted(user):  # before the photo is decoded or forwarded
                raise self.APIError(403, "The food photo model is not available for this account.",
                                    "platepal_food_photo_off", "permission_error")
            image, total_grams = self._food_photo_request(body)
            try:
                answer = self.food_photo_client.analyze(image, total_grams)
                return validate_answer(answer)
            except FoodPhotoError as error:
                # the reason is a fixed phrase or an exception class name: no photo, no names
                LOG.warning("food photo service failed: %s", error.reason)
                if error.invalid:
                    raise self.APIError(400, "The photo could not be read.",
                                        "platepal_food_photo_invalid") from None
                raise self.APIError(503, "The food photo model is not available right now.",
                                    "platepal_food_photo_unavailable", "service_unavailable") from None
        finally:
            self._release_inflight(int(user["id"]))

    def _food_photo_request(self, body: Any) -> tuple[bytes, float | None]:
        def invalid(message: str) -> Exception:
            return self.APIError(400, message, "platepal_food_photo_invalid")
        if not isinstance(body, dict):
            raise invalid("Request body must be a JSON object.")
        try:
            image = decode_photo(body.get("image"))
        except ValueError as error:
            raise invalid(f"Photo rejected: {error}.") from None
        total = body.get("total_grams")
        if total is None:
            return image, None
        if (isinstance(total, bool) or not isinstance(total, (int, float)) or not math.isfinite(total)
                or not MIN_TOTAL_GRAMS <= total <= MAX_TOTAL_GRAMS):
            raise invalid("total_grams must be a number from 1 to 5000.")
        return image, float(total)


@routes.route("POST", "/v1/food-photo")
def food_photo_route(handler) -> None:
    body = handler._read_json()
    handler._json(200, handler.app.food_photo(
        handler._bearer(), body, handler._client_ip(), handler.headers.get("X-PlatePal-Integrity"),
        handler._body_hash))
