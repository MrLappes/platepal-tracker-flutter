import hashlib
import json
import secrets
import sqlite3
import time
import unittest
from datetime import timedelta

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from cryptography.hazmat.primitives import serialization

from base import ServerTestCase
import platepal_link as pl

KEY = Ed25519PrivateKey.generate()
PUBLIC = pl.b64u_encode(KEY.public_key().public_bytes(
    serialization.Encoding.Raw, serialization.PublicFormat.Raw))
SUB = hashlib.sha256(b"firebase-uid-1").hexdigest()
SUB2 = hashlib.sha256(b"firebase-uid-2").hexdigest()


def mint(action, sub=SUB, ttl=120, key=KEY, **claims):
    """Mirror of the Firebase function (functions/tracker_link.js)."""
    now = int(time.time())
    body = {"v": 1, "aud": "platepal-tracker", "act": action, "sub": sub,
            "jti": pl.b64u_encode(secrets.token_bytes(18)), "iat": now, "exp": now + ttl, **claims}
    payload = json.dumps(body, separators=(",", ":")).encode()
    return pl.b64u_encode(payload) + "." + pl.b64u_encode(key.sign(pl.TOKEN_DOMAIN + payload))


def item(**over):
    base = {"ref": "plate_abc123", "role": "joined", "name": "Curry",
            "description": "Mild", "ingredients": ["Rice", "Chickpeas"], "plate_date": "2026-12-24"}
    base.update(over)
    return base


class LinkBase(ServerTestCase):
    ENV_EXTRA = {"PLATEPAL_TRACKER_LINK_PUBLIC_KEY": PUBLIC}

    def start_link(self, token):
        verifier = pl.b64u_encode(secrets.token_bytes(32))
        status, body = self.req("POST", "/v1/link/start",
                                {"challenge": pl.pkce_challenge(verifier)}, token=token)
        self.assertEqual(status, 200, body)
        return body["link_id"], verifier

    def link(self, email="a@example.com", sub=SUB):
        token = self.register_account(email)
        lid, verifier = self.start_link(token)
        challenge = pl.pkce_challenge(verifier)
        status, body = self.req("POST", "/v1/link/complete",
                                {"token": mint("link", sub, lid=lid, c=challenge)})
        self.assertEqual(status, 200, body)
        status, body = self.req("POST", "/v1/link/confirm",
                                {"link_id": lid, "verifier": verifier}, token=token)
        self.assertEqual(status, 200, body)
        return token

    def push(self, it, sub=SUB, **claims):
        return self.req("POST", "/v1/inbox/push",
                        {"token": mint("push", sub, h=pl.item_hash(it), **claims), "item": it})


class HashVectorTests(unittest.TestCase):
    def test_item_hash_matches_the_firebase_function(self):
        # Same vector as functions/test/tracker_link.test.js.
        it = {"ref": "r", "role": "joined", "name": "Süß 🍮", "description": "a\nb",
              "ingredients": ["x", "y"], "plate_date": "2026-12-24"}
        self.assertEqual(pl.item_hash(it),
                         "702ef4108757c9bf9a8ea29adc2ea26486fd20a54f19c5c2856d41b2eedb7f81")


