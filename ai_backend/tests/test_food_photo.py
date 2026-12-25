"""Food photo route against a fake model service: no torch, no Pillow, standard library only."""
import base64
import copy
import json
import logging
import threading
import time
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import food_photo
from base import BASE_ENV, ServerTestCase, make_app
from integrity import IntegrityError

JPEG = b"\xff\xd8\xff\xe0" + b"SECRET-PIXELS-" * 40
PNG = b"\x89PNG\r\n\x1a\n" + b"SECRET-PIXELS-" * 40
WEBP = b"RIFF\x00\x00\x00\x00WEBPVP8 " + b"SECRET-PIXELS-" * 40
SECRET_NAME = "secretsoup"

ANSWER = {
    "model": "calorie-lens", "recognized": True,
    "ingredients": [
        {"id": "white_rice", "name": {"en": "white rice", "de": "weißer Reis", "es": "arroz blanco"},
         "grams": 180.0, "kcal": 234.0, "protein_g": 4.3, "carb_g": 51.0, "fat_g": 0.4, "confidence": 0.93},
        {"id": "chicken", "name": {"en": "chicken", "de": "Hähnchen", "es": "pollo"},
         "grams": 100.0, "kcal": 165.0, "protein_g": 31.0, "carb_g": 0.0, "fat_g": 3.6, "confidence": 0.8}],
    "totals": {"grams": 280.0, "kcal": 399.0, "protein_g": 35.3, "carb_g": 51.0, "fat_g": 4.0},
}
NOTHING = {"model": "calorie-lens", "recognized": False, "ingredients": [],
           "totals": {"grams": 0.0, "kcal": 0.0, "protein_g": 0.0, "carb_g": 0.0, "fat_g": 0.0}}


def data_url(raw=JPEG, mime="image/jpeg"):
    return f"data:{mime};base64," + base64.b64encode(raw).decode()


class FakeService:
    """A model service on a free loopback port; ``status``, ``answer``, ``delay`` and ``raw`` steer it."""

    def __init__(self):
        self.status, self.answer, self.delay, self.raw = 200, copy.deepcopy(ANSWER), 0.0, None
        self.requests = []
        outer = self

        class Handler(BaseHTTPRequestHandler):
            def do_POST(self):
                body = self.rfile.read(int(self.headers.get("Content-Length", "0")))
                outer.requests.append((self.path, body))
                if outer.delay:
                    time.sleep(outer.delay)
                data = outer.raw if outer.raw is not None else json.dumps(outer.answer).encode()
                try:
                    self.send_response(outer.status)
                    self.send_header("Content-Type", "application/json")
                    self.send_header("Content-Length", str(len(data)))
                    self.end_headers()
                    self.wfile.write(data)
                except OSError:
                    pass

            def log_message(self, *args):
                pass

        self.server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        self.port = self.server.server_address[1]
        threading.Thread(target=self.server.serve_forever, daemon=True).start()

    def close(self):
        self.server.shutdown()
        self.server.server_close()


class StubIntegrity:
    def __init__(self, fail=False):
        self.fail, self.calls = fail, []

    def verify(self, token, user_id=None, request_hash=None):
        self.calls.append((token, user_id, request_hash))
        if self.fail:
            raise IntegrityError(403, "no", "platepal_integrity_failed")


class FoodPhotoCase(ServerTestCase):
    MODE = "admin"
    TIMEOUT = "5"
    ENV_EXTRA = {"PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION": "1"}

    def setUp(self):
        self.service = FakeService()
        self.addCleanup(self.service.close)
        self.ENV_EXTRA = dict(self.ENV_EXTRA, PLATEPAL_TRACKER_FOOD_PHOTO_URL=f"http://127.0.0.1:{self.service.port}",
                              PLATEPAL_TRACKER_FOOD_PHOTO_TIMEOUT=self.TIMEOUT)
        if self.MODE:
            self.ENV_EXTRA["PLATEPAL_TRACKER_FOOD_PHOTO"] = self.MODE
        super().setUp()

    def account(self, email, verified=True, admin=False):
        token = self.register_account(email)
        with self.app._connect() as conn:
            if verified:
                conn.execute("UPDATE users SET email_verified_at=? WHERE email=?", ("2026-12-22T00:00:00Z", email))
            conn.commit()
        if admin:
            self.app.admin_enroll(email)
        return token

    def post(self, token, image=None, **extra):
        body = {"image": data_url() if image is None else image, **extra}
        return self.req("POST", "/v1/food-photo", body, token=token)

    def inflight(self):
        return dict(self.app._inflight)


