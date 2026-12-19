# PlatePal Tracker AI backend

Managed OpenRouter proxy, account API and optional online dishes for PlatePal
Tracker. Python 3.12 plus `python3-cryptography` (for AES-256-GCM encrypted
storage of cloud dishes).

## What it does

- **Email/password accounts:** `POST /v1/auth/register` and
  `POST /v1/auth/login` return a random `pptr_…` session token (stored hashed
  in SQLite); `POST /v1/auth/logout` and `GET /v1/auth/me` manage the session.
  Emails are normalized to lowercase and unique. Passwords are stored as
  PBKDF2-HMAC-SHA256 hashes with per-account salt, never plaintext. Registration
  is rate-limited per client IP (default 5/day), failed sign-ins are throttled
  per IP (default 10 failures / 15 min), and password reset requests are
  limited per IP (default 5/hour). The retired anonymous device endpoint
  `/v1/register` returns `410 platepal_login_required`.
- **Account management:** `POST /v1/auth/password` changes the password with
  the current password and rotates session tokens; `POST /v1/auth/password/forgot`
  emails a one-time reset code (30 min TTL) when SMTP is configured;
  `POST /v1/auth/password/reset` sets the new password and invalidates sessions;
  `POST /v1/auth/delete` deletes the account after password confirmation,
  removing the account, sessions, online dishes, shares and usage history.
- **Free monthly usage:** every PlatePal account gets **$2.00 per UTC month**
  by default (`PLATEPAL_TRACKER_FREE_USD`). Pending requests reserve an
  estimated maximum before the upstream call, so concurrent requests cannot
  overspend the budget. Actual cost is computed from OpenRouter's reported
  `usage.cost` or from the cached model pricing (`/api/v1/models`). The
  account's `plan` field is returned for future paid versions.
- **OpenAI-compatible chat:** `POST /v1/chat/completions` accepts the same
  payload as the OpenAI API (messages, images, tools, streaming) and requires a
  signed-in account token. The server substitutes the server-side OpenRouter
  model; only allow-listed models are accepted. When the budget is exhausted it
  returns `402` with code `platepal_budget_exhausted`. The user's own (BYOK)
  API key is never accepted, logged or stored here.
- **Optional online dishes:** `GET /v1/dishes` lists the account's own online
  dishes and dishes shared with its email; `PUT /v1/dishes/<id>` saves a dish
  online (with optional `shared_with` email list); `DELETE /v1/dishes/<id>`
  removes it; `POST /v1/dishes/<id>/share` and `/unshare` add/remove an email
  share. Dish payloads are encrypted at rest with AES-256-GCM (key from
  `PLATEPAL_TRACKER_STORAGE_KEY` or generated `data/storage.key`, 0600) and
  legacy plaintext rows are migrated on startup. Credential
  fields in dish payloads are rejected (`400 platepal_sensitive_field`).
  Sharing targets the PlatePal account with that email; PlatePal Tracker uses
  this simple email-keyed backend for now, matching the email identity of
  Firebase accounts in the PlatePal app.
- **Usage API:** `GET /v1/usage` returns month, limit, used, remaining, reset
  timestamp, plan and the default model for the app UI.
- **Models API:** `GET /v1/models` lists the allowed models.
- **Health:** `GET /healthz` shows whether `OPENROUTER_API_KEY` is configured.
- **No config → clear failure:** without an OpenRouter key, account/usage work
  but chat returns `503 platepal_not_configured`; the app keeps BYOK available.

## Files

- `server.py` — service (stdlib HTTP server + SQLite ledger + OpenRouter proxy, AES-256-GCM via `python3-cryptography`)
- `models.json` — default model, allowed models, cheaper-to-mid evaluation list
- `tools/evaluate_models.py` — upload meal photos to candidate LLMs, compare
  quality/latency/cost and write `results.json` + `report.md`
- `tools/usage_report.py` — read-only monthly usage summary from SQLite
- `tests/test_server.py` — offline backend tests (`python3 -m unittest discover -s tests`)
- `deploy/platepal-tracker-ai.service`, `deploy/README.md` — VPS deployment

## Run locally

```bash
cd ai_backend
OPENROUTER_API_KEY=sk-or-... python3 server.py --host 127.0.0.1 --port 8092
curl http://127.0.0.1:8092/healthz
```

Data is stored in `data/usage.sqlite3` (gitignored). The only non-stdlib
dependency is `python3-cryptography` (Ubuntu package). For password reset emails set
`PLATEPAL_TRACKER_SMTP_HOST` and the other `SMTP_*` variables from
`.env.example`; without SMTP the forgot-password endpoint returns
`503 platepal_mail_unavailable`.

## Model evaluation (once the key and images are available)

```bash
cd ai_backend
OPENROUTER_API_KEY=sk-or-... python3 tools/evaluate_models.py \
  --images /path/to/meal-photos \
  --out eval-runs/2026-12-15
```

The script reads `evaluation_candidates` from `models.json`, fetches live
OpenRouter pricing, sends the same prompt and images to every candidate, and
records latency, token usage, USD cost and each model's answer. Pick the default
from that report and set `PLATEPAL_TRACKER_DEFAULT_MODEL` or `models.json`.

## Notes / limitations

Accounts are email/password only; there is no email verification flow yet.
Password reset depends on SMTP being configured. The registration rate limit
and per-IP ledger make
casual abuse awkward, but real billing/anti-abuse and the paid plan should be
added once the monthly paid tier exists (the app already shows the unlock
button as disabled/coming soon). Online dish images are not uploaded yet: the
backend stores the dish JSON payload; dish photos stay local. Sharing is keyed
by email and matches the same email identity that PlatePal uses with Firebase;
when PlatePal Tracker moves to Firebase, this table can map by email.