class HandshakeTests(LinkBase):
    def test_full_handshake_and_status(self):
        token = self.register_account("a@example.com")
        self.assertEqual(self.req("GET", "/v1/link", token=token)[1],
                         {"available": True, "linked": False, "since": None, "pending": False})
        lid, verifier = self.start_link(token)
        self.assertTrue(self.req("GET", "/v1/link", token=token)[1]["pending"])
        status, hint = self.req("GET", f"/v1/link/hint?lid={lid}")
        self.assertEqual(status, 200)
        self.assertEqual(hint["masked_email"], "a\u2022\u2022\u2022@example.com")
        challenge = pl.pkce_challenge(verifier)
        self.assertEqual(self.req("POST", "/v1/link/complete",
                                  {"token": mint("link", lid=lid, c=challenge)})[0], 200)
        self.assertEqual(self.req("POST", "/v1/link/confirm",
                                  {"link_id": lid, "verifier": verifier}, token=token)[0], 200)
        status = self.req("GET", "/v1/link", token=token)[1]
        self.assertTrue(status["linked"])
        with sqlite3.connect(self.app.db_path) as conn:
            rows = conn.execute("SELECT pf_sub FROM platepal_links").fetchall()
        self.assertEqual(rows, [(SUB,)])

    def test_unavailable_without_key(self):
        self.app._link_key = None
        token = self.register_account("a@example.com")
        self.assertEqual(self.req("GET", "/v1/link", token=token)[1]["available"], False)
        self.assertEqual(self.req("POST", "/v1/link/start", {"challenge": "A" * 43}, token=token)[0], 503)

    def test_requires_account_and_valid_challenge(self):
        self.assertEqual(self.req("POST", "/v1/link/start", {"challenge": "A" * 43})[0], 401)
        token = self.register_account("a@example.com")
        for bad in ({}, {"challenge": "short"}, {"challenge": 5}, {"challenge": "!" * 43}):
            self.assertEqual(self.req("POST", "/v1/link/start", bad, token=token)[0], 400, bad)

    def test_wrong_verifier_cannot_confirm(self):
        token = self.register_account("a@example.com")
        lid, verifier = self.start_link(token)
        self.req("POST", "/v1/link/complete",
                 {"token": mint("link", lid=lid, c=pl.pkce_challenge(verifier))})
        other = pl.b64u_encode(secrets.token_bytes(32))
        self.assertEqual(self.req("POST", "/v1/link/confirm",
                                  {"link_id": lid, "verifier": other}, token=token)[0], 403)
        self.assertFalse(self.req("GET", "/v1/link", token=token)[1]["linked"])

    def test_other_tracker_account_cannot_confirm(self):
        token = self.register_account("a@example.com")
        thief = self.register_account("b@example.com")
        lid, verifier = self.start_link(token)
        self.req("POST", "/v1/link/complete",
                 {"token": mint("link", lid=lid, c=pl.pkce_challenge(verifier))})
        self.assertEqual(self.req("POST", "/v1/link/confirm",
                                  {"link_id": lid, "verifier": verifier}, token=thief)[0], 404)

    def test_confirm_before_platepal_is_pending(self):
        token = self.register_account("a@example.com")
        lid, verifier = self.start_link(token)
        self.assertEqual(self.req("POST", "/v1/link/confirm",
                                  {"link_id": lid, "verifier": verifier}, token=token)[0], 409)

    def test_complete_rejects_wrong_challenge_and_second_completion(self):
        token = self.register_account("a@example.com")
        lid, verifier = self.start_link(token)
        wrong = pl.pkce_challenge("x" * 43)
        self.assertEqual(self.req("POST", "/v1/link/complete",
                                  {"token": mint("link", lid=lid, c=wrong)})[0], 404)
        good = pl.pkce_challenge(verifier)
        self.assertEqual(self.req("POST", "/v1/link/complete",
                                  {"token": mint("link", lid=lid, c=good)})[0], 200)
        self.assertEqual(self.req("POST", "/v1/link/complete",
                                  {"token": mint("link", SUB2, lid=lid, c=good)})[0], 404)
        self.assertEqual(self.req("GET", f"/v1/link/hint?lid={lid}")[0], 404)

    def test_token_replay_is_rejected(self):
        token = self.register_account("a@example.com")
        lid, verifier = self.start_link(token)
        tok = mint("link", lid=lid, c=pl.pkce_challenge(verifier))
        self.assertEqual(self.req("POST", "/v1/link/complete", {"token": tok})[0], 200)
        status, body = self.req("POST", "/v1/link/complete", {"token": tok})
        self.assertEqual((status, body["error"]["code"]), (401, "platepal_link_bad_token"))

    def test_bad_tokens(self):
        token = self.register_account("a@example.com")
        lid, verifier = self.start_link(token)
        c = pl.pkce_challenge(verifier)
        stranger = Ed25519PrivateKey.generate()
        good = mint("link", lid=lid, c=c)
        payload, sig = good.split(".")
        tampered = pl.b64u_encode(json.dumps({**json.loads(pl.b64u_decode(payload)), "sub": SUB2},
                                             separators=(",", ":")).encode()) + "." + sig
        cases = {
            "foreign key": mint("link", lid=lid, c=c, key=stranger),
            "wrong action": mint("push", lid=lid, c=c),
            "expired": mint("link", ttl=-5, lid=lid, c=c),
            "too long lived": mint("link", ttl=3600, lid=lid, c=c),
            "tampered": tampered,
            "no dot": "abc",
            "garbage": "a.b",
        }
        for label, tok in cases.items():
            status, body = self.req("POST", "/v1/link/complete", {"token": tok})
            self.assertEqual(status, 401, label)
        self.assertEqual(self.req("POST", "/v1/link/complete", {"token": 5})[0], 401)
        self.assertEqual(self.req("POST", "/v1/link/complete", {"token": mint("link", lid=lid, c=c)})[0], 200)

    def test_expired_attempt(self):
        token = self.register_account("a@example.com")
        lid, verifier = self.start_link(token)
        with sqlite3.connect(self.app.db_path) as conn:
            conn.execute("UPDATE platepal_link_attempts SET expires_at='2000-01-01T00:00:00Z'")
        self.assertEqual(self.req("GET", f"/v1/link/hint?lid={lid}")[0], 404)
        self.assertEqual(self.req("POST", "/v1/link/complete",
                                  {"token": mint("link", lid=lid, c=pl.pkce_challenge(verifier))})[0], 404)

    def test_platepal_account_links_to_one_tracker_account(self):
        self.link("a@example.com")
        token = self.register_account("b@example.com")
        lid, verifier = self.start_link(token)
        status, body = self.req("POST", "/v1/link/complete",
                                {"token": mint("link", lid=lid, c=pl.pkce_challenge(verifier))})
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_link_conflict"))

    def test_start_when_already_linked(self):
        token = self.link()
        self.assertEqual(self.req("POST", "/v1/link/start", {"challenge": "A" * 43}, token=token)[0], 409)

    def test_hint_unknown_id_and_rate_limit(self):
        self.assertEqual(self.req("GET", "/v1/link/hint?lid=short")[0], 404)
        self.assertEqual(self.req("GET", "/v1/link/hint")[0], 404)
        for _ in range(40):
            status = self.req("GET", "/v1/link/hint?lid=" + "a" * 32)[0]
        self.assertEqual(status, 429)

    def test_start_rate_limit(self):
        token = self.register_account("a@example.com")
        statuses = [self.req("POST", "/v1/link/start", {"challenge": "A" * 43}, token=token)[0]
                    for _ in range(12)]
        self.assertEqual(statuses[:10], [200] * 10)
        self.assertEqual(statuses[10], 429)


