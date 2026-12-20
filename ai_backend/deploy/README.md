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