class PermissionMatrixTests(FoodPhotoCase):
    def test_no_token_is_401(self):
        status, body = self.post(None)
        self.assertEqual(status, 401)
        self.assertEqual(self.service.requests, [])

    def test_unverified_account_is_403_email_unverified(self):
        token = self.account("u@example.com", verified=False, admin=False)
        status, body = self.post(token)
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_email_unverified"))

    def test_normal_user_is_403_and_nothing_is_forwarded(self):
        token = self.account("u@example.com")
        status, body = self.post(token, image="not even an image")
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_food_photo_off"))
        self.assertEqual(self.service.requests, [])
        self.assertEqual(self.inflight(), {})

    def test_admin_gets_the_answer(self):
        token = self.account("a@example.com", admin=True)
        status, body = self.post(token, total_grams=350)
        self.assertEqual(status, 200, body)
        self.assertEqual(body, ANSWER)
        path, forwarded = self.service.requests[0]
        self.assertEqual(path, "/analyze?total_grams=350")
        self.assertEqual(forwarded, JPEG)
        self.assertEqual(self.inflight(), {})

    def test_png_and_webp_are_accepted_by_their_bytes_not_their_label(self):
        token = self.account("a@example.com", admin=True)
        for raw in (PNG, WEBP):
            status, _ = self.post(token, image=data_url(raw, "image/jpeg"))
            self.assertEqual(status, 200)
        self.assertEqual([r[1] for r in self.service.requests], [PNG, WEBP])

    def test_not_recognised_is_a_normal_answer(self):
        self.service.answer = NOTHING
        token = self.account("a@example.com", admin=True)
        status, body = self.post(token)
        self.assertEqual((status, body["recognized"], body["ingredients"]), (200, False, []))

    def test_account_data_flag_for_admin_only(self):
        admin = self.account("a@example.com", admin=True)
        user = self.account("u@example.com")
        self.assertIs(self.req("GET", "/v1/auth/me", token=admin)[1]["account"].get("food_photo"), True)
        self.assertNotIn("food_photo", self.req("GET", "/v1/auth/me", token=user)[1]["account"])
        status, login = self.req("POST", "/v1/auth/login", {"email": "a@example.com", "password": "password123"})
        self.assertIs(login["account"].get("food_photo"), True)
        status, login = self.req("POST", "/v1/auth/login", {"email": "u@example.com", "password": "password123"})
        self.assertNotIn("food_photo", login["account"])

    def test_unverified_admin_has_no_flag_and_no_access(self):
        token = self.account("a@example.com", admin=True)
        with self.app._connect() as conn:
            conn.execute("UPDATE users SET email_verified_at=NULL")
            conn.commit()
        self.assertNotIn("food_photo", self.req("GET", "/v1/auth/me", token=token)[1]["account"])
        self.assertEqual(self.post(token)[0], 403)


class SwitchedOffTests(FoodPhotoCase):
    MODE = None

    def test_off_is_403_even_for_an_admin_and_no_flag(self):
        token = self.account("a@example.com", admin=True)
        status, body = self.post(token)
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_food_photo_off"))
        self.assertNotIn("food_photo", self.req("GET", "/v1/auth/me", token=token)[1]["account"])
        self.assertEqual(self.service.requests, [])
        self.assertEqual(self.inflight(), {})


