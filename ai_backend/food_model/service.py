"""Local food photo model service: ``POST /analyze`` and ``GET /healthz`` on 127.0.0.1 only.

Runs the calorie-lens model (MIT licence, DINOv2 backbone) on the CPU, offline, one photo at a time.
The model code and weights are not part of this repository: ``FOOD_MODEL_DIR`` must hold
``code/model.py`` and ``weights/`` (``model.safetensors``, ``config.json``), and their SHA-256 sums must
match the constants below before anything is imported.

Environment:
  FOOD_MODEL_DIR       directory with code/ and weights/ (required)
  FOOD_MODEL_THREADS   torch threads (default 2)
  FOOD_MODEL_QUEUE     photos allowed to wait while one is analysed (default 2); more get 503
  FOOD_MODEL_PORT      port on 127.0.0.1 (default 8093)

The photo is held in memory only. Nothing about a photo or its result is logged.
"""
from __future__ import annotations

import hashlib
import io
import json
import logging
import math
import os
import re
import sys
import threading
import time
import types
import warnings
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any, Callable
from urllib.parse import parse_qs, urlsplit

LOG = logging.getLogger("platepal-food-model")

HOST = "127.0.0.1"
DEFAULT_PORT = 8093
MODEL_NAME = "calorie-lens"
MAX_PIXELS = 40_000_000
MAX_IMAGE_BYTES = 5 * 1024 * 1024
MIN_TOTAL_GRAMS, MAX_TOTAL_GRAMS = 1.0, 5000.0
NAMES_PATH = Path(__file__).resolve().parent / "names.json"
READ_SECONDS = 15
MIN_OTHER_GRAMS = 1.0
OTHER = {"id": "other", "en": "other (not identified)", "de": "Sonstiges (nicht erkannt)", "es": "otros (no identificados)"}

# calorie-lens from huggingface.co/shalev396/calorie-lens (MIT). Checked before anything is imported.
EXPECTED_SHA256 = {
    "code/model.py": "ffb1b4667889be9d89a2517351826012669b672207a3f45da97c7d875d77ece6",
    "weights/model.safetensors": "302f495630509a45d3437d56fdf234e0d1ecc80251cf75b71a6e73e69c05cb38",
    "weights/config.json": "a4bf17a7b78f3a0020839ac2e848a697bb8e2b98d82442e60ac8b9ac983352ce",
}


class Refused(Exception):
    """The photo cannot be analysed (the caller sent something unusable): answered with 400."""


class ModelFilesError(RuntimeError):
    pass


