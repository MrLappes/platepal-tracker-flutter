"""Image pipeline and media storage for the showcase.

``process_image`` turns an upload into three fresh files (the originals never leave
this function): ``full`` 1280 px WebP, ``card`` 640 px WebP and ``og`` 1200x630 JPEG.
They are decoded and re-encoded from pixels, so no metadata survives: EXIF, GPS,
XMP, comments and ICC profiles are all dropped (a wide-gamut ICC profile is first
used to convert the pixels to sRGB, then discarded).

Files live under ``<data dir>/media/<id[:2]>/``, never under a web root. Until a
post is published only the sealed ``<id>_<variant>.enc`` exists; publication writes
the plain ``<id>_<variant>`` next to it and withdrawal deletes it again.
"""
from __future__ import annotations

import io
import os
import re
import secrets
import sqlite3
import threading
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import guard
import routes
from admin import ADMIN_TOKEN_RE
from integrity import request_hash_for

try:
    from PIL import Image, ImageOps
    PIL_AVAILABLE = True
except ImportError:  # pragma: no cover - depends on the system package
    Image = ImageOps = None  # type: ignore[assignment]
    PIL_AVAILABLE = False

MAX_BODY_BYTES = 3 * 1024 * 1024
MAX_PIXELS = 24_000_000
MIN_SHORT_EDGE = 320
FULL_EDGE, CARD_EDGE = 1280, 640
OG_SIZE = (1200, 630)
VARIANTS = ("full", "card", "og")
CONTENT_TYPES = {"full": "image/webp", "card": "image/webp", "og": "image/jpeg"}
UPLOADS_PER_DAY = 20
MEDIA_ID_RE = re.compile(r"^[A-Za-z0-9_-]{22}$")
_FORMATS = {"image/jpeg": "JPEG", "image/png": "PNG", "image/webp": "WEBP"}
# Decoding a 24 MP image takes about 100 MB; never run more than two at once.
_DECODE_SLOTS = threading.BoundedSemaphore(2)

if PIL_AVAILABLE:
    Image.MAX_IMAGE_PIXELS = MAX_PIXELS  # Pillow's own bomb guard, on top of the explicit check


class ImageRejected(ValueError):
    def __init__(self, code: str):
        super().__init__(code)
        self.code = code


@dataclass(frozen=True)
class ProcessedImage:
    full: bytes
    card: bytes
    og: bytes
    width: int
    height: int
    colour: str
    sha256: str


def _bad() -> ImageRejected:
    return ImageRejected("platepal_bad_image")


def _flatten(image: "Image.Image") -> "Image.Image":
    """RGB pixels in sRGB; transparency goes onto white."""
    profile = image.info.get("icc_profile")
    if profile and image.mode in ("RGB", "RGBA", "L", "CMYK"):
        try:
            from PIL import ImageCms
            source = ImageCms.ImageCmsProfile(io.BytesIO(profile))
            srgb = ImageCms.createProfile("sRGB")
            mode = "RGBA" if image.mode == "RGBA" else "RGB"
            image = ImageCms.profileToProfile(image, source, srgb, outputMode=mode)
        except Exception:  # a broken profile must not reject a good photo
            pass
    if image.mode == "P" and "transparency" in image.info or image.mode in ("RGBA", "LA", "PA"):
        rgba = image.convert("RGBA")
        base = Image.new("RGB", rgba.size, (255, 255, 255))
        base.paste(rgba, mask=rgba.getchannel("A"))
        return base
    return image.convert("RGB")


def _fit(width: int, height: int, edge: int) -> tuple[int, int]:
    """Longest side at most ``edge``, never enlarged; measured on the source size."""
    scale = min(1.0, edge / max(width, height))
    return max(1, round(width * scale)), max(1, round(height * scale))


def _webp(image: "Image.Image") -> bytes:
    out = io.BytesIO()
    image.save(out, format="WEBP", quality=82)
    return out.getvalue()


def process_image(raw: bytes) -> ProcessedImage:
    if len(raw) > MAX_BODY_BYTES:
        raise ImageRejected("platepal_image_too_large")
    mime = guard._sniff_image(raw)  # magic bytes only: headers and file names are never consulted
    if mime not in _FORMATS:
        raise _bad()
    try:
        with _DECODE_SLOTS:
            return _process(raw, mime)
    except ImageRejected:
        raise
    except Exception:  # corrupt, truncated, bomb warning, anything the decoder dislikes
        raise _bad() from None


