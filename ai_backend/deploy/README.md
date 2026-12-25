# Deployment notes (plate-pal.de VPS)

The service runs as `lappy` from `/home/lappy/all_projects/platepal-tracker-ai`
and listens on `127.0.0.1:8092`. Caddy terminates TLS for
`https://tracker.plate-pal.de` and proxies to the backend (see
`Caddyfile.tracker.plate-pal.de`); a small nginx :80 block handles the Let's
Encrypt webroot challenge (`tracker.plate-pal.de.nginx.conf`).

Files on the VPS:

- `/home/lappy/all_projects/platepal-tracker-ai/` - installed copy of `ai_backend/`
  plus `DEPLOYED_COMMIT` (written by `deploy.sh`)
- `.../.env` - mode 600, lappy:lappy, see `../.env.example` for every variable
- `/etc/systemd/system/platepal-tracker-ai.service`
- `/etc/platepal-tracker/storage_key` - optional systemd credential (root:root 0600)
- Caddy block for `https://tracker.plate-pal.de` and certificates under
  `/etc/caddy/certs/tracker.plate-pal.de/`

## First-time setup of the hardened service

1. Move the storage key out of the data directory (keep a copy somewhere
   safe, the backups do not contain it):
   `sudo install -d -m 700 /etc/platepal-tracker && sudo install -m 600 -o root -g root data/storage.key /etc/platepal-tracker/storage_key`
   then uncomment `LoadCredential=storage_key:/etc/platepal-tracker/storage_key`
   in the unit. The file is the same url-safe base64 string, so existing dishes
   keep decrypting. Afterwards remove `data/storage.key`.
2. Copy `platepal-tracker-ai.service`, run `sudo systemctl daemon-reload`,
   `sudo systemctl restart platepal-tracker-ai`, then
   `systemd-analyze security platepal-tracker-ai` and
   `journalctl -u platepal-tracker-ai -n 50`. `ProtectHome=read-only` makes the
   code under /home read-only while `ReadWritePaths=` re-opens the data
   directory for writing (it takes precedence over ProtectHome and
   ProtectSystem). If the service fails to start, the usual suspect is
   `SystemCallFilter`: check the journal for a SIGSYS and relax it.
3. Add the Caddy block, `caddy validate --config /etc/caddy/Caddyfile`, reload.
4. Backups and log retention (both are promised in the privacy policy):
   - Cron for backups (user lappy): add the line from `backup.cron`
     (`crontab -e`), daily 03:17, `backup.sh` keeps the last 14 daily copies.
   - Journald keeps logs for 14 days:
     `sudo install -d /etc/systemd/journald.conf.d && sudo install -m 644 journald-retention.conf /etc/systemd/journald.conf.d/platepal-retention.conf && sudo systemctl restart systemd-journald`
     (`journalctl --disk-usage` and `journalctl -u platepal-tracker-ai --since "15 days ago"` to check).
     The backend itself writes no log files; `run_retention` only cleans database tables.

## Showcase launch slice

Operator steps, in order. The showcase stays dark until step 6.

1. Install `python3-pil` (`sudo apt install python3-pil`); the service refuses to start the showcase without it.
2. Deploy the code as usual. New tables are created at start-up; nothing to migrate by hand.
3. Enrol the admin. The tool needs the same storage key as the service and refuses to run without it
   (it never creates one). Run it as a transient unit that gets the unit's credential and `.env`:
   ```
   sudo systemd-run --pty --wait --collect --uid=lappy --gid=lappy \
     -p WorkingDirectory=/home/lappy/all_projects/platepal-tracker-ai \
     -p EnvironmentFile=/home/lappy/all_projects/platepal-tracker-ai/.env \
     -p LoadCredential=storage_key:/etc/platepal-tracker/storage_key \
     /usr/bin/python3 tools/admin.py enroll --email <the admin account>
   ```
   (`--email` account must have a verified e-mail address. If the key is set as
   `PLATEPAL_TRACKER_STORAGE_KEY` in `.env` instead, drop the `LoadCredential` line.) Store the secret in
   an authenticator and the ten recovery codes offline.
