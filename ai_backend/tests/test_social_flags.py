import unittest

from base import ServerTestCase, ShowcaseTestCase, make_app
from server import ConfigError


class SocialOffTests(ServerTestCase):
    def test_social_routes_do_not_exist_when_off(self):
        for path in ("/v1/social/me", "/v1/showcase/posts", "/v1/admin/queue"):
            self.assertEqual(self.req("GET", path)[1]["error"]["code"], "platepal_not_found")


class SubmissionsGuardTests(unittest.TestCase):
    def test_all_is_refused_in_the_launch_slice(self):
        with self.assertRaises(ConfigError):
            make_app({"PLATEPAL_TRACKER_SOCIAL": "showcase"})  # default is all
        make_app({"PLATEPAL_TRACKER_SOCIAL": "showcase",
                  "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS": "admin"})  # starts

    def test_unknown_values_are_config_errors(self):
        for key, value in (("PLATEPAL_TRACKER_SOCIAL", "on"),
                           ("PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS", "none")):
            with self.assertRaises(ConfigError):
                make_app({"PLATEPAL_TRACKER_SOCIAL": "showcase",
                          "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS": "admin", key: value})


class ShowcaseSwitchTests(ShowcaseTestCase):
    ENV_EXTRA = {**ShowcaseTestCase.ENV_EXTRA, "PLATEPAL_TRACKER_SHOWCASE": "off"}

    def test_public_endpoints_answer_503(self):
        status, body = self.req("GET", "/v1/showcase/posts")
        self.assertEqual((status, body["error"]["code"]), (503, "platepal_showcase_off"))


class PublicHeadersTests(ShowcaseTestCase):
    def test_public_json_is_cacheable_and_others_are_not(self):
        _, headers, _ = self.raw("GET", "/v1/showcase/posts")
        self.assertEqual(headers["Cache-Control"], "public, max-age=60")
        _, headers, _ = self.raw("GET", "/v1/admin/queue")
        self.assertEqual(headers["Cache-Control"], "no-store")


class CorsTests(ShowcaseTestCase):
    def test_site_origin_allowed_on_showcase_prefixes_only(self):
        self.assertTrue(self.app.cors_allows("https://plate-pal.de", "/v1/showcase/posts"))
        self.assertTrue(self.app.cors_allows("https://www.plate-pal.de", "/v1/admin/login"))
        self.assertFalse(self.app.cors_allows("https://plate-pal.de", "/v1/social/me"))
        self.assertFalse(self.app.cors_allows("https://evil.example", "/v1/showcase/posts"))


class SealTests(ShowcaseTestCase):
    def test_seal_binds_to_aad(self):
        blob = self.app._seal(b"x", "media:a:card")
        self.assertEqual(self.app._open(blob, "media:a:card"), b"x")
        with self.assertRaises(Exception):
            self.app._open(blob, "media:b:card")

    def test_text_round_trip_and_prefix(self):
        value = self.app._seal_text("hallo", "post:abc")
        self.assertTrue(value.startswith("enc:v2:"))
        self.assertEqual(self.app._open_text(value, "post:abc"), "hallo")
        with self.assertRaises(Exception):
            self.app._open_text(value, "post:other")


class FixturesTests(ShowcaseTestCase):
    def test_helpers(self):
        self.register_account("a@example.com")
        self.verify("a@example.com")
        self.assertEqual(self.count("users", "email_verified_at IS NOT NULL"), 1)
        self.assertIs(self.app.mailer, self.mailer)
        self.assertEqual(self.app.clock(), self.now)


if __name__ == "__main__":
    unittest.main()
