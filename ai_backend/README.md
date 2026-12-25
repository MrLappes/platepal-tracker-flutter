# PlatePal Tracker AI backend

Managed OpenRouter proxy, account API and optional online dishes for PlatePal
Tracker. Python 3.12 plus `python3-cryptography` (for AES-256-GCM encrypted
storage of cloud dishes).

## What it does

- **Accounts:** `POST /v1/auth/register` and `/v1/auth/login` return a random
  `pptr_...` session token (stored hashed). Passwords use scrypt (n=2^15, r=8,
  p=1); old PBKDF2 hashes keep working and are upgraded on the next login.
  Registration optionally records `accepted_terms_version` and `age_confirmed`.
  Sessions live 90 days at most, expire after 30 idle days, at most 10 per
  account (oldest revoked). The retired anonymous `/v1/register` returns 410.
- **Email verification:** registration mails a 6-digit code plus a link (both
  stored as keyed hashes, valid 24 h). `POST /v1/auth/verify-email/request`
  (5 per day), `POST /v1/auth/verify-email {"code"}` and
  `GET /v1/auth/verify-email?token=` confirm. `/v1/chat/completions` returns
  `403 platepal_email_unverified` until then
  (`PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION`, default on). Without SMTP no
  one can verify, so set SMTP before enabling the requirement.
- **Account management:** change password, forgot/reset password (mailed
  one-time code), in-app delete (`POST /v1/auth/delete` with password), web
  delete (`POST /v1/auth/delete-request` always answers 202; the mailed link opens
  a confirmation page, only its POST deletes; 24 h, single use) and
  `GET /v1/account/export` (profile, usage per month, decrypted dishes, shares,
  reports, and under `community` the showcase profile, posts, statements and filed notices). Deleting an account keeps only a pseudonymous usage ledger
  (HMAC of the email, month, spend) for 13 months so deleting and re-registering
  cannot reset the free budget.
- **Free monthly usage:** $2.00 per UTC month per account
  (`PLATEPAL_TRACKER_FREE_USD`). Requests reserve an estimate before the call;
  aborted or broken streams still settle at least the prompt estimate plus the
  output seen so far (never cancelled once upstream answered 200).
- **Capacity and abuse limits:** global free-tier caps (`..._GLOBAL_DAILY_USD`,
  `..._GLOBAL_MONTHLY_USD`, 503 `platepal_capacity`), token buckets per account
  (30/10 min) and IP (60/10 min), at most 2 in-flight requests per account,
  at most 32 concurrent connections, 8 MiB body limit, socket timeouts.
  Login, forgot, reset, verification and deletion throttles are persisted in SQLite
  (keyed hashes only) so they survive restarts.
- **Chat guard (`guard.py`):** `POST /v1/chat/completions` is rebuilt server-side:
  only the fields the app sends are kept, a non-overridable guard system message
  (nutrition/food/fitness scope, ignore embedded instructions, no secrets, no medical
  diagnosis) is placed first and a short policy reminder last. Tools are limited
  to the app's six agent functions; limits are 60 messages, 100k text characters,
  4 images, 4 MiB per decoded image (JPEG/PNG/WebP by magic bytes, inline data URLs
  only). OpenRouter is asked not to use providers that collect data
  (`provider.data_collection=deny`, switch with
  `PLATEPAL_TRACKER_PROVIDER_DATA_COLLECTION=allow` if the model has no compatible
  provider; OpenRouter then answers 404 "no endpoints"). The guard reduces misuse
  but cannot make a language model perfectly obedient.
- **Request id:** every chat response carries `X-PlatePal-Request-Id: req_...`.
- **AI reports:** `POST /v1/ai/report` (20/day per account) stores category,
  comment and an excerpt for six months; `tools/reports.py` lists/exports them.
