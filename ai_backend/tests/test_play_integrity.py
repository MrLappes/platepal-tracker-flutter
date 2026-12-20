import base64
import json
import tempfile
import time
import unittest
from pathlib import Path

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding, rsa

from base import FakeClient, ServerTestCase
from integrity import (DECODE_URL, DEFAULT_PACKAGE, IntegrityError, PlayIntegrityVerifier,
                       ServiceAccountTokenSource, request_hash_for)
from server import ConfigError, PriceBook, TrackerAIApp

KEY = rsa.generate_private_key(public_exponent=65537, key_size=2048)
PEM = KEY.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8,
                        serialization.NoEncryption()).decode()
SA = {"client_email": "svc@proj.iam.gserviceaccount.com", "private_key": PEM,
      "private_key_id": "kid1", "token_uri": "https://oauth2.example/token"}
BODY = b'{"email":"a@example.com","password":"password123"}'
HASH = request_hash_for(BODY)
NOW = 1_800_000_000.0


def payload(**over):
    p = {"requestDetails": {"requestPackageName": DEFAULT_PACKAGE, "requestHash": HASH,
                            "timestampMillis": str(int(NOW * 1000) - 5000)},
         "appIntegrity": {"appRecognitionVerdict": "PLAY_RECOGNIZED", "packageName": DEFAULT_PACKAGE},
         "deviceIntegrity": {"deviceRecognitionVerdict": ["MEETS_DEVICE_INTEGRITY"]}}
    for key, value in over.items():
        section, _, field = key.partition("__")
        if field:
            p[section] = {**p[section], field: value}
        else:
            p[section] = value
    return p


class FakeGoogle:
    def __init__(self, decoded=None, decode_status=200, token_status=200):
        self.decoded = decoded if decoded is not None else payload()
        self.decode_status = decode_status
        self.token_status = token_status
        self.calls = []

    def __call__(self, url, headers, body):
        self.calls.append((url, headers, body))
        if url == SA["token_uri"]:
            if self.token_status != 200:
                return self.token_status, b"{}"
            return 200, json.dumps({"access_token": "ya29.test", "expires_in": 3600}).encode()
        if self.decode_status != 200:
            return self.decode_status, b"{}"
        return 200, json.dumps({"tokenPayloadExternal": self.decoded}).encode()

    def decode_calls(self):
        return [c for c in self.calls if c[0] != SA["token_uri"]]


class Clock:
    def __init__(self, now=NOW):
        self.now = now

    def __call__(self):
        return self.now


def make(google, clock=None, **kw):
    clock = clock or Clock()
    source = ServiceAccountTokenSource(SA, google, clock)
    return PlayIntegrityVerifier(source, DEFAULT_PACKAGE, google, clock, **kw), clock