class UnlinkTests(LinkBase):
    def test_tracker_unlink_removes_link_and_inbox(self):
        token = self.link()
        self.assertEqual(self.push(item())[0], 200)
        self.assertEqual(self.req("DELETE", "/v1/link", token=token)[0], 200)
        self.assertFalse(self.req("GET", "/v1/link", token=token)[1]["linked"])
        self.assertEqual(self.req("GET", "/v1/inbox", token=token)[1]["items"], [])
        self.assertEqual(self.push(item())[0], 404)

    def test_platepal_unlink(self):
        token = self.link()
        self.assertEqual(self.push(item())[0], 200)
        self.assertEqual(self.req("POST", "/v1/link/unlink", {"token": mint("unlink")})[0], 200)
        self.assertFalse(self.req("GET", "/v1/link", token=token)[1]["linked"])
        # idempotent for unknown accounts, and one unlink token cannot unlink others
        self.assertEqual(self.req("POST", "/v1/link/unlink", {"token": mint("unlink", SUB2)})[0], 200)

    def test_account_delete_cascades(self):
        token = self.link()
        self.push(item())
        status, _ = self.req("POST", "/v1/auth/delete", {"password": "password123"}, token=token)
        self.assertEqual(status, 200)
        with sqlite3.connect(self.app.db_path) as conn:
            for table in ("platepal_links", "platepal_inbox", "platepal_link_attempts"):
                self.assertEqual(conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0], 0, table)

    def test_export_contains_link_and_inbox(self):
        token = self.link()
        self.push(item())
        status, body = self.req("GET", "/v1/account/export", token=token)
        self.assertEqual(status, 200)
        self.assertTrue(body["platepal_link"]["connected_since"])
        self.assertEqual(body["platepal_link"]["inbox"][0]["name"], "Curry")