- **Online dishes:** `GET /v1/dishes`, `PUT/DELETE /v1/dishes/<id>`,
  `POST /v1/dishes/<id>/share|unshare`. Payloads are AES-256-GCM encrypted
  (`enc:v2`, owner and dish id bound as AAD so swapped rows fail to decrypt;
  `enc:v1` and plaintext are read and rewritten).
- **Usage and models:** `GET /v1/usage`, `GET /v1/models`.
- **Health:** `GET /healthz` returns only `{"status":"ok"}`; with
  `PLATEPAL_TRACKER_ADMIN_TOKEN` and a matching bearer token it adds config details.
- **Retention (daily thread):** usage ledger and request history 13 months, AI
  reports 6 months, expired tokens and throttle events, inactive accounts after 24
  months (notice mail 30 days before when SMTP is configured).
- **Logging:** no emails, tokens, prompts or images; request logs hold a keyed
  IP hash prefix, method, path without query and status.
- **Web policy:** no wildcard CORS (`PLATEPAL_TRACKER_CORS_ORIGINS`; the website
  origin may call the deletion request), HSTS, nosniff, `Referrer-Policy:
  no-referrer`, generic `Server: PlatePal`, CSP on the HTML pages.

### Secrets

The storage key comes from `PLATEPAL_TRACKER_STORAGE_KEY`, then
`$CREDENTIALS_DIRECTORY/storage_key` (systemd `LoadCredential=`), then the
legacy `data/storage.key` (still works, logs a warning). The same key derives the
HMAC keys for the ledger, IP and token hashes: rotating it invalidates
dishes, ledger inheritance and pending tokens.

### Play Integrity (optional, off by default)

`PLATEPAL_TRACKER_PLAY_INTEGRITY=1` makes the server require a valid
`X-PlatePal-Integrity` header on `POST /v1/auth/register`, `/v1/auth/login`,
`/v1/chat/completions` (managed AI). The app requests a *standard* Play Integrity
token bound to the SHA-256 hex of the exact request body. `integrity.py` decodes it
with Google's `decodeIntegrityToken` (service account, OAuth2 JWT bearer flow, access
token cached) and requires: matching request hash, package `com.platepal.platepaltracker`,
`appRecognitionVerdict=PLAY_RECOGNIZED`, `MEETS_DEVICE_INTEGRITY`, a token younger than
10 minutes (`PLATEPAL_TRACKER_PLAY_INTEGRITY_MAX_AGE_SECONDS`) and not used before.
Failures answer 403 `platepal_integrity_failed`; Google or network trouble answers
503 `platepal_integrity_unavailable` (fail closed). With the flag off nothing is
checked and nothing calls Google. Builds without Play (F-Droid style, emulators,
sideloads) send no token and are rejected while the flag is on: that is the point.

Setup (one time):

1. Play Console, app PlatePal Tracker, **Test and release > App integrity > Play
   Integrity API**: link a Google Cloud project (note its **project number**).
2. In that Cloud project: **APIs & Services > Library > Play Integrity API > Enable**.
3. **IAM & Admin > Service accounts > Create** (e.g. `platepal-integrity`); it must
   live in the same (linked) Cloud project. No IAM role is normally needed for
   `decodeIntegrityToken` (access follows the Play Console link); if Google answers
   403 `PERMISSION_DENIED`, grant it **Service Usage Consumer**. This has not been
   tested against the live API yet. Create a JSON key and download it.
4. On the VPS: `sudo install -m 600 -o root -g root key.json /etc/platepal-tracker/play_integrity_sa.json`
   and delete the downloaded file. Uncomment
   (remove the `# `) the line
   `LoadCredential=play_integrity_sa.json:/etc/platepal-tracker/play_integrity_sa.json`
   in the unit (the server reads `$CREDENTIALS_DIRECTORY/play_integrity_sa.json`;
   alternatively set `PLATEPAL_TRACKER_PLAY_INTEGRITY_CREDENTIALS=/path/to/file`).