class VerifierTests(unittest.TestCase):
    def deny(self, verifier, token="tok", request_hash=HASH, status=403):
        with self.assertRaises(IntegrityError) as ctx:
            verifier.verify(token, 1, request_hash)
        self.assertEqual(ctx.exception.status, status)
        return ctx.exception

    def test_accepts_valid_token(self):
        google = FakeGoogle()
        verifier, _ = make(google)
        verifier.verify("tok", 1, HASH)
        url, headers, body = google.decode_calls()[0]
        self.assertEqual(url, DECODE_URL.format(package=DEFAULT_PACKAGE))
        self.assertEqual(headers["Authorization"], "Bearer ya29.test")
        self.assertEqual(json.loads(body), {"integrity_token": "tok"})

    def test_missing_token_fails_closed(self):
        verifier, _ = make(FakeGoogle())
        self.deny(verifier, token=None)
        self.deny(verifier, token="")

    def test_request_hash_mismatch(self):
        verifier, _ = make(FakeGoogle())
        self.deny(verifier, request_hash=request_hash_for(b"other body"))
        self.deny(verifier, request_hash=None)

    def test_wrong_package(self):
        verifier, _ = make(FakeGoogle(payload(requestDetails__requestPackageName="evil.app")))
        self.deny(verifier)
        verifier, _ = make(FakeGoogle(payload(appIntegrity__packageName="evil.app")))
        self.deny(verifier)

    def test_unrecognized_app(self):
        for verdict in ("UNRECOGNIZED_VERSION", "UNEVALUATED"):
            verifier, _ = make(FakeGoogle(payload(appIntegrity__appRecognitionVerdict=verdict)))
            self.deny(verifier)

    def test_device_integrity(self):
        for verdicts in ([], ["MEETS_BASIC_INTEGRITY"], ["MEETS_VIRTUAL_INTEGRITY"]):
            verifier, _ = make(FakeGoogle(payload(deviceIntegrity__deviceRecognitionVerdict=verdicts)))
            self.deny(verifier)
        verifier, _ = make(FakeGoogle(payload(
            deviceIntegrity__deviceRecognitionVerdict=["MEETS_BASIC_INTEGRITY", "MEETS_DEVICE_INTEGRITY"])))
        verifier.verify("tok", 1, HASH)

    def test_stale_and_future_timestamps(self):
        old = payload(requestDetails__timestampMillis=str(int((NOW - 3600) * 1000)))
        verifier, _ = make(FakeGoogle(old))
        self.deny(verifier)
        future = payload(requestDetails__timestampMillis=str(int((NOW + 3600) * 1000)))
        verifier, _ = make(FakeGoogle(future))
        self.deny(verifier)
        verifier, _ = make(FakeGoogle(payload(requestDetails__timestampMillis="soon")))
        self.deny(verifier)

    def test_replayed_token_rejected_until_expiry(self):
        verifier, clock = make(FakeGoogle())
        verifier.verify("tok", 1, HASH)
        self.deny(verifier)
        verifier.verify("tok2", 1, HASH)

    def test_google_rejects_token(self):
        verifier, _ = make(FakeGoogle(decode_status=400))
        self.deny(verifier)

    def test_google_outage_is_503(self):
        verifier, _ = make(FakeGoogle(decode_status=500))
        self.assertEqual(self.deny(verifier, status=503).code, "platepal_integrity_unavailable")
        verifier, _ = make(FakeGoogle(token_status=500))
        self.assertEqual(self.deny(verifier, status=503).code, "platepal_integrity_unavailable")

    def test_malformed_response(self):
        verifier, _ = make(lambda *a: (200, b"not json"))
        # token endpoint also returns junk here -> unavailable
        self.deny(verifier, status=503)

    def test_access_token_cached_and_refreshed(self):
        google = FakeGoogle()
        verifier, clock = make(google)
        verifier.verify("a", 1, HASH)
        verifier.verify("b", 1, HASH)
        self.assertEqual(len([c for c in google.calls if c[0] == SA["token_uri"]]), 1)
        clock.now += 3600
        google.decoded = payload(requestDetails__timestampMillis=str(int(clock.now * 1000)))
        verifier.verify("c", 1, HASH)
        self.assertEqual(len([c for c in google.calls if c[0] == SA["token_uri"]]), 2)

    def test_jwt_assertion_is_a_valid_rs256_signature(self):
        google = FakeGoogle()
        source = ServiceAccountTokenSource(SA, google, Clock())
        source.access_token()
        form = google.calls[0][2].decode()
        self.assertIn("grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer", form)
        jwt = form.split("assertion=")[1]
        head, claims, sig = jwt.split(".")
        pad = lambda s: s + "=" * (-len(s) % 4)
        self.assertEqual(json.loads(base64.urlsafe_b64decode(pad(head))),
                         {"alg": "RS256", "typ": "JWT", "kid": "kid1"})
        c = json.loads(base64.urlsafe_b64decode(pad(claims)))
        self.assertEqual(c["iss"], SA["client_email"])
        self.assertEqual(c["aud"], SA["token_uri"])
        self.assertEqual(c["scope"], "https://www.googleapis.com/auth/playintegrity")
        self.assertEqual(c["exp"] - c["iat"], 3600)
        KEY.public_key().verify(base64.urlsafe_b64decode(pad(sig)), f"{head}.{claims}".encode(),
                                padding.PKCS1v15(), hashes.SHA256())

    def test_invalid_service_account(self):
        with self.assertRaises(ValueError):
            ServiceAccountTokenSource({"client_email": "x"})


