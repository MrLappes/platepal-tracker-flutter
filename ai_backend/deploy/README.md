# Deployment notes (plate-pal.de VPS)

The service runs as `lappy` from `/home/lappy/all_projects/platepal-tracker-ai`
and listens on `127.0.0.1:8092`. Caddy terminates TLS for
`https://tracker.plate-pal.de` and proxies to the backend; a small nginx :80
server block handles the Let's Encrypt webroot challenge.

Files on the VPS:

- `/home/lappy/all_projects/platepal-tracker-ai/` — copy of this directory
- `/home/lappy/all_projects/platepal-tracker-ai/.env` — mode 600, lappy:lappy
- `/etc/systemd/system/platepal-tracker-ai.service`
- `/etc/nginx/sites-available/tracker.plate-pal.de` (ACME only)
- Caddy block for `https://tracker.plate-pal.de` plus cert under
  `/etc/caddy/certs/tracker.plate-pal.de/`
- renewal hook `/etc/letsencrypt/renewal-hooks/deploy/caddy-certs.sh` includes
  `tracker.plate-pal.de`

Environment variables (`.env`):

```
OPENROUTER_API_KEY=sk-or-...          # leave empty until the key is provided
PLATEPAL_TRACKER_DEFAULT_MODEL=google/gemini-3.5-flash-lite
PLATEPAL_TRACKER_FREE_USD=2.00
PLATEPAL_TRACKER_ALLOWED_MODELS=...   # optional comma list, default models.json
```

If `OPENROUTER_API_KEY` is empty, `/healthz` still works, account endpoints and
`/v1/usage` work, and `/v1/chat/completions` returns HTTP 503 with code
`platepal_not_configured`. Fill the key and restart the service to enable it.

The SQLite DB (`data/usage.sqlite3`) is migrated in place on startup: it adds
account columns, `auth_sessions`, `cloud_dishes` and `dish_shares` tables without
touching existing usage rows. No user API keys are stored on the VPS; only the
server-side OpenRouter key in `.env` is used for managed AI.
