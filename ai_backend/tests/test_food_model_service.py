"""The model service without torch: files, names, photo checks and the HTTP layer with a fake engine."""
import hashlib
import io
import json
import logging
import tempfile
import threading
import time
import unittest
import urllib.error
import urllib.request
from pathlib import Path

from food_model import service

logging.getLogger("platepal-food-model").addHandler(logging.NullHandler())

try:
    import PIL  # noqa: F401
    HAVE_PIL = True
except ImportError:
    HAVE_PIL = False

JPEG = b"\xff\xd8\xff\xe0" + b"x" * 64


def row(name, grams, kcal):
    return {"name": name, "grams": grams, "kcal": kcal, "protein_g": 1.04, "carb_g": 2.06, "fat_g": 0.5,
            "confidence": 0.9123, "extended": "table", "fiber_g": 1.0}


class NamesTests(unittest.TestCase):
    def setUp(self):
        self.rows = json.loads(service.NAMES_PATH.read_text(encoding="utf-8"))

    def test_every_ingredient_has_all_three_names(self):
        self.assertEqual(len(self.rows), 253)  # the model has 253 ingredients
        for key, value in self.rows.items():
            self.assertEqual(set(value), {"model", "en", "de", "es"}, key)
            for lang in ("model", "en", "de", "es"):
                self.assertTrue(isinstance(value[lang], str) and value[lang].strip(), (key, lang))
                self.assertEqual(value[lang], value[lang].strip(), (key, lang))
                self.assertLess(len(value[lang]), 60, (key, lang))

    def test_ids_are_the_slug_of_the_model_name_and_unique(self):
        for key, value in self.rows.items():
            self.assertEqual(key, service.slug(value["model"]))
            self.assertRegex(key, r"^[a-z0-9_]{1,64}$")
        self.assertEqual(len({v["model"] for v in self.rows.values()}), len(self.rows))

    def test_the_names_of_a_model_directory_agree_when_one_is_at_hand(self):
        config = Path("/home/lappes/.cache/calorie-research/calorielens/weights/config.json")
        if not config.is_file():
            self.skipTest("no local copy of the model")
        self.assertEqual(sorted(json.loads(config.read_text())["ingredients"]),
                         sorted(v["model"] for v in self.rows.values()))

    def test_no_brand_names(self):
        text = json.dumps(self.rows, ensure_ascii=False).lower()
        for brand in ("coca", "pepsi", "mcdonald", "nutella", "heinz", "kellogg", "nestl", "pringles"):
            self.assertNotIn(brand, text)

    def test_load_names_is_keyed_by_model_name(self):
        names = service.load_names()
        self.assertEqual(names["white rice"], {"id": "white_rice", "en": "white rice", "de": "weißer Reis",
                                               "es": "arroz blanco"})


class VerifyTests(unittest.TestCase):
    def make(self, files):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        for relative, data in files.items():
            path = Path(tmp.name, relative)
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
        return Path(tmp.name)

    def test_matching_files_pass(self):
        digest = {"code/model.py": hashlib.sha256(b"a").hexdigest()}
        out = service.read_verified(self.make({"code/model.py": b"a"}), digest)
        self.assertEqual(out, {"code/model.py": b"a"})

    def test_changed_or_missing_files_are_refused(self):
        digest = {"code/model.py": hashlib.sha256(b"a").hexdigest()}
        with self.assertRaises(service.ModelFilesError):
            service.read_verified(self.make({"code/model.py": b"b"}), digest)
        with self.assertRaises(service.ModelFilesError):
            service.read_verified(self.make({}), digest)

    def test_constants_cover_code_and_weights(self):
        self.assertIn("code/model.py", service.EXPECTED_SHA256)
        self.assertIn("weights/model.safetensors", service.EXPECTED_SHA256)
        for digest in service.EXPECTED_SHA256.values():
            self.assertRegex(digest, r"^[0-9a-f]{64}$")

    def test_a_wrong_model_is_refused_before_torch_is_imported(self):
        directory = self.make({"code/model.py": b"raise SystemExit('must not run')"})
        engine = service.Engine(directory)
        with self.assertRaises(service.ModelFilesError):
            engine.load()