class ConfigTests(unittest.TestCase):
    def test_modes(self):
        self.assertEqual(make_app().food_photo_mode, "off")
        self.assertEqual(make_app({"PLATEPAL_TRACKER_FOOD_PHOTO": " Admin "}).food_photo_mode, "admin")
        for bad in ("all", "on", "1", "true"):
            with self.assertRaises(Exception) as caught:
                make_app({"PLATEPAL_TRACKER_FOOD_PHOTO": bad})
            self.assertEqual(type(caught.exception).__name__, "ConfigError")

    def test_only_loopback_http_urls(self):
        for good in ("http://127.0.0.1:8093", "http://localhost:9000/", "http://[::1]:8093", "http://127.0.0.2:1"):
            self.assertTrue(food_photo.parse_service_url(good))
        for bad in ("https://127.0.0.1:8093", "http://10.0.0.5:8093", "http://example.com", "http://0.0.0.0:8093",
                    "http://user:pw@127.0.0.1:1", "http://127.0.0.1:1/x", "http://127.0.0.1:1?a=b", "ftp://127.0.0.1"):
            with self.assertRaises(ValueError, msg=bad):
                food_photo.parse_service_url(bad)
        with self.assertRaises(Exception):
            make_app({"PLATEPAL_TRACKER_FOOD_PHOTO": "admin", "PLATEPAL_TRACKER_FOOD_PHOTO_URL": "http://8.8.8.8"})
        self.assertIsNotNone(make_app({"PLATEPAL_TRACKER_FOOD_PHOTO": "admin"}).food_photo_client)

    def test_timeout_must_be_sane(self):
        for bad in ("abc", "0", "-1", "nan", "500"):
            with self.assertRaises(Exception, msg=bad):
                make_app({"PLATEPAL_TRACKER_FOOD_PHOTO": "admin", "PLATEPAL_TRACKER_FOOD_PHOTO_TIMEOUT": bad})
        self.assertEqual(make_app({"PLATEPAL_TRACKER_FOOD_PHOTO": "admin"}).food_photo_client.timeout, 25.0)


class InvalidRequestTests(FoodPhotoCase):
    def setUp(self):
        super().setUp()
        self.token = self.account("a@example.com", admin=True)

    def invalid(self, **body):
        status, answer = self.req("POST", "/v1/food-photo", body, token=self.token)
        self.assertEqual((status, answer["error"]["code"]), (400, "platepal_food_photo_invalid"), body)
        self.assertEqual(self.service.requests, [])
        self.assertEqual(self.inflight(), {})

    def test_bad_images(self):
        self.invalid()
        self.invalid(image=None)
        self.invalid(image=42)
        self.invalid(image="https://example.com/a.jpg")
        self.invalid(image="data:image/jpeg,abc")
        self.invalid(image="data:image/jpeg;base64,!!!notbase64!!!")
        self.invalid(image="data:image/jpeg;base64,")
        self.invalid(image=data_url(b"GIF89a" + b"x" * 100, "image/jpeg"))
        self.invalid(image=data_url(b"%PDF-1.4" + b"x" * 100, "image/png"))
        self.invalid(image=data_url(b"\xff\xd8\xff\xe0" + b"x" * 100).replace("data:image/jpeg", "data:text/html"))

    def test_oversize(self):
        big = JPEG + b"\0" * (food_photo.MAX_IMAGE_BYTES + 1)
        self.invalid(image=data_url(big))

    def test_exactly_the_limit_is_accepted(self):
        raw = JPEG + b"\0" * (food_photo.MAX_IMAGE_BYTES - len(JPEG))
        self.assertEqual(self.post(self.token, image=data_url(raw))[0], 200)

    def test_bad_total_grams(self):
        for bad in (0, 0.5, -3, 5001, "350", True, [1], {"a": 1}, float("inf")):
            body = {"image": data_url(), "total_grams": bad}
            status, answer = self.req("POST", "/v1/food-photo", body, token=self.token)
            self.assertEqual(status, 400, bad)
        self.assertEqual(self.service.requests, [])

    def test_good_total_grams_and_null(self):
        self.assertEqual(self.post(self.token, total_grams=1)[0], 200)
        self.assertEqual(self.post(self.token, total_grams=5000)[0], 200)
        self.assertEqual(self.post(self.token, total_grams=None)[0], 200)
        self.assertEqual(self.post(self.token, total_grams=123.5)[0], 200)
        self.assertEqual([p for p, _ in self.service.requests],
                         ["/analyze?total_grams=1", "/analyze?total_grams=5000", "/analyze", "/analyze?total_grams=123.5"])

    def test_body_must_be_an_object(self):
        status, answer = self.req("POST", "/v1/food-photo", [1, 2], token=self.token)
        self.assertEqual((status, answer["error"]["code"]), (400, "platepal_food_photo_invalid"))

    def test_service_refusing_the_photo_is_400(self):
        self.service.status = 400
        status, answer = self.post(self.token)
        self.assertEqual((status, answer["error"]["code"]), (400, "platepal_food_photo_invalid"))
        self.assertEqual(self.inflight(), {})


