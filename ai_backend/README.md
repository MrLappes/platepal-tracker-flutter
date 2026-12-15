# PlatePal Tracker AI backend

Managed OpenRouter proxy for PlatePal Tracker. Standard library Python only.

## What it does

- **Anonymous device accounts:** `POST /v1/register` returns a random `pptr_…`
  token (stored hashed in SQLite). The app keeps the token in platform secure
  storage. Registration is rate-limited per client IP (default 5/day).
- **Free monthly usage:** every device gets **$2.00 per UTC month** by default
  (`PLATEPAL_TRACKER_FREE_USD`). Pending requests reserve an estimated maximum
  before the upstream call, so concurrent requests cannot overspend the budget.
  Actual cost is computed from OpenRouter's reported `usage.cost` or from the
  cached model pricing (`/api/v1/models`).
- **OpenAI-compatible chat:** `POST /v1/chat/completions` accepts the same
  payload as the OpenAI API (messages, images, tools, streaming). The server
  substitutes the server-side OpenRouter model; only allow-listed models are
  accepted. When the budget is exhausted it returns `402` with code
  `platepal_budget_exhausted`.
- **Usage API:** `GET /v1/usage` returns month, limit, used, remaining, reset
  timestamp and the default model for the app UI.
- **Models API:** `GET /v1/models` lists the allowed models.
- **Health:** `GET /healthz` shows whether `OPENROUTER_API_KEY` is configured.
- **No config → clear failure:** without an OpenRouter key, register/usage work
  but chat returns `503 platepal_not_configured`; the app keeps BYOK available.

## Files

- `server.py` — service (stdlib HTTP server + SQLite ledger + OpenRouter proxy)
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

Data is stored in `data/usage.sqlite3` (gitignored). No third-party packages are
needed.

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

Anonymous accounts are intentionally frictionless; a determined user can
re-register for another free quota. The registration rate limit and per-IP
ledger make casual abuse awkward, but real billing/anti-abuse should be added
once the monthly paid tier exists (the app already shows the unlock button as
disabled/coming soon).