class InboxTests(LinkBase):
    def test_push_list_and_ack(self):
        token = self.link()
        self.assertEqual(self.push(item())[0], 200)
        status, body = self.req("GET", "/v1/inbox", token=token)
        self.assertEqual(status, 200)
        (entry,) = body["items"]
        self.assertEqual((entry["name"], entry["role"], entry["plate_date"]), ("Curry", "joined", "2026-12-24"))
        self.assertEqual(entry["ingredients"], ["Rice", "Chickpeas"])
        self.assertEqual(self.req("DELETE", f"/v1/inbox/{entry['id']}", token=token)[0], 200)
        self.assertEqual(self.req("GET", "/v1/inbox", token=token)[1]["items"], [])

    def test_payload_is_encrypted_at_rest(self):
        self.link()
        self.push(item(name="Secret Curry"))
        with sqlite3.connect(self.app.db_path) as conn:
            (raw,) = conn.execute("SELECT payload FROM platepal_inbox").fetchone()
        self.assertNotIn("Secret", raw)

    def test_same_plate_replaces(self):
        token = self.link()
        self.push(item())
        self.push(item(name="Curry v2"))
        items = self.req("GET", "/v1/inbox", token=token)[1]["items"]
        self.assertEqual([i["name"] for i in items], ["Curry v2"])

    def test_inbox_is_per_account(self):
        token = self.link("a@example.com")
        other = self.register_account("b@example.com")
        self.push(item())
        self.assertEqual(self.req("GET", "/v1/inbox", token=other)[1]["items"], [])
        self.assertEqual(len(self.req("GET", "/v1/inbox", token=token)[1]["items"]), 1)
        self.assertEqual(self.req("GET", "/v1/inbox")[0], 401)

    def test_unlinked_sub_is_rejected(self):
        self.link()
        self.assertEqual(self.push(item(), SUB2)[0], 404)

    def test_token_must_match_item(self):
        self.link()
        tok = mint("push", h=pl.item_hash(item()))
        status, _ = self.req("POST", "/v1/inbox/push", {"token": tok, "item": item(name="Other")})
        self.assertEqual(status, 401)
        self.assertEqual(self.req("POST", "/v1/inbox/push", {"item": item()})[0], 401)

    def test_push_replay(self):
        self.link()
        tok = mint("push", h=pl.item_hash(item()))
        self.assertEqual(self.req("POST", "/v1/inbox/push", {"token": tok, "item": item()})[0], 200)
        self.assertEqual(self.req("POST", "/v1/inbox/push", {"token": tok, "item": item()})[0], 401)

    def test_validation_limits(self):
        self.link()
        bad = [item(name=" "), item(name="n" * 101), item(description="d" * 501),
               item(ingredients=["i"] * 51), item(ingredients=["i" * 101]), item(ingredients="x"),
               item(name="a\u202eb"), item(name="a\nb"), item(ref="bad ref"), item(role="owner"),
               item(plate_date="tomorrow"), item(ingredients=[1])]
        for it in bad:
            self.assertEqual(self.push(it)[0], 400, it)
        ok = [item(name="n" * 100, description="d" * 500, ingredients=["i" * 100] * 50, ref="r" * 64),
              item(description=None, plate_date=None)]
        for it in ok:
            it = {k: v for k, v in it.items() if v is not None}
            self.assertEqual(self.push(it)[0], 200, it)

    def test_size_cap(self):
        self.link()
        huge = item(ingredients=["日" * 100] * 50, description="日" * 500)
        status, _ = self.push(huge)
        self.assertEqual(status, 413)

    def test_inbox_full_and_daily_limit(self):
        self.link()
        self.app.clock  # clock is real time here
        with sqlite3.connect(self.app.db_path) as conn:
            uid = conn.execute("SELECT user_id FROM platepal_links").fetchone()[0]
            for n in range(pl.INBOX_MAX_ITEMS):
                conn.execute("INSERT INTO platepal_inbox VALUES (?,?,?,?,?,?)",
                             (f"id{n}", uid, f"ref{n}", "2026-01-01T00:00:00Z", "2099-01-01T00:00:00Z", "x"))
        status, body = self.push(item(ref="brandnew"))
        self.assertEqual((status, body["error"]["code"]), (409, "platepal_inbox_full"))

    def test_daily_push_limit(self):
        self.link()
        statuses = [self.push(item(ref=f"p{n}"))[0] for n in range(pl.INBOX_DAILY_PUSHES + 2)]
        self.assertEqual(statuses[pl.INBOX_DAILY_PUSHES - 1], 200)
        self.assertIn(429, statuses[pl.INBOX_DAILY_PUSHES:])

    def test_retention_expires_items(self):
        token = self.link()
        self.push(item())
        with sqlite3.connect(self.app.db_path) as conn:
            conn.execute("UPDATE platepal_inbox SET expires_at='2000-01-01T00:00:00Z'")
        self.assertEqual(self.req("GET", "/v1/inbox", token=token)[1]["items"], [])
        counts = self.app.run_retention()
        self.assertEqual(counts["inbox"], 1)


if __name__ == "__main__":
    unittest.main()
