import subprocess
import unittest
from datetime import timedelta
from pathlib import Path

import social
from base import ShowcaseTestCase

HANDLES_OK = ("abc", "mara_92", "a" * 20)
HANDLES_BAD = ("ab", "a" * 21, "1abc", "Mara", "ma-ra", "ma ra", "admin", "platepal", "tilli",
               "support", "_abc", "", None, 5, "admin\n", "abc\n", "platepal\n", "support\n")
ROOT = Path(__file__).resolve().parent.parent


class HandleTests(unittest.TestCase):
    def test_syntax_table(self):
        for h in HANDLES_OK:
            self.assertEqual(social.validate_handle(h), h)
        for h in HANDLES_BAD:
            with self.assertRaises(ValueError, msg=repr(h)):
                social.validate_handle(h)

    def test_display_name(self):
        self.assertEqual(social.validate_display_name("  Mike "), "Mike")
        self.assertEqual(social.validate_display_name("Zoë 🍝"), "Zoë 🍝")
        blank = ("\u3164", "\u2800", "\u200d", "\ufe0f", "\u2060", "\u00ad", "\u2028", "\u2029",
                 "\U000e0041", "\ufe0e", "\u00a0", "\u0301", " \u3164 ", "\u200d\u200d",
                 "a\u2028b", "a\u00adb", "a\U000e0041", "\u200da", "a\u200d", "a\u200d\u200db",
                 "a\ufe0eb")
        for ok in ("Zoe\u0301", "\U0001f468\U0001f3fd\u200d\U0001f373", "\u2764\ufe0f\u200d\U0001f525",
                   "\U0001f469\u200d\U0001f469\u200d\U0001f467 Fam", "\u2764\ufe0f", "Mara Lee"):
            self.assertEqual(social.validate_display_name(ok), ok)
        for bad in ("", "   ", "x" * 31, "a\u202eb", "a\nb", None, 3) + blank:
            with self.assertRaises(ValueError, msg=repr(bad)):
                social.validate_display_name(bad)

    def test_reserved_list_ships_with_the_code(self):
        path = ROOT / "wordlists" / "reserved_handles.txt"
        self.assertTrue(path.is_file())
        ignored = subprocess.run(["git", "check-ignore", "-q", str(path)], cwd=ROOT).returncode
        self.assertEqual(ignored, 1, "wordlists/reserved_handles.txt must not be gitignored")
        words = set(path.read_text().split())
        for word in ("admin", "administrator", "platepal", "plate_pal", "tilli", "support", "help",
                     "moderator", "mod", "team", "official", "system", "root", "everyone",
                     "recipes", "tracker"):
            self.assertIn(word, words)

    def test_missing_reserved_list_fails_closed(self):
        original = social.RESERVED_PATH
        social.RESERVED_PATH = ROOT / "wordlists" / "does_not_exist.txt"
        social._reserved_cache = None
        try:
            with self.assertRaises(RuntimeError):
                social.validate_handle("mara_92")
        finally:
            social.RESERVED_PATH = original
            social._reserved_cache = None


class LocalePatternTests(unittest.TestCase):
    def test_trailing_newline_is_not_a_locale(self):
        self.assertTrue(social._LOCALE_RE.fullmatch("en"))
        self.assertTrue(social._LOCALE_RE.fullmatch("pt-BR"))
        self.assertIsNone(social._LOCALE_RE.fullmatch("en\n"))