class ServiceFailureTests(FoodPhotoCase):
    TIMEOUT = "0.4"

    def setUp(self):
        super().setUp()
        self.token = self.account("a@example.com", admin=True)

    def unavailable(self):
        status, answer = self.post(self.token)
        self.assertEqual((status, answer["error"]["code"]), (503, "platepal_food_photo_unavailable"), answer)
        self.assertEqual(self.inflight(), {})  # the lock is released after every failure

    def test_service_down(self):
        self.service.close()
        self.unavailable()

    def test_service_errors(self):
        for status in (500, 503, 404, 413):
            self.service.status = status
            self.unavailable()

    def test_slow_service_times_out(self):
        self.service.delay = 1.5
        started = time.monotonic()
        self.unavailable()
        self.assertLess(time.monotonic() - started, 1.2)

    def test_malformed_answers(self):
        broken = []
        broken.append(None)
        broken.append([])
        broken.append("x")
        broken.append({})
        a = copy.deepcopy(ANSWER); a["model"] = "other"; broken.append(a)
        a = copy.deepcopy(ANSWER); a["recognized"] = "yes"; broken.append(a)
        a = copy.deepcopy(ANSWER); a["recognized"] = False; broken.append(a)
        a = copy.deepcopy(NOTHING); a["recognized"] = True; broken.append(a)
        a = copy.deepcopy(ANSWER); del a["totals"]; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"] = "rice"; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"][0]["grams"] = -1.0; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"][0]["kcal"] = "234"; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"][0]["kcal"] = True; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"][0]["confidence"] = 1.5; broken.append(a)
        a = copy.deepcopy(ANSWER); del a["ingredients"][0]["protein_g"]; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"][0]["id"] = "White Rice!"; broken.append(a)
        a = copy.deepcopy(ANSWER); del a["ingredients"][0]["name"]["de"]; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"][0]["name"]["es"] = " "; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"][0]["name"] = "white rice"; broken.append(a)
        a = copy.deepcopy(ANSWER); a["totals"]["kcal"] = 900.0; broken.append(a)
        a = copy.deepcopy(ANSWER); a["totals"]["grams"] = -280.0; broken.append(a)
        a = copy.deepcopy(ANSWER); a["ingredients"] = a["ingredients"] * 20; broken.append(a)
        for answer in broken:
            self.service.answer = answer
            self.unavailable()
        # numbers the JSON parser accepts but a number is not
        for text in (b'{"model":"calorie-lens","recognized":true,"ingredients":[{"id":"a","name":{"en":"a","de":"a","es":"a"},'
                     b'"grams":NaN,"kcal":1,"protein_g":1,"carb_g":1,"fat_g":1,"confidence":1}],'
                     b'"totals":{"grams":NaN,"kcal":1,"protein_g":1,"carb_g":1,"fat_g":1}}',
                     b'{"model":"calorie-lens","recognized":false,"ingredients":[],"totals":{"grams":Infinity}}',
                     b"not json", b"", b"\xff\xfe"):
            self.service.raw = text
            self.unavailable()

    def test_huge_answer_is_refused(self):
        self.service.raw = b" " * (food_photo.MAX_ANSWER_BYTES + 10)
        self.unavailable()

    def test_extra_fields_are_not_passed_on(self):
        a = copy.deepcopy(ANSWER)
        a["debug"] = "x"
        a["ingredients"][0]["path"] = "/home/someone"
        self.service.answer = a
        status, body = self.post(self.token)
        self.assertEqual((status, body), (200, ANSWER))

    def test_recovers_after_a_failure(self):
        self.service.status = 500
        self.unavailable()
        self.service.status = 200
        self.assertEqual(self.post(self.token)[0], 200)