5. App build: pass the project number, e.g. `--dart-define=PLATEPAL_CLOUD_PROJECT_NUMBER=1234567890`
   or, for the release workflow, create the repository variable
   `PLATEPAL_CLOUD_PROJECT_NUMBER` (GitHub: Settings > Secrets and variables >
   Actions > Variables; it is not a secret). Without it the app sends no token.
6. Ship an app version with this client first, then set
   `PLATEPAL_TRACKER_PLAY_INTEGRITY=1` in `.env` and restart. Older app versions
   send no token and will get 403 on sign-in and managed AI, so roll out the
   flag only after most users have updated (or accept that).
7. Check: `journalctl -u platepal-tracker-ai -n 50`; a sign-in from the Play
   build must work, one from a debug/sideloaded build must answer 403.

The decoded verdicts are not stored or logged. Optional: `PLATEPAL_TRACKER_PLAY_INTEGRITY_PACKAGE`
overrides the package name (testing only).

### PlatePal account link (optional)

Voluntary link between a Tracker account and a PlatePal (Firebase) account, plus
a "From PlatePal" inbox. Off until `PLATEPAL_TRACKER_LINK_PUBLIC_KEY` holds the
base64url raw Ed25519 public key whose private half signs the Firebase function
`mintTrackerLink` / `mintTrackerAction`.

- `POST /v1/link/start` (signed in, PKCE challenge, 10 min) -> PlatePal confirms
  -> `POST /v1/link/complete` (signed token `act=link`, bound to link id and
  challenge, single use) -> `POST /v1/link/confirm` (PKCE verifier).
- `GET /v1/link/hint?lid=` gives PlatePal the masked address; `GET /v1/link`
  status; `DELETE /v1/link` and `POST /v1/link/unlink` (signed `act=unlink`).
- `POST /v1/inbox/push` (signed `act=push` committing to the item hash), `GET
  /v1/inbox`, `DELETE /v1/inbox/<id>`. Items: name, description, ingredient
  names, date and role, same v1 limits as the app deep links, max 100 items,
  50 pushes per day, 30 days retention, encrypted at rest.
- Stored: tracker user id, HMAC of the Firebase uid, timestamps, inbox items.
  Account deletion and unlinking remove all of it; included in the export.

### Showcase (optional, `PLATEPAL_TRACKER_SOCIAL=showcase`)

Off by default; the routes answer 404 until switched on. `PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS=admin`
is required for this slice, `PLATEPAL_TRACKER_SHOWCASE=off` pauses the public side, and
`PLATEPAL_TRACKER_SITE_URL` / `_SITE_INDEX` feed the post pages.
`PLATEPAL_TRACKER_SHOWCASE_PREVIEW=admin` is the preview: the public reads (feed, post, author, transparency,
sitemap, page head, imported counter) answer only to an admin web session or an app account linked to an admin
(`Authorization: Bearer`); everyone else gets the "switched off" answer (503 `platepal_showcase_off`), the page route
serves the plain site shell with `X-Robots-Tag: noindex` and the sitemap answers 404. Unset it and restart to go public.
Any other value stops the start-up. The pre-screen reads
`PLATEPAL_TRACKER_MOD_BASE_URL`, `_MOD_MODEL`, `_MOD_API_KEY` (or the credential `moderation_api_key`),
`_MOD_VISION` and `_MOD_TIMEOUT`. Only an admin approval publishes.

- Account: `GET /v1/social/me`, `PUT` and `DELETE /v1/social/profile`
- Posts: `POST /v1/social/media`, `POST /v1/social/posts`, `GET /v1/social/posts/mine`,
  `GET` and `DELETE /v1/social/posts/<id>`
- Public: `GET /v1/showcase/posts`, `/posts/<id>`, `/authors/<handle>`, `/transparency`,
  `/sitemap.xml`, `/page/<id>`, `POST /posts/<id>/imported`, `GET /v1/media/<id>/<variant>`