class ProfileTests(ShowcaseTestCase):
    def body(self, **over):
        body = {"handle": "mike", "display_name": "Mike", "avatar": "tilli-1", "locale": "en",
                "rules_version": social.RULES_VERSION, "age_16": True}
        body.update(over)
        return body

    def put(self, token, **over):
        return self.req("PUT", "/v1/social/profile", self.body(**over), token=token)

    def admin_bearer(self, email="admin@example.com"):
        bearer, _ = self.make_admin(email)
        return bearer

    def test_me_before_joining(self):
        token = self.register_account("a@example.com")
        status, me = self.req("GET", "/v1/social/me", token=token)
        self.assertEqual(status, 200)
        self.assertEqual(me, {"joined": False, "can_join": False, "can_submit": False,
                              "submissions": "admin", "rules_version": social.RULES_VERSION,
                              "showcase_preview": False, "can_view_showcase": True})

    def test_me_tells_an_admin_that_joining_is_open(self):
        token = self.admin_bearer()
        _, me = self.req("GET", "/v1/social/me", token=token)
        self.assertEqual((me["joined"], me["can_join"], me["can_submit"]), (False, True, False))

    def test_join_helper(self):
        token = self.admin_bearer()
        me = self.join(token, "mara_92", "Mara")
        self.assertEqual(me["profile"]["handle"], "mara_92")
        self.assertEqual(me["profile"]["display_name"], "Mara")

    def test_newline_handle_and_locale_are_refused_over_http(self):
        token = self.admin_bearer()
        for over in ({"handle": "abc\n"}, {"handle": "admin\n"}, {"locale": "en\n"}):
            status, body = self.put(token, **over)
            self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_profile"), over)
        self.assertEqual(self.count("authors"), 0)

    def test_me_needs_a_login(self):
        self.assertEqual(self.req("GET", "/v1/social/me")[0], 401)

    def test_admin_joins_and_can_submit(self):
        token = self.admin_bearer()
        status, me = self.put(token)
        self.assertEqual(status, 200, me)
        self.assertEqual(me["profile"], {"handle": "mike", "display_name": "Mike",
                                         "avatar": "tilli-1", "public_id": "mike"})
        self.assertTrue(me["joined"] and me["can_submit"])
        self.assertEqual(self.req("GET", "/v1/social/me", token=token)[1], me)
        with self.app._connect() as conn:
            row = conn.execute("SELECT * FROM authors").fetchone()
        self.assertEqual(row["kind"], "tracker")
        self.assertIsNone(row["public_name"])
        self.assertIsNone(row["public_avatar"])
        self.assertEqual(row["rules_version"], social.RULES_VERSION)

    def test_non_admin_cannot_join_in_the_slice(self):
        token = self.register_account("a@example.com")
        self.verify("a@example.com")
        status, body = self.put(token)
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_showcase_paused"))
        self.assertEqual(self.count("authors"), 0)

    def test_unconfirmed_admin_enrolment_does_not_count(self):
        token = self.register_account("pending@example.com")
        self.verify("pending@example.com")
        self.app.admin_enroll("pending@example.com")  # enrolled, never signed in with a code
        status, body = self.put(token)
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_showcase_paused"))
        self.assertEqual(self.count("authors"), 0)
        # an author row that exists anyway still cannot submit while TOTP is unconfirmed
        with self.app._connect() as conn:
            uid = conn.execute("SELECT id FROM users").fetchone()["id"]
            self.assertFalse(self.app._can_submit(conn, uid))

    def test_confirming_totp_unlocks_joining(self):
        token = self.register_account("pending@example.com")
        self.verify("pending@example.com")
        self.app.admin_enroll("pending@example.com")
        with self.app._connect() as conn:
            conn.execute("UPDATE admin_accounts SET totp_confirmed_at=?", ("2026-12-22T12:00:00Z",))
            conn.commit()
        self.assertEqual(self.put(token)[0], 200)

    def test_join_needs_verified_email_rules_and_age(self):
        token = self.register_account("a@example.com")
        self.verify("a@example.com")
        self.app.admin_enroll("a@example.com")
        with self.app._connect() as conn:
            conn.execute("UPDATE admin_accounts SET totp_confirmed_at='2026-12-22T12:00:00Z'")
            conn.execute("UPDATE users SET email_verified_at=NULL")
            conn.commit()
        status, body = self.put(token)
        self.assertEqual((status, body["error"]["code"]), (403, "platepal_email_unverified"))
        self.verify("a@example.com")
        for over in ({"rules_version": "old"}, {"age_16": False}, {"age_16": "true"},
                     {"rules_version": None}):
            status, body = self.put(token, **over)
            self.assertEqual((status, body["error"]["code"]), (403, "platepal_rules_required"), over)
        body = self.body()
        del body["age_16"]
        status, err = self.req("PUT", "/v1/social/profile", body, token=token)
        self.assertEqual((status, err["error"]["code"]), (403, "platepal_rules_required"))
        self.assertEqual(self.count("authors"), 0)
        self.assertEqual(self.put(token)[0], 200)

    def test_bad_fields_are_refused(self):
        token = self.admin_bearer()
        for over in ({"handle": "Ab"}, {"handle": "admin"}, {"display_name": ""},
                     {"avatar": "tilli-9"}, {"avatar": None}, {"locale": "x" * 20}):
            status, body = self.put(token, **over)
            self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_profile"), over)
        self.assertEqual(self.req("PUT", "/v1/social/profile", None, token=token)[0], 400)
        self.assertEqual(self.count("authors"), 0)

    def test_one_author_per_account_and_public_id_is_the_handle(self):
        token = self.admin_bearer()
        self.put(token)
        status, me = self.put(token, display_name="Mike M", avatar="tilli-3")
        self.assertEqual(status, 200)
        self.assertEqual(me["profile"]["display_name"], "Mike M")
        self.assertEqual(self.count("authors"), 1)
        self.assertEqual(self.count("social_profiles"), 1)
        with self.app._connect() as conn:
            row = conn.execute("SELECT a.public_id, p.handle FROM authors a "
                               "JOIN social_profiles p ON p.author_id=a.id").fetchone()
        self.assertEqual((row["public_id"], row["handle"]), ("mike", "mike"))

    def test_handle_is_unique(self):
        first = self.admin_bearer("one@example.com")
        self.assertEqual(self.put(first)[0], 200)
        second, _ = self.make_admin("two@example.com")
        status, body = self.put(second)
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_handle_taken"))
        self.assertEqual(self.count("authors"), 1)
        self.assertEqual(self.put(second, handle="mike2")[0], 200)
        with self.app._connect() as conn:  # age the last handle change instead of the session
            conn.execute("UPDATE social_profiles SET handle_changed_at='2026-01-01T00:00:00Z'")
            conn.commit()
        status, body = self.put(second, handle="mike")  # changing onto a taken handle
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_handle_taken"))

    def test_handle_change_within_30_days_is_refused(self):
        token = self.admin_bearer()
        self.put(token)
        status, body = self.put(token, handle="mike_2")
        self.assertEqual((status, body["error"]["code"]), (400, "platepal_bad_profile"))
        self.now += timedelta(days=29)
        self.assertEqual(self.put(token, handle="mike_2")[0], 400)
        self.now += timedelta(days=2)
        status, me = self.put(token, handle="mike_2")
        self.assertEqual(status, 200, me)
        self.assertEqual(me["profile"]["public_id"], "mike_2")
        self.assertEqual(self.put(token, handle="mike_3")[0], 400)  # the clock restarts

    def test_leaving_keeps_the_account(self):
        token = self.admin_bearer()
        self.put(token)
        status, me = self.req("DELETE", "/v1/social/profile", token=token)
        self.assertEqual(status, 200)
        self.assertFalse(me["joined"])
        self.assertEqual(self.count("authors"), 0)
        self.assertEqual(self.count("social_profiles"), 0)
        self.assertEqual(self.req("GET", "/v1/auth/me", token=token)[0], 200)
        self.assertEqual(self.req("DELETE", "/v1/social/profile", token=token)[1]["joined"], False)

    def test_deleting_the_account_deletes_the_author(self):
        token = self.admin_bearer()
        self.put(token)
        self.assertEqual(self.req("POST", "/v1/auth/delete", {"password": "password123"},
                                  token=token)[0], 200)
        self.assertEqual(self.count("authors"), 0)
        self.assertEqual(self.count("social_profiles"), 0)

    def test_require_author(self):
        token = self.admin_bearer()
        with self.assertRaises(self.app.APIError) as ctx:
            self.app._require_author(token)
        self.assertEqual((ctx.exception.status, ctx.exception.code), (403, "platepal_profile_required"))
        self.put(token)
        user, author = self.app._require_author(token)
        self.assertEqual((user["email"], author["public_id"]), ("admin@example.com", "mike"))


if __name__ == "__main__":
    unittest.main()