class ChecksOfChatTests(FoodPhotoCase):
    def setUp(self):
        super().setUp()
        self.token = self.account("a@example.com", admin=True)

    def test_integrity_runs_with_the_request_hash_and_a_failure_releases_nothing_held(self):
        stub = StubIntegrity()
        self.app.integrity = stub
        self.assertEqual(self.post(self.token)[0], 200)
        self.assertEqual(len(stub.calls), 1)
        token, user_id, request_hash = stub.calls[0]
        self.assertTrue(user_id and request_hash)
        self.app.integrity = StubIntegrity(fail=True)
        status, answer = self.post(self.token)
        self.assertEqual(status, 403)
        self.assertEqual(self.inflight(), {})
        self.assertEqual(len(self.service.requests), 1)

    def test_integrity_comes_before_the_admin_check(self):
        other = self.account("u@example.com")
        self.app.integrity = StubIntegrity(fail=True)
        status, answer = self.post(other)
        self.assertEqual((status, answer["error"]["code"]), (403, "platepal_integrity_failed"))

    def test_account_rate_limit(self):
        self.app.account_requests_per_10min = 2
        self.assertEqual([self.post(self.token)[0] for _ in range(3)], [200, 200, 429])
        self.assertEqual(self.inflight(), {})

    def test_ip_rate_limit(self):
        self.app.ip_requests_per_10min = 1
        headers = {"X-Forwarded-For": "203.0.113.9"}
        body = {"image": data_url()}
        first = self.req("POST", "/v1/food-photo", body, token=self.token, headers=headers)[0]
        second = self.req("POST", "/v1/food-photo", body, token=self.token, headers=headers)[0]
        self.assertEqual((first, second), (200, 429))

    def test_rate_limit_applies_to_non_admins_too(self):
        other = self.account("u@example.com")
        self.app.account_requests_per_10min = 1
        self.assertEqual([self.post(other)[0] for _ in range(2)], [403, 429])

    def test_inflight_limit_and_release(self):
        self.app.max_inflight_per_account = 1
        self.service.delay = 0.6
        results = []
        thread = threading.Thread(target=lambda: results.append(self.post(self.token)[0]))
        thread.start()
        time.sleep(0.25)
        status, answer = self.post(self.token)
        thread.join()
        self.assertEqual((status, answer["error"]["code"]), (429, "platepal_concurrency_limit"))
        self.assertEqual(results, [200])
        self.assertEqual(self.inflight(), {})
        self.service.delay = 0
        self.assertEqual(self.post(self.token)[0], 200)

    def test_no_quota_is_charged(self):
        before = self.req("GET", "/v1/auth/me", token=self.token)[1]["usage"]
        self.post(self.token)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=self.token)[1]["usage"], before)
        self.assertEqual(self.app.client.calls, [])


class NoImageInLogsTests(FoodPhotoCase):
    TIMEOUT = "0.4"

    def test_neither_pixels_nor_names_are_logged(self):
        token = self.account("a@example.com", admin=True)
        named = copy.deepcopy(ANSWER)
        named["ingredients"][0]["name"]["en"] = SECRET_NAME
        logger = logging.getLogger("platepal-tracker-ai")
        old = logger.level
        logger.setLevel(logging.DEBUG)
        try:
            with self.assertLogs("platepal-tracker-ai", level="DEBUG") as logs:
                self.service.answer = named
                self.post(token)                       # success
                self.post(token, image="garbage" + base64.b64encode(JPEG).decode())  # invalid
                self.service.status = 500
                self.post(token)                       # service error
                self.service.status, self.service.raw = 200, b"x" + SECRET_NAME.encode()
                self.post(token)                       # unreadable answer
                self.service.raw, self.service.delay = None, 1.0
                self.post(token)                       # timeout
                self.service.close()
                self.post(token)                       # down
                logging.getLogger("platepal-tracker-ai").warning("sentinel")
        finally:
            logger.setLevel(old)
        joined = "\n".join(logs.output)
        for secret in (base64.b64encode(JPEG).decode()[:40], "SECRET-PIXELS", SECRET_NAME, "data:image"):
            self.assertNotIn(secret, joined)
        self.assertIn("food photo service failed", joined)


class ModuleUnitTests(unittest.TestCase):
    def test_decode_photo(self):
        self.assertEqual(food_photo.decode_photo(data_url(JPEG)), JPEG)
        with self.assertRaises(ValueError):
            food_photo.decode_photo(data_url(b"hello world"))

    def test_the_module_needs_no_third_party_import(self):
        with open(food_photo.__file__, encoding="utf-8") as handle:
            source = handle.read()
        for name in ("torch", "PIL", "numpy", "cryptography"):
            self.assertNotIn(f"import {name}", source)


if __name__ == "__main__":
    unittest.main()
