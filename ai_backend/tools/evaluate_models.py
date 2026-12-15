#!/usr/bin/env python3
"""Evaluate candidate OpenRouter vision models on meal images.

Reads the candidate list from ``models.json`` (or accepts explicit ids), sends
the same prompt + images to each model, and writes a JSON report plus a
Markdown table with latency, token usage, and estimated USD cost per model.

Usage:
    OPENROUTER_API_KEY=sk-or-... python3 tools/evaluate_models.py \
        --images /path/to/meal-images \
        --out eval-runs/2026-12-15

Nothing is uploaded anywhere except the images to the models you select.
"""
from __future__ import annotations

import argparse
import base64
import json
import mimetypes
import os
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_PROMPT = (
    "You are a nutrition assistant for PlatePal Tracker. Analyze this meal photo. "
    "Name the dish and estimate calories, protein, carbs, fat and fiber for the visible "
    "portion. Be concise. If the image is unclear, say what is uncertain."
)
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp", ".gif", ".bmp"}


def load_models_config(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def find_images(paths: list[str]) -> list[Path]:
    result: list[Path] = []
    for raw in paths:
        path = Path(raw)
        if path.is_dir():
            result.extend(sorted(p for p in path.iterdir()
                                 if p.is_file() and p.suffix.lower() in IMAGE_SUFFIXES))
        elif path.is_file():
            result.append(path)
        else:
            raise SystemExit(f"image path not found: {raw}")
    return result


def data_url(path: Path) -> str:
    mime = mimetypes.guess_type(path.name)[0] or "image/jpeg"
    encoded = base64.b64encode(path.read_bytes()).decode("ascii")
    return f"data:{mime};base64,{encoded}"


def fetch_models(api_url: str) -> dict[str, dict]:
    try:
        request = urllib.request.Request(api_url + "/models", headers={"Accept": "application/json"})
        with urllib.request.urlopen(request, timeout=30) as response:
            data = json.loads(response.read().decode("utf-8"))
    except Exception as exc:
        print(f"warning: could not fetch model list: {exc}", file=sys.stderr)
        return {}
    result = {}
    for row in data.get("data", []):
        model_id = row.get("id")
        if not model_id:
            continue
        pricing = row.get("pricing") or {}
        try:
            prompt_price = float(pricing.get("prompt") or 0)
            completion_price = float(pricing.get("completion") or 0)
        except (TypeError, ValueError):
            prompt_price = completion_price = 0.0
        result[model_id] = {
            "name": row.get("name") or model_id,
            "prompt_usd_per_token": prompt_price,
            "completion_usd_per_token": completion_price,
            "context_length": row.get("context_length"),
            "modalities": (row.get("architecture") or {}).get("input_modalities") or [],
        }
    return result


def chat_once(api_url: str, api_key: str, model: str, prompt: str,
              images: list[Path], max_tokens: int) -> dict:
    content: list[dict] = [{"type": "text", "text": prompt}]
    for image in images:
        content.append({"type": "image_url", "image_url": {"url": data_url(image)}})
    body = {
        "model": model,
        "messages": [{"role": "user", "content": content}],
        "max_tokens": max_tokens,
        "temperature": 0.2,
    }
    request = urllib.request.Request(
        api_url + "/chat/completions",
        data=json.dumps(body).encode("utf-8"),
        method="POST",
        headers={
            "Authorization": "Bearer " + api_key,
            "Content-Type": "application/json",
            "HTTP-Referer": "https://plate-pal.de",
            "X-Title": "PlatePal Tracker Model Evaluation",
        },
    )
    started = time.monotonic()
    try:
        with urllib.request.urlopen(request, timeout=180) as response:
            payload = json.loads(response.read().decode("utf-8"))
        latency = time.monotonic() - started
        choices = payload.get("choices") or []
        text = ""
        if choices:
            message = choices[0].get("message") or {}
            text = message.get("content") or ""
            if isinstance(text, list):
                text = "".join(str(part.get("text") or "") for part in text if isinstance(part, dict))
        return {
            "ok": True,
            "latency_s": round(latency, 2),
            "text": text,
            "usage": payload.get("usage") or {},
            "response_id": payload.get("id"),
        }
    except urllib.error.HTTPError as error:
        try:
            error_body = error.read().decode("utf-8", errors="replace")[:800]
        except Exception:
            error_body = ""
        return {"ok": False, "http_status": error.code, "error": error_body,
                "latency_s": round(time.monotonic() - started, 2)}
    except Exception as exc:
        return {"ok": False, "error": f"{type(exc).__name__}: {exc}",
                "latency_s": round(time.monotonic() - started, 2)}


def cost_for(model_info: dict, usage: dict) -> float:
    reported = usage.get("cost")
    try:
        if reported is not None:
            return float(reported)
    except (TypeError, ValueError):
        pass
    prompt_tokens = int(usage.get("prompt_tokens") or 0)
    completion_tokens = int(usage.get("completion_tokens") or 0)
    return (prompt_tokens * float(model_info.get("prompt_usd_per_token") or 0) +
            completion_tokens * float(model_info.get("completion_usd_per_token") or 0))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--api-key", default=os.environ.get("OPENROUTER_API_KEY", ""))
    parser.add_argument("--api-url", default=os.environ.get("OPENROUTER_BASE_URL", "https://openrouter.ai/api/v1"))
    parser.add_argument("--models-config", default=str(ROOT / "models.json"))
    parser.add_argument("--candidates", nargs="*", help="override candidate model ids")
    parser.add_argument("--images", nargs="+", required=True, help="image files or directories")
    parser.add_argument("--prompt", default=DEFAULT_PROMPT)
    parser.add_argument("--max-tokens", type=int, default=800)
    parser.add_argument("--out", default=str(ROOT / "eval-runs" / time.strftime("%Y-%m-%d-%H%M%S")))
    parser.add_argument("--delay", type=float, default=0.5, help="seconds between model calls")
    args = parser.parse_args()
    if not args.api_key:
        raise SystemExit("No OpenRouter key: pass --api-key or set OPENROUTER_API_KEY")
    images = find_images(args.images)
    if not images:
        raise SystemExit("No images found.")
    config = load_models_config(Path(args.models_config))
    candidates = args.candidates or config.get("evaluation_candidates") or [
        row["id"] for row in config.get("models", []) if row.get("vision")]
    models = fetch_models(args.api_url)
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)
    results = []
    for index, model_id in enumerate(candidates, 1):
        info = models.get(model_id) or next(
            ({"name": row.get("label", model_id),
              "prompt_usd_per_token": float(row.get("fallback_prompt_usd_per_m") or 0) / 1_000_000,
              "completion_usd_per_token": float(row.get("fallback_completion_usd_per_m") or 0) / 1_000_000}
             for row in config.get("models", []) if row.get("id") == model_id),
            {"name": model_id, "prompt_usd_per_token": 0, "completion_usd_per_token": 0},
        )
        print(f"[{index}/{len(candidates)}] {model_id} ...", flush=True)
        result = chat_once(args.api_url, args.api_key, model_id, args.prompt, images, args.max_tokens)
        result.update({
            "model": model_id,
            "name": info.get("name"),
            "prompt_usd_per_m": round(float(info.get("prompt_usd_per_token") or 0) * 1e6, 4),
            "completion_usd_per_m": round(float(info.get("completion_usd_per_token") or 0) * 1e6, 4),
        })
        if result.get("ok"):
            usage = result.get("usage") or {}
            result["cost_usd"] = round(cost_for(info, usage), 6)
            result["prompt_tokens"] = int(usage.get("prompt_tokens") or 0)
            result["completion_tokens"] = int(usage.get("completion_tokens") or 0)
            result["text_preview"] = (result.get("text") or "")[:500]
        results.append(result)
        if args.delay:
            time.sleep(args.delay)
    report = {
        "created_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "prompt": args.prompt,
        "images": [str(p) for p in images],
        "candidates": candidates,
        "results": results,
    }
    (out_dir / "results.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    lines = [
        "# PlatePal Tracker AI model evaluation",
        "",
        f"Images: {len(images)} · max_tokens: {args.max_tokens}",
        "",
        "| Model | Input $/M | Output $/M | Latency | Cost | Prompt tok | Output tok | OK |",
        "|---|---:|---:|---:|---:|---:|---:|:---:|",
    ]
    for item in results:
        lines.append(
            f"| {item['model']} | {item.get('prompt_usd_per_m', 0)} | {item.get('completion_usd_per_m', 0)} "
            f"| {item.get('latency_s', 0)}s | ${item.get('cost_usd', 0):.5f} "
            f"| {item.get('prompt_tokens', 0)} | {item.get('completion_tokens', 0)} "
            f"| {'yes' if item.get('ok') else 'no'} |"
        )
    lines += ["", "## Outputs", ""]
    for item in results:
        lines.append(f"### {item['model']}")
        lines.append("")
        if item.get("ok"):
            lines.append(item.get("text") or "(empty)")
        else:
            lines.append(f"ERROR: {item.get('error')}")
        lines.append("")
    (out_dir / "report.md").write_text("\n".join(lines), encoding="utf-8")
    print(f"wrote {out_dir / 'results.json'} and {out_dir / 'report.md'}")
    print("\n".join(lines[4:6 + len(results)]))


if __name__ == "__main__":
    main()