def slug(name: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")


def sha256_of(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def read_verified(model_dir: Path, expected: dict[str, str] | None = None) -> dict[str, bytes]:
    """Every expected file read once and compared with its SHA-256 sum; ModelFilesError on any difference."""
    out: dict[str, bytes] = {}
    for relative, digest in (EXPECTED_SHA256 if expected is None else expected).items():
        try:
            data = (model_dir / relative).read_bytes()
        except OSError:
            raise ModelFilesError(f"missing model file: {relative}") from None
        if sha256_of(data) != digest:
            raise ModelFilesError(f"unexpected content of {relative}")
        out[relative] = data
    return out


def load_names(path: Path = NAMES_PATH) -> dict[str, dict[str, str]]:
    """{model ingredient name: {id, en, de, es}} from names.json."""
    rows = json.loads(path.read_text(encoding="utf-8"))
    return {row["model"]: {"id": key, **{lang: row[lang] for lang in ("en", "de", "es")}}
            for key, row in rows.items()}


# -- the photo --------------------------------------------------------------------------------
def sniff(data: bytes) -> str | None:
    if data.startswith(b"\xff\xd8\xff"):
        return "JPEG"
    if data.startswith(b"\x89PNG\r\n\x1a\n"):
        return "PNG"
    if len(data) > 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return "WEBP"
    return None


def prepare_image(raw: bytes):
    """Photo bytes -> upright RGB PIL image. The pixel count is read from the header before any decode."""
    from PIL import Image, ImageOps  # imported here: the HTTP layer and its tests need no Pillow

    kind = sniff(raw)
    if kind is None:
        raise Refused("only JPEG, PNG and WebP photos are supported")
    try:
        with warnings.catch_warnings():  # the size is checked below; Pillow's own warning is noise
            warnings.simplefilter("ignore", Image.DecompressionBombWarning)
            image = Image.open(io.BytesIO(raw), formats=[kind])
        with image:
            width, height = image.size
            if width < 1 or height < 1 or width * height > MAX_PIXELS:
                raise Refused("photo has too many pixels")
            image.load()
            upright = ImageOps.exif_transpose(image)  # the phone's rotation, applied
            return upright.convert("RGB")
    except Refused:
        raise
    except Exception:  # Pillow raises many kinds for broken files; none of them is worth passing on
        raise Refused("photo could not be decoded") from None


# -- the model --------------------------------------------------------------------------------
class Engine:
    """Loads the verified model once; ``analyze`` answers in the contract's shape."""

    def __init__(self, model_dir: Path, threads: int = 2, expected: dict[str, str] | None = None):
        self.model_dir = Path(model_dir)
        self.threads = threads
        self.expected = expected
        self.names: dict[str, dict[str, str]] = {}
        self.predictor: Any = None

    def load(self) -> None:
        os.environ["HF_HUB_OFFLINE"] = "1"  # nothing is downloaded, ever
        os.environ["TRANSFORMERS_OFFLINE"] = "1"
        files = read_verified(self.model_dir, self.expected)
        import torch  # only the service process imports torch

        from PIL import Image

        Image.MAX_IMAGE_PIXELS = MAX_PIXELS  # in this process only: Pillow itself stops at twice this
        torch.set_num_threads(self.threads)
        torch.set_num_interop_threads(1)
        module = types.ModuleType("model")
        module.__file__ = str(self.model_dir / "code" / "model.py")
        sys.modules["model"] = module
        # the code that was hashed is the code that runs
        exec(compile(files["code/model.py"], module.__file__, "exec"), module.__dict__)
        self.predictor = module.load(str(self.model_dir / "weights"), device="cpu")
        self.names = load_names()
        known = list(self.predictor.model.ingredients)
        missing = [name for name in known if name not in self.names]
        if missing or len(self.names) != len(known):
            raise ModelFilesError("names.json does not match the ingredients of the model")
        if len({slug(name) for name in known}) != len(known) or any(
                self.names[name]["id"] != slug(name) for name in known):
            raise ModelFilesError("names.json ids do not match the ingredients of the model")

    def analyze(self, raw: bytes, total_grams: float | None) -> dict:
        image = prepare_image(raw)
        result = self.predictor.predict(image, total_grams=total_grams)  # default top_k and confidence rules
        return shape_answer(result, self.names)


def shape_answer(result: dict, names: dict[str, dict[str, str]]) -> dict:
    """predict() output -> the contract. Food the model weighed but could not name is one more row, ``other``:
    without it the calories of the weighed test dishes came out clearly too low. It never counts as recognised."""
    listed = [(names[row["name"]], row) for row in result["ingredients"]]
    recognized = bool(listed)
    other = result.get("other") or {}
    if recognized and float(other.get("grams", 0)) >= MIN_OTHER_GRAMS:
        listed.append((OTHER, {**other, "confidence": 0.0}))
    rows = []
    for name, row in listed:
        rows.append({
            "id": name["id"], "name": {lang: name[lang] for lang in ("en", "de", "es")},
            "grams": round(float(row["grams"]), 1), "kcal": round(float(row["kcal"]), 1),
            "protein_g": round(float(row["protein_g"]), 1), "carb_g": round(float(row["carb_g"]), 1),
            "fat_g": round(float(row["fat_g"]), 1), "confidence": round(float(row["confidence"]), 3)})
    totals = {key: round(sum(row[key] for row in rows), 1)
              for key in ("grams", "kcal", "protein_g", "carb_g", "fat_g")}
    return {"model": MODEL_NAME, "recognized": recognized, "ingredients": rows, "totals": totals}


# -- HTTP -------------------------------------------------------------------------------------
class Gate:
    """One photo at a time; at most ``queue`` more may wait, the rest are turned away at once."""

    def __init__(self, queue: int):
        self._places = threading.BoundedSemaphore(1 + max(0, queue))
        self._run = threading.Lock()

    def enter(self) -> bool:
        return self._places.acquire(blocking=False)

    def leave(self) -> None:
        self._places.release()

    @property
    def run(self) -> threading.Lock:
        return self._run


class Handler(BaseHTTPRequestHandler):
    server_version = "platepal-food-model"
    sys_version = ""
    protocol_version = "HTTP/1.1"
    timeout = READ_SECONDS

    def log_message(self, fmt: str, *args: Any) -> None:
        pass  # request lines carry the query; nothing about a photo is logged

    def _json(self, status: int, payload: Any) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        if status >= 400:
            self.send_header("Connection", "close")
            self.close_connection = True
        self.end_headers()
        self.wfile.write(body)

    def _error(self, status: int, code: str) -> None:
        self._json(status, {"error": code})

    def do_GET(self) -> None:
        if urlsplit(self.path).path == "/healthz":
            self._json(200, {"status": "ok", "model": MODEL_NAME})
        else:
            self._error(404, "not_found")

    def do_POST(self) -> None:
        parts = urlsplit(self.path)
        if parts.path != "/analyze":
            return self._error(404, "not_found")
        total = None
        raw_total = parse_qs(parts.query).get("total_grams")
        if raw_total:
            try:
                total = float(raw_total[0])
            except ValueError:
                return self._error(400, "invalid_total_grams")
            if not math.isfinite(total) or not MIN_TOTAL_GRAMS <= total <= MAX_TOTAL_GRAMS:
                return self._error(400, "invalid_total_grams")
        gate: Gate = self.server.gate
        if not gate.enter():  # before the body is read: a full queue costs nothing
            return self._error(503, "busy")
        try:
            try:
                length = int(self.headers.get("Content-Length", ""))
            except ValueError:
                return self._error(411, "length_required")
            if length < 1 or length > MAX_IMAGE_BYTES:
                return self._error(400, "invalid_image")
            raw = self._read(length)
            if raw is None:
                return self._error(400, "invalid_image")
            started = time.monotonic()
            try:
                with gate.run:
                    answer = self.server.analyze(raw, total)
            except Refused:
                return self._error(400, "invalid_image")
            except Exception as error:
                LOG.error("analysis failed: %s", type(error).__name__)  # class name only
                return self._error(500, "analysis_failed")
            LOG.info("analysed one photo in %.1fs, %d ingredients", time.monotonic() - started,
                     len(answer["ingredients"]))
            self._json(200, answer)
        finally:
            gate.leave()

    def _read(self, length: int) -> bytes | None:
        parts, left = [], length
        deadline = time.monotonic() + READ_SECONDS
        try:
            while left > 0:
                if time.monotonic() > deadline:
                    return None
                chunk = self.rfile.read(min(65536, left))
                if not chunk:
                    return None
                parts.append(chunk)
                left -= len(chunk)
        except OSError:
            return None
        return b"".join(parts)

    def do_PUT(self) -> None:
        self._error(405, "method_not_allowed")

    do_DELETE = do_PATCH = do_PUT


class Server(ThreadingHTTPServer):
    daemon_threads = True
    request_queue_size = 8

    def __init__(self, address: tuple[str, int], analyze: Callable[[bytes, float | None], dict], queue: int = 2):
        if address[0] != HOST:
            raise ValueError(f"the model service binds {HOST} only")
        super().__init__(address, Handler)
        self.analyze = analyze
        self.gate = Gate(queue)


def main() -> int:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
    directory = os.environ.get("FOOD_MODEL_DIR", "").strip()
    if not directory:
        LOG.error("FOOD_MODEL_DIR is not set")
        return 2
    try:
        threads = max(1, int(os.environ.get("FOOD_MODEL_THREADS", "2")))
        queue = max(0, int(os.environ.get("FOOD_MODEL_QUEUE", "2")))
        port = int(os.environ.get("FOOD_MODEL_PORT", str(DEFAULT_PORT)))
    except ValueError:
        LOG.error("FOOD_MODEL_THREADS, FOOD_MODEL_QUEUE and FOOD_MODEL_PORT must be whole numbers")
        return 2
    engine = Engine(Path(directory), threads)
    try:
        engine.load()
    except ModelFilesError as error:
        LOG.error("%s", error)
        return 3
    server = Server((HOST, port), engine.analyze, queue)
    LOG.info("food photo model listening on http://%s:%d (threads=%d, queue=%d)", HOST, port, threads, queue)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