class ShapeTests(unittest.TestCase):
    def test_other_is_a_row_and_totals_are_sums(self):
        names = service.load_names()
        result = {"ingredients": [row("white rice", 180.04, 234.0), row("chicken", 100.0, 165.04)],
                  "other": {**row("other (unidentified)", 50.0, 80.0), "confidence": None}}
        out = service.shape_answer(result, names)
        self.assertEqual(out["model"], "calorie-lens")
        self.assertTrue(out["recognized"])
        self.assertEqual([r["id"] for r in out["ingredients"]], ["white_rice", "chicken", "other"])
        self.assertEqual(out["ingredients"][0]["name"]["de"], "weißer Reis")
        self.assertEqual(out["ingredients"][0]["grams"], 180.0)
        self.assertEqual(out["ingredients"][0]["confidence"], 0.912)
        self.assertEqual(out["ingredients"][2]["confidence"], 0.0)
        self.assertEqual(out["totals"]["grams"], 330.0)
        self.assertEqual(out["totals"]["kcal"], 479.0)
        self.assertNotIn("extended", out["ingredients"][0])

    def test_traces_of_other_are_left_out(self):
        out = service.shape_answer({"ingredients": [row("chicken", 100.0, 165.0)],
                                    "other": row("other (unidentified)", 0.9, 1.0)}, service.load_names())
        self.assertEqual([r["id"] for r in out["ingredients"]], ["chicken"])

    def test_only_other_is_not_recognised(self):
        out = service.shape_answer({"ingredients": [], "other": row("other (unidentified)", 200.0, 300.0)},
                                   service.load_names())
        self.assertEqual((out["recognized"], out["ingredients"], out["totals"]["kcal"]), (False, [], 0))

    def test_nothing_recognised(self):
        out = service.shape_answer({"ingredients": []}, service.load_names())
        self.assertEqual((out["recognized"], out["ingredients"]), (False, []))
        self.assertEqual(set(out["totals"].values()), {0})


@unittest.skipUnless(HAVE_PIL, "Pillow is not installed")
class ImageTests(unittest.TestCase):
    def encode(self, image, fmt, **kw):
        out = io.BytesIO()
        image.save(out, format=fmt, **kw)
        return out.getvalue()

    def test_formats_decode_to_rgb(self):
        from PIL import Image
        for fmt in ("JPEG", "PNG", "WEBP"):
            image = service.prepare_image(self.encode(Image.new("RGBA" if fmt != "JPEG" else "RGB", (40, 30)), fmt))
            self.assertEqual((image.mode, image.size), ("RGB", (40, 30)))

    def test_exif_orientation_is_applied(self):
        from PIL import Image
        exif = Image.Exif()
        exif[0x0112] = 6  # rotated a quarter turn: stored 40x30 is shown as 30x40
        raw = self.encode(Image.new("RGB", (40, 30)), "JPEG", exif=exif)
        self.assertEqual(service.prepare_image(raw).size, (30, 40))

    def test_too_many_pixels_is_refused_from_the_header_alone(self):
        from PIL import Image
        raw = self.encode(Image.new("1", (8001, 5001)), "PNG")  # 40.01 MP, tiny file
        self.assertLess(len(raw), 200000)
        with self.assertRaises(service.Refused):
            service.prepare_image(raw)
        ok = self.encode(Image.new("1", (8000, 5000)), "PNG")   # exactly 40 MP
        self.assertEqual(service.prepare_image(ok).size, (8000, 5000))

    def test_garbage_is_refused(self):
        for raw in (b"", b"hello", JPEG, b"GIF89a" + b"x" * 50, b"\x89PNG\r\n\x1a\n" + b"x" * 20):
            with self.assertRaises(service.Refused):
                service.prepare_image(raw)

    def test_pillow_settings_of_the_test_process_are_left_alone(self):
        from PIL import Image
        before = Image.MAX_IMAGE_PIXELS
        service.prepare_image(self.encode(Image.new("RGB", (4, 4)), "PNG"))
        self.assertEqual(Image.MAX_IMAGE_PIXELS, before)

    def test_a_label_cannot_hide_another_format(self):
        from PIL import Image
        raw = self.encode(Image.new("RGB", (4, 4)), "BMP")
        with self.assertRaises(service.Refused):
            service.prepare_image(raw)