4. Optional pre-screen: install the key as the credential `moderation_api_key` (see the commented
   `LoadCredential` line in the unit file), set `PLATEPAL_TRACKER_MOD_BASE_URL=https://ai.plate-pal.de/v1`
   and `PLATEPAL_TRACKER_MOD_MODEL` to the id listed under `/v1/models`. Without them every post is
   `unavailable` and still decidable by hand.
5. Post pages: confirm nginx serves `plate-pal.de`, add `deploy/plate-pal.de.showcase.nginx.conf`,
   `sudo nginx -t`, reload. Set `PLATEPAL_TRACKER_SITE_INDEX=/var/www/platepal/index.html` and check the
   service user can read it. No nginx location may serve `data/media` directly.
6. Switch on: `PLATEPAL_TRACKER_SOCIAL=showcase` with `PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS=admin`
   (`all` is refused at start-up), restart, then check `GET /v1/showcase/posts` answers 200.
   To test before the public opening, also set `PLATEPAL_TRACKER_SHOWCASE_PREVIEW=admin`: the showcase is fully
   live, but only an admin session (or an app account linked to the admin) sees it; everyone else gets the
   "switched off" answer, and the check above answers 503 without a bearer. Install the nginx snippet first:
   its `proxy_cache_bypass`/`proxy_no_cache $http_authorization` lines keep preview answers out of the cache.
   Going public = remove `PLATEPAL_TRACKER_SHOWCASE_PREVIEW` from the environment and restart the service.
7. Back-up and retention: `backup.sh` already covers `data/`, which now includes `data/media` (sealed
   files). The daily retention run also removes unattached uploads after 24 hours, media files without a
   row, public files of posts that are not published, rejected or removed content after 6 months, notices
   after 12 months (reporter name and e-mail after 6), the decision log after 3 years, expired admin
   sessions, and collapses closed months of visitors into one number.
8. Admin self-erasure: if the admin account is erased, recover by registering again and re-enrolling with the same `systemd-run` command as in step 3 (`tools/moderation.py` needs it too).
9. Erasure: deleting the account (or `DELETE /v1/social/profile` for the community only) removes the
   profile, posts, photos and statements at once; the decision log stays without the author link.

## Food photo model (admin trial)

A second, separate service runs the photo model (calorie-lens) on the CPU. The backend talks to it over
`127.0.0.1:8093`; the unit has `IPAddressDeny=any` with `IPAddressAllow=localhost`, so it can reach nothing else.
It is only used for admin accounts while `PLATEPAL_TRACKER_FOOD_PHOTO=admin`.

Measured on the development PC (2 torch threads, CPU only): about 2.5 seconds per photo, peak resident memory
1.76 GB (reached while loading the model, no higher for a 40 megapixel photo). The unit therefore has
`MemoryHigh=2200M`, `MemoryMax=2500M`, `MemorySwapMax=0`, `CPUQuota=200%`, `CPUWeight=20` and `Nice=15`: at most two of
four cores, lowest priority, so the website and the backend stay responsive. One photo is analysed at a time, two may
wait, the next ones get 503 at once (the backend then answers 503 `platepal_food_photo_unavailable` and the app uses the
previous flow). Check the numbers once on the VPS (`systemctl status platepal-food-model`, memory and CPU lines).

Where things live. `deploy.sh` runs `rsync --delete` on the install directory, so the model files and the Python
environment must stay OUTSIDE it (the code under `food_model/` is carried along with the rest of `ai_backend/`):

- `/home/lappy/all_projects/platepal-tracker-ai/food_model/` - `service.py`, `names.json`, `requirements.txt` (deployed)
- `/home/lappy/all_projects/platepal-food-model/venv/` - Python environment (not deployed)
- `/home/lappy/all_projects/platepal-food-model/model/code/model.py` and `model/weights/{model.safetensors,config.json}`
  (not in git; the service checks their SHA-256 sums against constants in `service.py` and refuses to start otherwise)

Install:

1. Python environment (CPU torch, about 1 GB on disk):
   `python3 -m venv /home/lappy/all_projects/platepal-food-model/venv && /home/lappy/all_projects/platepal-food-model/venv/bin/pip install -r /home/lappy/all_projects/platepal-tracker-ai/food_model/requirements.txt`
2. Model files from `huggingface.co/shalev396/calorie-lens` (MIT): `model.py` into `model/code/`, `model.safetensors` and
   `config.json` into `model/weights/` (the file `nutritext_tokenizer.json` is not needed). Make them read-only
   (`chmod -R a-w model`), the service re-reads them after the check.