def _process(raw: bytes, mime: str) -> ProcessedImage:
    import hashlib
    # Pillow raises DecompressionBombError above twice MAX_IMAGE_PIXELS (caught as a refusal by
    # the caller); between one and two times it only warns, so the explicit check below is the guard.
    image = Image.open(io.BytesIO(raw), formats=[_FORMATS[mime]])  # header only
    if image.format != _FORMATS[mime]:
        raise _bad()
    width, height = image.size
    if width * height > MAX_PIXELS:  # before any pixel is decoded
        raise _bad()
    if getattr(image, "n_frames", 1) > 1 or getattr(image, "is_animated", False):
        raise _bad()
    image.load()
    image = ImageOps.exif_transpose(image)  # the pixels end up upright; the tag is gone with them
    width, height = image.size
    if min(width, height) < MIN_SHORT_EDGE:
        raise _bad()
    rgb = _flatten(image)
    full_size = _fit(width, height, FULL_EDGE)
    full = rgb if rgb.size == full_size else rgb.resize(full_size, Image.LANCZOS)
    card_size = _fit(width, height, CARD_EDGE)
    card = full if full.size == card_size else full.resize(card_size, Image.LANCZOS)
    og = ImageOps.fit(full, OG_SIZE, Image.LANCZOS, centering=(0.5, 0.5))
    og_bytes = io.BytesIO()
    og.save(og_bytes, format="JPEG", quality=85)
    r, g, b = full.resize((1, 1), Image.BOX).getpixel((0, 0))
    full_bytes = _webp(full)
    return ProcessedImage(
        full=full_bytes, card=_webp(card), og=og_bytes.getvalue(),
        width=full.size[0], height=full.size[1], colour=f"#{r:02x}{g:02x}{b:02x}",
        sha256=hashlib.sha256(full_bytes).hexdigest())


