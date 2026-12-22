import io
import json
import os
import struct
import threading
import unittest
import zlib
from datetime import timedelta
from pathlib import Path
from unittest import mock

import media
from base import ShowcaseTestCase, jpeg, make_app
from PIL import Image


def size(data):
    return Image.open(io.BytesIO(data)).size


def fmt(data):
    return Image.open(io.BytesIO(data)).format


def png(width, height):
    out = io.BytesIO()
    Image.new("L", (width, height)).save(out, format="PNG", optimize=True)
    return out.getvalue()


def png_header_claiming(width, height):
    """Only the signature and a correct IHDR: the claimed size must be refused before any decode."""
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 0, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IEND", b"")


def animated_webp():
    out = io.BytesIO()
    frames = [Image.new("RGB", (400, 400), c) for c in ("red", "blue")]
    frames[0].save(out, format="WEBP", save_all=True, append_images=frames[1:], duration=100)
    return out.getvalue()


def animated_gif():
    out = io.BytesIO()
    frames = [Image.new("P", (400, 400), c) for c in (0, 1)]
    frames[0].save(out, format="GIF", save_all=True, append_images=frames[1:])
    return out.getvalue()


class ProcessImageTests(unittest.TestCase):
    def test_variants(self):
        out = media.process_image(jpeg(3000, 2000))
        self.assertEqual(size(out.full), (1280, 853))
        self.assertEqual(fmt(out.full), "WEBP")
        self.assertEqual(size(out.card), (640, 427))
        self.assertEqual(fmt(out.card), "WEBP")
        self.assertEqual(size(out.og), (1200, 630))
        self.assertEqual(fmt(out.og), "JPEG")
        self.assertEqual((out.width, out.height), (1280, 853))
        self.assertRegex(out.colour, r"^#[0-9a-f]{6}$")
        import hashlib
        self.assertEqual(out.sha256, hashlib.sha256(out.full).hexdigest())

    def test_small_images_are_not_upscaled(self):
        out = media.process_image(jpeg(800, 600))
        self.assertEqual(size(out.full), (800, 600))
        self.assertEqual(size(out.card), (640, 480))
        small = media.process_image(jpeg(500, 400))
        self.assertEqual(size(small.card), (500, 400))
        self.assertEqual(size(small.og), (1200, 630))

    def test_metadata_is_gone(self):
        source = jpeg(800, 600, exif=True)
        probe = Image.open(io.BytesIO(source))
        self.assertTrue(probe.getexif() and probe.info.get("icc_profile") and probe.info.get("comment"),
                        "fixture must carry metadata")
        out = media.process_image(source)
        for data in (out.full, out.card, out.og):
            image = Image.open(io.BytesIO(data))
            self.assertFalse(image.getexif())
            self.assertNotIn("icc_profile", image.info)
            self.assertNotIn("comment", image.info)
            self.assertNotIn("xmp", image.info)
            for needle in (b"SecretCam", b"secret-comment", b"secret-xmp", b"GPS", b"Exif", b"XMP"):
                self.assertNotIn(needle, data)

    def test_sideways_photo_comes_back_upright(self):
        out = media.process_image(jpeg(800, 600, orientation=6))
        self.assertEqual((out.width, out.height), (600, 800))
        self.assertEqual(size(out.full), (600, 800))
        self.assertEqual(size(out.card), (480, 640))
        for data in (out.full, out.card, out.og):
            self.assertFalse(Image.open(io.BytesIO(data)).getexif())

    def test_transparent_png_goes_onto_white(self):
        out = io.BytesIO()
        Image.new("RGBA", (400, 400), (0, 0, 0, 0)).save(out, format="PNG")
        result = media.process_image(out.getvalue())
        self.assertEqual(Image.open(io.BytesIO(result.full)).convert("RGB").getpixel((10, 10)), (255, 255, 255))

    def test_refusals(self):
        cases = {
            "too large": (b"x" * (3 * 1024 * 1024 + 1), "platepal_image_too_large"),
            "svg": (b"<svg/>", "platepal_bad_image"),
            "short edge": (jpeg(319, 600), "platepal_bad_image"),
            "animated webp": (animated_webp(), "platepal_bad_image"),
            "animated gif": (animated_gif(), "platepal_bad_image"),
            "claimed 64 MP": (png_header_claiming(8000, 8000), "platepal_bad_image"),
            "real 64 MP png": (png(8000, 8000), "platepal_bad_image"),
            "truncated": (jpeg(800, 600)[:200], "platepal_bad_image"),
            "empty": (b"", "platepal_bad_image"),
            "text": (b"hello world, not an image", "platepal_bad_image"),
        }
        for name, (raw, code) in cases.items():
            with self.subTest(name), self.assertRaises(media.ImageRejected) as caught:
                media.process_image(raw)
            self.assertEqual(caught.exception.code, code)

    def test_pillow_bomb_error_is_a_refusal(self):
        raw = png_header_claiming(10000, 10000)  # 100 MP: Pillow itself raises, not just warns
        with self.assertRaises(Image.DecompressionBombError):
            Image.open(io.BytesIO(raw))
        with self.assertRaises(media.ImageRejected) as caught:
            media.process_image(raw)
        self.assertEqual(caught.exception.code, "platepal_bad_image")
        self.assertEqual(Image.MAX_IMAGE_PIXELS, 24_000_000)

    def test_warning_filters_are_untouched_by_concurrent_decodes(self):
        import warnings
        before = list(warnings.filters)
        raw, errors = jpeg(800, 600), []

        def work():
            try:
                for _ in range(5):
                    media.process_image(raw)
            except Exception as error:  # pragma: no cover
                errors.append(error)
        threads = [threading.Thread(target=work) for _ in range(4)]
        for t in threads:
            t.start()
        for t in threads:
            t.join()
        self.assertEqual(errors, [])
        self.assertEqual(warnings.filters, before)

    def test_pixel_cap_is_checked_before_decoding(self):
        with mock.patch.object(Image.Image, "load", side_effect=AssertionError("decoded")):
            with self.assertRaises(media.ImageRejected):
                media.process_image(png_header_claiming(8000, 8000))

    def test_exactly_24_megapixels_is_accepted_and_one_more_is_not(self):
        # 6000 x 4000 = 24,000,000 passes the cap; 6001 x 4000 does not
        media.process_image(png(6000, 4000))
        with self.assertRaises(media.ImageRejected):
            media.process_image(png(6001, 4000))