3. Copy `platepal-food-model.service` to `/etc/systemd/system/`, `sudo systemctl daemon-reload`,
   `sudo systemctl enable --now platepal-food-model`, then `curl -s http://127.0.0.1:8093/healthz` (it answers after the
   model is loaded, about 20 seconds) and `systemd-analyze security platepal-food-model`. If it fails to start,
   `journalctl -u platepal-food-model -n 50`: a SIGSYS means `SystemCallFilter` needs relaxing (torch needs `sched_setaffinity`, `mbind` and `set_mempolicy`, already allowed in the unit; the blocked call shows up as `syscall=<number>` in `journalctl -k | grep type=1326`); the exit code 3 means
   the model files do not match the expected sums.
4. Switch on for admins: add `PLATEPAL_TRACKER_FOOD_PHOTO=admin` to the backend `.env` and
   `sudo systemctl restart platepal-tracker-ai`. Check with an admin account: `/v1/auth/me` has `"food_photo": true`.

Switch off (the previous flow takes over at once, no data to clean up): remove the line from `.env` (or set it to
`off`) and restart `platepal-tracker-ai`; then `sudo systemctl disable --now platepal-food-model` to free the memory.

Rollback of a bad release: deploy the previous commit with `deploy.sh` as usual (the new files vanish with
`rsync --delete`, the route disappears); the model service can be stopped independently. Nothing is written to the
database or to `data/` by this feature, so no database restore is involved.

Credits (also needed in the app before this is opened to others):

- calorie-lens by shalev396, MIT licence, `huggingface.co/shalev396/calorie-lens`
- DINOv2 (with registers) by Meta AI, Apache-2.0, the backbone of calorie-lens
- Nutrition5k by Google Research, CC BY 4.0, training data
- the Finnish cafeteria dataset used to train calorie-lens, CC BY 4.0
- USDA FoodData Central, nutrient values of the ingredients

## Deploying a new version

```
deploy/deploy.sh --source /path/to/git/checkout --target /home/lappy/all_projects/platepal-tracker-ai \
  --restart "sudo systemctl restart platepal-tracker-ai"
```

It runs the tests, takes an online SQLite backup, snapshots the running code,
rsyncs (never touching `data/` or `.env`), writes `DEPLOYED_COMMIT`, restarts and
polls `/healthz`. On a failed health check it restores the previous code **and the
pre-deploy database** (the new version rewrites cloud dishes as `enc:v2`, which the
old code cannot read) and restarts. The user needs a passwordless sudo rule for the
restart command, or run the restart through a polkit rule.

## Migration notes (from the previous deployed version)

The SQLite schema is migrated in place at startup and only adds columns and tables
(`email_verified_at`, `terms_*`, `age_confirmed`, `last_active_at`,
`inactivity_notice_at`, `requests.public_id`, `email_tokens`, `usage_ledger`,
`registration_log`, `spend_daily`, `throttle_events`, `ai_reports`). Plaintext and
`enc:v1` dishes are rewritten as `enc:v2`. PBKDF2 password hashes are upgraded to scrypt
at the owner's next login. Existing accounts have no verified email: with
`PLATEPAL_TRACKER_REQUIRE_EMAIL_VERIFICATION=1` (default) they get
`403 platepal_email_unverified` for chat until they confirm. Set SMTP first, and either
ship the app version with the verification screen before enabling the requirement or
set the variable to `0` during the roll-out.

## Provider data policy check

After the first deploy, send one chat request with a test account. If OpenRouter
answers 404 with "No endpoints found matching your data policy", the model has no
provider that satisfies `data_collection=deny`: either choose another model or
set `PLATEPAL_TRACKER_PROVIDER_DATA_COLLECTION=allow` and update the privacy policy.
Checked on 2026-12-19: `google/gemini-3.5-flash-lite` is served by Google and
Google AI Studio endpoints (public `/api/v1/models/<id>/endpoints`), but that API does
not publish the per-endpoint data policy, so this is verified by the request above.

## Environment

See `../.env.example`. If `OPENROUTER_API_KEY` is empty, `/healthz` still works,
accounts work and chat returns 503 `platepal_not_configured`.