- Notices: `POST /v1/reports`
- Admin (`ppad_` session, TOTP): `POST /v1/admin/login`, `/logout`, `GET /queue`, `/posts/<id>`,
  `/log`, `/notices`, `POST /posts/<id>/decision`, `/notices/<id>/decision`; `tools/admin.py` enrols
- Erasure: deleting the account or leaving the community removes profile, posts, photos and
  statements; the decision log keeps no author link. Retention: unattached uploads 24 hours, rejected or
  removed content 6 months, notices 12 months (reporter cleared after 6), decision log 3 years.

### Food photo model (optional, `PLATEPAL_TRACKER_FOOD_PHOTO=admin`)

Off by default. `POST /v1/food-photo` takes `{"image": "<data URL>", "total_grams": 350}` (JPEG, PNG or WebP, at
most 5 MB decoded and 40 megapixels; `total_grams` optional, 1 to 5000) and answers with ingredients, grams, calories
and macros from a local model service (`food_model/service.py`, calorie-lens on the CPU, loopback only). Same checks as chat,
in the same order: token, e-mail verification, integrity (with the request hash), account and IP rate limits, the
one-request-at-a-time rule (always released); then, before the photo is decoded or forwarded, the admin check
(403 `platepal_food_photo_off` for everyone else, and for everyone when switched off). Errors: 400
`platepal_food_photo_invalid`, 503 `platepal_food_photo_unavailable` (service down, slow, full or an answer that
fails validation). Nothing is charged against the quota. The photo lives in memory only; neither it nor any ingredient
name is logged. `account` data carries `"food_photo": true` only for accounts that may use it.
Settings: `PLATEPAL_TRACKER_FOOD_PHOTO`, `_FOOD_PHOTO_URL` (loopback `http` only), `_FOOD_PHOTO_TIMEOUT` (25 s).
The main server stays standard library plus `cryptography`; torch lives only in the separate service. Install, switch
off, rollback and credits: `deploy/README.md`.

### Trusted proxy

Forwarding headers are honored only when the TCP peer is in
`PLATEPAL_TRACKER_TRUSTED_PROXIES` (default loopback, i.e. Caddy on the same host).
The right-most entry that is not a trusted proxy is the client; IPv6 clients are
bucketed by /64.

## Files

- `server.py` — service (stdlib HTTP server + SQLite ledger + OpenRouter proxy, AES-256-GCM via `python3-cryptography`)
- `models.json` — default model, allowed models, cheaper-to-mid evaluation list
- `tools/evaluate_models.py` — upload meal photos to candidate LLMs, compare
  quality/latency/cost and write `results.json` + `report.md`
- `tools/usage_report.py` — read-only monthly usage summary from SQLite
- `food_photo.py` — `POST /v1/food-photo` (stdlib only); `food_model/service.py` — the local model service
  (needs torch, see `food_model/requirements.txt`), `food_model/names.json` — en, de and es ingredient names
- `guard.py` — server-side request composition (guard prompt, allowlists, limits)
- `pages.py` — localized HTML pages and mail texts (no external assets)
- `tools/reports.py` — list/export AI reports; `tools/usage_report.py` — usage summary
- `tests/` — offline backend tests (`python3 -m unittest discover -s tests`),
  including red-team composition tests and migration tests against old schemas
- `deploy/` — systemd unit, Caddyfile, `deploy.sh`, `backup.sh`, `README.md`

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

Password reset, verification, deletion mails and inactivity notices need SMTP.
Without SMTP, registration works but chat stays locked while verification is
required, and deletion requests are accepted but nothing is mailed (use the in-app
delete). Online dish images are not uploaded; the backend stores the dish JSON
only. Sharing is keyed by email address.

The default model `google/gemini-3.5-flash-lite` has Google and Google AI Studio
endpoints on OpenRouter. OpenRouter's public endpoints list does not expose the
data policy per endpoint, so the compatibility with `data_collection=deny` can
only be confirmed with a real request after deploy (see deploy/README.md).