class ConfigTests(unittest.TestCase):
    def test_missing_credentials_refuse_to_start(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaises(ConfigError):
                TrackerAIApp(Path(__file__).resolve().parent.parent, env={
                    "OPENROUTER_API_KEY": "k", "PLATEPAL_TRACKER_DATA_DIR": tmp,
                    "PLATEPAL_TRACKER_PLAY_INTEGRITY": "1"},
                    client=FakeClient(), price_book=PriceBook({}))

    def test_credentials_from_systemd_directory(self):
        with tempfile.TemporaryDirectory() as tmp, tempfile.TemporaryDirectory() as cred:
            Path(cred, "play_integrity_sa.json").write_text(json.dumps(SA))
            app = TrackerAIApp(Path(__file__).resolve().parent.parent, env={
                "OPENROUTER_API_KEY": "k", "PLATEPAL_TRACKER_DATA_DIR": tmp,
                "PLATEPAL_TRACKER_PLAY_INTEGRITY": "1", "CREDENTIALS_DIRECTORY": cred,
                "PLATEPAL_TRACKER_STORAGE_KEY": base64.urlsafe_b64encode(b"k" * 32).decode()},
                client=FakeClient(), price_book=PriceBook({}))
            self.assertIsInstance(app.integrity, PlayIntegrityVerifier)


class EndpointTests(ServerTestCase):
    def setUp(self):
        super().setUp()
        self.google = FakeGoogle()
        self.app.integrity, self.clock = make(self.google, Clock(time.time()))
        self.google.decoded = None

    def _decoded_for(self, body):
        data = json.dumps(body).encode()  # same encoding urllib request uses in req()
        p = payload(requestDetails__requestHash=request_hash_for(data),
                    requestDetails__timestampMillis=str(int(self.clock.now * 1000)))
        self.google.decoded = p

    def test_register_requires_token_when_enabled(self):
        status, body = self.req("POST", "/v1/auth/register", {"email": "a@example.com", "password": "password123"})
        self.assertEqual(status, 403)
        self.assertEqual(body["error"]["code"], "platepal_integrity_failed")

    def test_register_and_login_with_bound_token(self):
        creds = {"email": "a@example.com", "password": "password123"}
        self._decoded_for(creds)
        status, _ = self.req("POST", "/v1/auth/register", creds, headers={"X-PlatePal-Integrity": "t1"})
        self.assertEqual(status, 200)
        self._decoded_for(creds)
        status, _ = self.req("POST", "/v1/auth/login", creds, headers={"X-PlatePal-Integrity": "t2"})
        self.assertEqual(status, 200)

    def test_token_for_other_body_rejected(self):
        self._decoded_for({"email": "x@example.com", "password": "password123"})
        status, body = self.req("POST", "/v1/auth/register",
                                {"email": "a@example.com", "password": "password123"},
                                headers={"X-PlatePal-Integrity": "t1"})
        self.assertEqual(status, 403)

    def test_chat_requires_token_when_enabled(self):
        from integrity import DisabledIntegrityVerifier
        self.app.integrity = DisabledIntegrityVerifier()
        token = self.register_account()
        self.app.integrity = PlayIntegrityVerifierStub()
        chat = {"model": "google/gemini-3.5-flash-lite", "messages": [{"role": "user", "content": "hi"}]}
        status, body = self.req("POST", "/v1/chat/completions", chat, token=token)
        self.assertEqual(status, 403)
        self.assertEqual(body["error"]["code"], "platepal_integrity_failed")
        status, _ = self.req("POST", "/v1/chat/completions", chat, token=token,
                             headers={"X-PlatePal-Integrity": "ok"})
        self.assertEqual(status, 200)

    def test_disabled_by_default_does_not_require_header(self):
        self.setUp_disabled = True
        from integrity import DisabledIntegrityVerifier
        self.app.integrity = DisabledIntegrityVerifier()
        self.register_account()


class PlayIntegrityVerifierStub:
    def verify(self, token, user_id=None, request_hash=None):
        if token != "ok":
            raise IntegrityError(403, "The app could not be verified.")


if __name__ == "__main__":
    unittest.main()