class MediaMixin:
    def _init_media(self, env: dict[str, Any]) -> None:
        if self.social_mode == "showcase" and not PIL_AVAILABLE:
            raise self.ConfigError("python3-pil is required for the showcase")
        self.media_dir = self.data_dir / "media"
        if self.social_mode == "showcase":
            self.media_dir.mkdir(parents=True, exist_ok=True, mode=0o700)

    # -- files ------------------------------------------------------------------
    def _media_path(self, media_id: str, variant: str, sealed: bool) -> Path:
        if not MEDIA_ID_RE.fullmatch(media_id) or variant not in VARIANTS:
            raise ValueError("bad media reference")
        return self.media_dir / media_id[:2] / (f"{media_id}_{variant}" + (".enc" if sealed else ""))

    @staticmethod
    def _write_file(path: Path, data: bytes) -> None:
        path.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
        temp = path.with_name(path.name + f".{secrets.token_hex(4)}.tmp")
        fd = os.open(temp, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
        try:
            with os.fdopen(fd, "wb") as handle:
                handle.write(data)
            os.replace(temp, path)
        finally:
            temp.unlink(missing_ok=True)

    @staticmethod
    def _media_aad(media_id: str, variant: str) -> str:
        return f"media:{media_id}:{variant}"

    def _media_read_sealed(self, media_id: str, variant: str) -> bytes:
        blob = self._media_path(media_id, variant, True).read_bytes()
        return self._open(blob, self._media_aad(media_id, variant))

    def _media_publish(self, media_id: str) -> None:
        """Write the three plain files that the public serves."""
        for variant in VARIANTS:
            self._write_file(self._media_path(media_id, variant, False),
                             self._media_read_sealed(media_id, variant))

    def _media_unpublish(self, media_id: str) -> None:
        for variant in VARIANTS:
            self._media_path(media_id, variant, False).unlink(missing_ok=True)

    def _media_delete(self, media_id: str) -> None:
        """Delete all six files (the row is the caller's business)."""
        for variant in VARIANTS:
            self._media_path(media_id, variant, False).unlink(missing_ok=True)
            self._media_path(media_id, variant, True).unlink(missing_ok=True)

    # -- upload -----------------------------------------------------------------
    def media_upload(self, token: str | None, raw: bytes) -> dict:
        _user, author = self._require_author(token)
        key = str(author["id"])
        self._throttle_check("media_upload", key, UPLOADS_PER_DAY, 86400,
                             "platepal_showcase_rate_limit",
                             "Too many uploads today. Try again tomorrow.")
        self._throttle_hit("media_upload", key)  # every attempt counts: decoding costs CPU
        try:
            processed = process_image(raw)
        except ImageRejected as error:
            if error.code == "platepal_image_too_large":
                raise self.APIError(413, "The photo is larger than 3 MB.", error.code) from None
            raise self.APIError(400, "Use a JPEG, PNG or WebP photo of at least 320 px "
                                "on the short side, up to 24 megapixels, not animated.",
                                error.code) from None
        media_id = secrets.token_urlsafe(16)  # 22 characters, random: not derived from the content
        written: list[Path] = []
        try:
            for variant in VARIANTS:
                path = self._media_path(media_id, variant, True)
                self._write_file(path, self._seal(getattr(processed, variant),
                                                  self._media_aad(media_id, variant)))
                written.append(path)
            with self.db_lock, self._connect() as conn:
                conn.execute(
                    "INSERT INTO post_media(id, owner_id, post_id, sha256, width, height, bytes, "
                    "colour, encrypted, created_at) VALUES (?,?,NULL,?,?,?,?,?,1,?)",
                    (media_id, author["id"], processed.sha256, processed.width, processed.height,
                     len(processed.full), processed.colour, self._iso(self.clock())))
                conn.commit()
        except Exception:
            for path in written:
                path.unlink(missing_ok=True)
            raise
        return {"id": media_id, "width": processed.width, "height": processed.height}

    # -- serving ----------------------------------------------------------------
    def _media_resolve(self, media_id: str, variant: str,
                       token: str | None) -> tuple[bytes, str, str]:
        """(data, content type, scope) with scope ``public``, ``owner`` or ``admin``."""
        not_found = self.APIError(404, "Not found.", "platepal_not_found")
        if not MEDIA_ID_RE.fullmatch(media_id) or variant not in VARIANTS:
            raise not_found
        with self.db_lock, self._connect() as conn:
            row = conn.execute(
                "SELECT m.owner_id, p.status FROM post_media m "
                "LEFT JOIN posts p ON p.id = m.post_id WHERE m.id=?", (media_id,)).fetchone()
        if row is None:
            raise not_found
        scope = "public" if row["status"] == "published" else self._media_viewer(row["owner_id"], token)
        if scope is None:
            raise not_found
        try:
            if scope == "public":
                try:
                    data = self._media_path(media_id, variant, False).read_bytes()
                except FileNotFoundError:
                    data = self._media_read_sealed(media_id, variant)
            else:
                data = self._media_read_sealed(media_id, variant)
        except OSError:
            raise not_found from None
        return data, CONTENT_TYPES[variant], scope

    def _media_viewer(self, owner_id: int, token: str | None) -> str | None:
        if not token:
            return None
        try:
            if ADMIN_TOKEN_RE.match(token):
                self._admin_for_token(token)
                return "admin"
            user = self._account_for_token(token)
            with self.db_lock, self._connect() as conn:
                author = self._author_for_user(conn, user["id"])
            return "owner" if author is not None and author["id"] == owner_id else None
        except self.APIError:
            return None

    def media_read(self, media_id: str, variant: str, token: str | None) -> tuple[bytes, str, bool]:
        data, content_type, scope = self._media_resolve(media_id, variant, token)
        return data, content_type, scope == "public"


@routes.route("POST", "/v1/social/media")
def media_upload_route(handler) -> None:
    handler.app._require_social("showcase")
    try:
        raw = handler._read_raw(MAX_BODY_BYTES + 1)
    except handler.app.APIError as error:
        if error.code == "platepal_body_too_large":
            raise handler.app.APIError(413, "The photo is larger than 3 MB.",
                                       "platepal_image_too_large") from None
        raise
    handler.app._check_play_integrity(handler._bearer(), handler.headers.get("X-PlatePal-Integrity"),
                                      request_hash_for(raw))
    handler._json(200, handler.app.media_upload(handler._bearer(), raw))


@routes.route("GET", "/v1/media/<media_id>/<variant>")
def media_get_route(handler, media_id: str, variant: str) -> None:
    handler.app._require_social("showcase")
    data, content_type, scope = handler.app._media_resolve(media_id, variant, handler._bearer())
    headers = {"Content-Type": content_type,
               "Content-Security-Policy": "default-src 'none'; sandbox"}
    if scope == "public":
        headers["Cache-Control"] = "public, max-age=3600"
    elif scope == "owner":
        headers["Cache-Control"] = "private, max-age=3600"
    handler._send(200, headers, data)  # an admin answer carries no Cache-Control: no-store