class MediaEndpointTests(ShowcaseTestCase):
    def setUp(self):
        super().setUp()
        self.owner = self.register_account("owner@example.com")
        self.verify("owner@example.com")
        self.join_open(self.owner, "owner", "Owner")

    def join_open(self, token, handle, name):
        """Join as an ordinary author (the switch is on ``admin`` during the test)."""
        self.app.showcase_submissions = "all"
        try:
            self.join(token, handle, name)
        finally:
            self.app.showcase_submissions = "admin"

    def media_dir(self):
        return Path(self.tmp.name) / "media"

    def test_upload_needs_a_profile(self):
        other = self.register_account("plain@example.com")
        status, _h, body = self.raw("POST", "/v1/social/media", data=jpeg(),
                                    headers={"Content-Type": "image/jpeg"}, token=other)
        self.assertEqual(status, 403, body)
        self.assertEqual(json.loads(body)["error"]["code"], "platepal_profile_required")

    def test_upload_needs_a_bearer(self):
        status, _h, _b = self.raw("POST", "/v1/social/media", data=jpeg())
        self.assertEqual(status, 401)

    def test_upload_answers_id_and_size(self):
        status, headers, body = self.raw("POST", "/v1/social/media", data=jpeg(3000, 2000), token=self.owner)
        self.assertEqual(status, 200, body)
        answer = json.loads(body)
        self.assertRegex(answer["id"], r"^[A-Za-z0-9_-]{22}$")
        self.assertEqual((answer["width"], answer["height"]), (1280, 853))
        self.assertEqual(headers["Cache-Control"], "no-store")
        self.assertEqual(self.count("post_media", f"id='{answer['id']}' AND post_id IS NULL AND encrypted=1"), 1)

    def test_ids_are_random_not_derived_from_content(self):
        raw = jpeg()
        self.assertNotEqual(self.upload_image(self.owner, raw), self.upload_image(self.owner, raw))

    def test_content_type_header_is_ignored(self):
        out = io.BytesIO()
        Image.new("RGB", (400, 400), "green").save(out, format="PNG")
        status, _h, body = self.raw("POST", "/v1/social/media", data=out.getvalue(),
                                    headers={"Content-Type": "image/jpeg"}, token=self.owner)
        self.assertEqual(status, 200, body)
        status, _h, body = self.raw("POST", "/v1/social/media", data=b"just some text, long enough" * 30,
                                    headers={"Content-Type": "image/jpeg"}, token=self.owner)
        self.assertEqual(status, 400, body)
        self.assertEqual(json.loads(body)["error"]["code"], "platepal_bad_image")

    def test_oversize_body_is_refused_from_its_header(self):
        import http.client
        conn = http.client.HTTPConnection("127.0.0.1", self.server_port, timeout=5)
        conn.putrequest("POST", "/v1/social/media")
        conn.putheader("Authorization", "Bearer " + self.owner)
        conn.putheader("Content-Length", str(3 * 1024 * 1024 + 2))
        conn.endheaders()  # no body is sent: the length alone is enough to refuse
        response = conn.getresponse()
        self.assertEqual(response.status, 413)
        self.assertEqual(json.loads(response.read())["error"]["code"], "platepal_image_too_large")
        conn.close()
        # exactly the limit plus one byte is read, then the image check refuses it
        status, _h, body = self.raw("POST", "/v1/social/media", data=b"x" * (3 * 1024 * 1024 + 1),
                                    token=self.owner)
        self.assertEqual((status, json.loads(body)["error"]["code"]), (413, "platepal_image_too_large"))

    def test_files_on_disk_are_unreadable_before_publication(self):
        media_id = self.upload_image(self.owner)
        files = [p for p in self.media_dir().rglob("*") if p.is_file()]
        self.assertEqual(sorted(p.name for p in files),
                         sorted(f"{media_id}_{v}.enc" for v in ("full", "card", "og")))
        for path in files:
            self.assertEqual(path.parent.name, media_id[:2])
            head = path.read_bytes()[:4]
            self.assertFalse(head.startswith(b"RIFF") or head.startswith(b"\xff\xd8"), path.name)
            self.assertEqual(path.stat().st_mode & 0o077, 0)

    def test_unpublished_media_is_served_to_owner_and_admin_only(self):
        media_id = self.upload_image(self.owner)
        path = f"/v1/media/{media_id}/card"
        status, _h, _b = self.raw("GET", path)
        self.assertEqual(status, 404)
        stranger = self.register_account("stranger@example.com")
        self.verify("stranger@example.com")
        self.join_open(stranger, "stranger", "Stranger")
        status, _h, _b = self.raw("GET", path, token=stranger)
        self.assertEqual(status, 404)
        status, headers, body = self.raw("GET", path, token=self.owner)
        self.assertEqual(status, 200)
        self.assertEqual(headers["Cache-Control"], "private, max-age=3600")
        self.assertEqual(headers["Content-Type"], "image/webp")
        self.assertEqual(Image.open(io.BytesIO(body)).format, "WEBP")
        _bearer, admin_token = self.make_admin()
        status, headers, body = self.raw("GET", f"/v1/media/{media_id}/og", token=admin_token)
        self.assertEqual(status, 200)
        self.assertEqual(headers["Cache-Control"], "no-store")
        self.assertEqual(headers["Content-Type"], "image/jpeg")

    def publish(self, media_id, status="published"):
        with self.app._connect() as conn:
            author_id = conn.execute("SELECT id FROM authors WHERE public_id='owner'").fetchone()[0]
            conn.execute(
                "INSERT INTO posts(id, author_id, origin, audience, status, payload, content_hash, created_at, media_id) "
                "VALUES ('p1',?, 'tracker','showcase',?,'{}','h','2026-12-22T12:00:00Z',?)",
                (author_id, status, media_id))
            conn.execute("UPDATE post_media SET post_id='p1' WHERE id=?", (media_id,))
            conn.commit()

    def test_published_media_is_public_and_cached(self):
        media_id = self.upload_image(self.owner)
        self.publish(media_id)
        self.app._media_publish(media_id)
        plain = [p.name for p in self.media_dir().rglob("*") if p.is_file() and not p.name.endswith(".enc")]
        self.assertEqual(sorted(plain), sorted(f"{media_id}_{v}" for v in ("full", "card", "og")))
        status, headers, body = self.raw("GET", f"/v1/media/{media_id}/full")
        self.assertEqual(status, 200)
        self.assertEqual(headers["Cache-Control"], "public, max-age=3600")
        self.assertEqual(Image.open(io.BytesIO(body)).format, "WEBP")
        status, headers, _b = self.raw("HEAD", f"/v1/media/{media_id}/card")
        self.assertEqual(status, 200)
        self.app._media_unpublish(media_id)
        self.assertEqual([p for p in self.media_dir().rglob("*") if p.is_file() and not p.name.endswith(".enc")], [])

    def test_pending_post_media_is_not_public(self):
        media_id = self.upload_image(self.owner)
        self.publish(media_id, status="pending")
        status, _h, _b = self.raw("GET", f"/v1/media/{media_id}/full")
        self.assertEqual(status, 404)

    def test_media_delete_removes_all_six_files(self):
        media_id = self.upload_image(self.owner)
        self.app._media_publish(media_id)
        self.assertEqual(len([p for p in self.media_dir().rglob("*") if p.is_file()]), 6)
        self.app._media_delete(media_id)
        self.assertEqual([p for p in self.media_dir().rglob("*") if p.is_file()], [])

    def test_unknown_variant_and_malformed_id_are_404(self):
        media_id = self.upload_image(self.owner)
        for path in (f"/v1/media/{media_id}/raw", f"/v1/media/{media_id}/full.enc",
                     "/v1/media/../x/card", f"/v1/media/{media_id}x/card", "/v1/media/short/card",
                     f"/v1/media/{media_id[:-1]}/card", "/v1/media/%2e%2e%2fx/card"):
            status, _h, _b = self.raw("GET", path, token=self.owner)
            self.assertEqual(status, 404, path)

    def test_twenty_uploads_a_day(self):
        raw = jpeg(400, 400)
        for _ in range(20):
            self.upload_image(self.owner, raw)
        status, _h, body = self.raw("POST", "/v1/social/media", data=raw, token=self.owner)
        self.assertEqual(status, 429, body)
        self.assertEqual(json.loads(body)["error"]["code"], "platepal_showcase_rate_limit")
        self.now += timedelta(days=1, minutes=1)
        self.upload_image(self.owner, raw)

    def test_showcase_off_hides_the_endpoints(self):
        self.app.showcase_on = False
        status, _h, _b = self.raw("POST", "/v1/social/media", data=jpeg(), token=self.owner)
        self.assertEqual(status, 503)
        status, _h, _b = self.raw("GET", "/v1/media/" + "a" * 22 + "/card")
        self.assertEqual(status, 503)


class ConfigTests(unittest.TestCase):
    def test_showcase_without_pillow_stops_the_start_up(self):
        with mock.patch.object(media, "PIL_AVAILABLE", False):
            with self.assertRaises(ValueError) as caught:
                make_app({"PLATEPAL_TRACKER_SOCIAL": "showcase",
                          "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS": "admin"})
        self.assertIn("python3-pil", str(caught.exception))
        make_app({})  # other modes do not need Pillow


if __name__ == "__main__":
    unittest.main()