class HttpTests(unittest.TestCase):
    def start(self, analyze, queue=2):
        server = service.Server(("127.0.0.1", 0), analyze, queue)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        self.addCleanup(lambda: (server.shutdown(), server.server_close()))
        return server.server_address[1]

    def call(self, port, method, path, body=None, timeout=5):
        request = urllib.request.Request(f"http://127.0.0.1:{port}{path}", data=body, method=method)
        try:
            with urllib.request.urlopen(request, timeout=timeout) as response:
                return response.status, json.loads(response.read())
        except urllib.error.HTTPError as error:
            return error.code, json.loads(error.read() or b"{}")

    def test_only_loopback_127_0_0_1_may_be_bound(self):
        for host in ("0.0.0.0", "::", "192.168.1.5", "localhost", "", "::1"):
            with self.assertRaises(ValueError, msg=host):
                service.Server((host, 0), lambda raw, total: {})

    def test_healthz_and_unknown_routes(self):
        port = self.start(lambda raw, total: {})
        self.assertEqual(self.call(port, "GET", "/healthz"), (200, {"status": "ok", "model": "calorie-lens"}))
        self.assertEqual(self.call(port, "GET", "/analyze")[0], 404)
        self.assertEqual(self.call(port, "POST", "/other", b"x")[0], 404)
        self.assertEqual(self.call(port, "PUT", "/analyze", b"x")[0], 405)

    def test_analyze_passes_bytes_and_total_grams(self):
        seen = []
        port = self.start(lambda raw, total: seen.append((raw, total)) or {"ingredients": [], "ok": 1})
        self.assertEqual(self.call(port, "POST", "/analyze?total_grams=350.5", JPEG)[0], 200)
        self.assertEqual(self.call(port, "POST", "/analyze", JPEG)[0], 200)
        self.assertEqual(seen, [(JPEG, 350.5), (JPEG, None)])

    def test_bad_total_grams_and_bodies(self):
        port = self.start(lambda raw, total: {"ingredients": []})
        for query in ("0", "5001", "abc", "nan", "inf", "-1"):
            self.assertEqual(self.call(port, "POST", f"/analyze?total_grams={query}", JPEG)[0], 400, query)
        self.assertEqual(self.call(port, "POST", "/analyze", b"")[0], 400)
        # a body over the limit is refused from its Content-Length, before a byte of it is read
        import http.client
        conn = http.client.HTTPConnection("127.0.0.1", port, timeout=5)
        conn.putrequest("POST", "/analyze")
        conn.putheader("Content-Length", str(service.MAX_IMAGE_BYTES + 1))
        conn.endheaders()
        self.assertEqual(conn.getresponse().status, 400)
        conn.close()

    def test_refused_photo_is_400_and_a_crash_is_500_without_details(self):
        def refuse(raw, total):
            raise service.Refused("photo has too many pixels")

        def crash(raw, total):
            raise RuntimeError("secret detail /home/x")
        port = self.start(refuse)
        self.assertEqual(self.call(port, "POST", "/analyze", JPEG), (400, {"error": "invalid_image"}))
        port = self.start(crash)
        self.assertEqual(self.call(port, "POST", "/analyze", JPEG), (500, {"error": "analysis_failed"}))

    def test_one_at_a_time_and_a_full_queue_answers_503(self):
        running, release = threading.Event(), threading.Event()
        active, peak = [0], [0]
        lock = threading.Lock()

        def slow(raw, total):
            with lock:
                active[0] += 1
                peak[0] = max(peak[0], active[0])
            running.set()
            release.wait(5)
            with lock:
                active[0] -= 1
            return {"ingredients": []}
        port = self.start(slow, queue=1)  # one running + one waiting
        results = []
        threads = [threading.Thread(target=lambda: results.append(self.call(port, "POST", "/analyze", JPEG)[0]))
                   for _ in range(2)]
        for thread in threads:
            thread.start()
        running.wait(2)
        time.sleep(0.3)
        self.assertEqual(self.call(port, "POST", "/analyze", JPEG), (503, {"error": "busy"}))
        release.set()
        for thread in threads:
            thread.join()
        self.assertEqual(sorted(results), [200, 200])
        self.assertEqual(peak[0], 1)
        self.assertEqual(self.call(port, "POST", "/analyze", JPEG)[0], 200)  # places are given back

    def test_a_failed_analysis_gives_its_place_back(self):
        def crash(raw, total):
            raise RuntimeError("x")
        port = self.start(crash, queue=0)
        for _ in range(3):
            self.assertEqual(self.call(port, "POST", "/analyze", JPEG)[0], 500)

    def test_nothing_about_the_photo_is_logged(self):
        port = self.start(lambda raw, total: {"ingredients": [{"id": "secretsoup"}]})
        with self.assertLogs("platepal-food-model", level="DEBUG") as logs:
            service.LOG.info("start")
            self.call(port, "POST", "/analyze?total_grams=222", JPEG)
        text = "\n".join(logs.output)
        self.assertNotIn("secretsoup", text)
        self.assertNotIn("222", text)

    def test_the_service_source_stays_inside_its_limits(self):
        source = Path(service.__file__).read_text(encoding="utf-8")
        self.assertNotRegex(source, r"(?m)^(import|from) (torch|PIL|numpy)")
        self.assertIn('HF_HUB_OFFLINE', source)
        self.assertEqual(service.HOST, "127.0.0.1")
        self.assertEqual(service.MAX_PIXELS, 40_000_000)


if __name__ == "__main__":
    unittest.main()
