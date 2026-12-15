#!/usr/bin/env python3
"""Evaluate candidate OpenRouter vision models on meal images.

For every candidate model and every image, asks for structured nutrition JSON
(dish, calories, macros, ingredients), compares the parsed result with the
ground truth (Nutrition5k totals + ingredient list when --ground-truth is
given), and writes a JSON report plus a Markdown summary with accuracy, latency
and USD cost per model.

Usage:
    OPENROUTER_API_KEY=sk-or-... python3 tools/evaluate_models.py \
        --images eval/nutrition5k/images \
        --ground-truth eval/nutrition5k/ground_truth.json \
        --out eval-runs/2026-12-15

Nothing is uploaded anywhere except the images to the models you select.
"""
from __future__ import annotations

import argparse
import base64
import json
import math
import mimetypes
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_PROMPT = (
    "You are a nutrition estimation assistant for PlatePal Tracker. Look at this meal photo. "
    "Reply with ONLY one JSON object, no markdown fences, using exactly these keys: "
    '{"dish_name": string, "calories": number, "protein_g": number, "carbs_g": number, '
    '"fat_g": number, "fiber_g": number, "ingredients": [{"name": string, "grams": number}]}. '
    "Estimate the visible portion, not a generic recipe. Use standard nutrition values and list "
    "each visible component as a separate ingredient with estimated grams."
)
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp", ".gif", ".bmp"}
INGREDIENT_SYNONYMS = {
    "scrambled eggs": "egg", "scrambled egg": "egg", "egg whites": "egg white",
    "egg white": "egg white", "eggs": "egg", "egg": "egg",
    "cherry tomatoes": "tomato", "tomatoes": "tomato", "tomato": "tomato",
    "white rice": "rice", "brown rice": "rice", "rice": "rice",
    "grilled chicken": "chicken", "chicken breast": "chicken", "chicken": "chicken",
    "cheddar cheese": "cheese", "cheese pizza": "pizza", "pizza": "pizza",
    "mixed greens": "salad greens", "salad greens": "salad greens", "spinach (raw)": "spinach",
    "sweet potato": "sweet potato", "potatoes": "potato", "potato": "potato",
    "brussels sprouts": "brussels sprouts", "sausage": "sausage", "bacon": "bacon",
    "hash browns": "hash browns", "waffles": "waffle", "waffle": "waffle",
    "watermelon": "watermelon", "cantaloupe": "cantaloupe", "pineapple": "pineapple",
    "strawberries": "strawberry", "grapes": "grape", "blueberries": "blueberry",
    "blackberries": "blackberry", "berries": "berries", "apple": "apple",
    "carrots": "carrot", "carrot": "carrot", "cucumbers": "cucumber", "cucumber": "cucumber",
    "olives": "olive", "olive": "olive", "almonds": "almond", "almond": "almond",
    "broccoli": "broccoli", "cauliflower": "cauliflower", "mushrooms": "mushroom",
    "mushroom": "mushroom", "onions": "onion", "onion": "onion", "garlic": "garlic",
    "salmon": "salmon", "tuna": "tuna", "pork": "pork", "beef": "beef", "tofu": "tofu",
    "quinoa": "quinoa", "corn on the cob": "corn", "corn": "corn", "pepper": "pepper",
    "bell peppers": "bell pepper", "bell pepper": "bell pepper", "squash": "squash",
    "bok choy": "bok choy", "arugula": "arugula", "wheat berry": "wheat berry",
    "brown rice": "rice", "cranberries": "cranberry", "mandarin oranges": "mandarin",
    "radishes": "radish", "vinegar": "vinegar", "mustard": "mustard",
    "olive oil": "olive oil", "vinaigrette": "dressing", "caesar salad": "salad",
    "pumpkin seeds": "pumpkin seeds", "parsley": "parsley", "salt": "salt",
    "sugar": "sugar", "soy sauce": "soy sauce", "thyme": "thyme", "yogurt": "yogurt",
    "granola": "granola", "pasta": "pasta", "bread": "bread", "beans": "beans",
}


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


def load_ground_truth(path: str | None) -> dict[str, dict]:
    if not path:
        return {}
    raw = json.loads(Path(path).read_text(encoding="utf-8"))
    result = {}
    for item in raw.get("dishes", []):
        image = Path(item.get("image", "")).name
        dish_id = item.get("dish_id") or Path(image).stem
        result[dish_id] = item
        if image:
            result[image] = item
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
              image: Path, max_tokens: int) -> dict:
    content = [
        {"type": "text", "text": prompt},
        {"type": "image_url", "image_url": {"url": data_url(image)}},
    ]
    body = {
        "model": model,
        "messages": [{"role": "user", "content": content}],
        "max_tokens": max_tokens,
        "temperature": 0.0,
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


def parse_prediction(text: str) -> dict | None:
    """Extract the JSON object from a model answer, tolerating code fences."""
    if not text:
        return None
    cleaned = text.strip()
    cleaned = re.sub(r"^```(?:json)?\s*", "", cleaned, flags=re.I)
    cleaned = re.sub(r"\s*```$", "", cleaned)
    candidates = [cleaned]
    start = cleaned.find("{")
    end = cleaned.rfind("}")
    if start != -1 and end > start:
        candidates.append(cleaned[start:end + 1])
    for candidate in candidates:
        try:
            value = json.loads(candidate)
        except (ValueError, TypeError):
            continue
        if isinstance(value, dict):
            return value
    return None


def _number(value) -> float | None:
    if isinstance(value, (int, float)) and not isinstance(value, bool):
        return float(value)
    if isinstance(value, str):
        match = re.search(r"-?\d+(?:[.,]\d+)?", value)
        if match:
            try:
                return float(match.group(0).replace(",", "."))
            except ValueError:
                return None
    return None


def _first(item: dict, keys: tuple[str, ...]) -> float | None:
    for key in keys:
        if key in item:
            value = _number(item[key])
            if value is not None:
                return value
    return None


def normalize_ingredient(name: str) -> str:
    key = re.sub(r"\s+", " ", str(name).strip().casefold())
    key = re.sub(r"\([^)]*\)", "", key).strip()
    return INGREDIENT_SYNONYMS.get(key, key)


def score_prediction(prediction: dict | None, truth: dict) -> dict:
    if not prediction:
        return {"parsed": False}
    gt = truth["ground_truth"]
    pred_cal = _first(prediction, ("calories", "kcal", "total_calories", "calorie"))
    pred_protein = _first(prediction, ("protein_g", "protein", "protein_grams"))
    pred_carbs = _first(prediction, ("carbs_g", "carbohydrates_g", "carbs", "carbohydrates"))
    pred_fat = _first(prediction, ("fat_g", "fat", "total_fat"))
    pred_fiber = _first(prediction, ("fiber_g", "fiber", "fibre_g", "fibre"))
    result = {
        "parsed": True,
        "calories_pred": pred_cal,
        "protein_g_pred": pred_protein,
        "carbs_g_pred": pred_carbs,
        "fat_g_pred": pred_fat,
        "fiber_g_pred": pred_fiber,
        "dish_name_pred": prediction.get("dish_name") or prediction.get("dish") or prediction.get("name"),
    }
    if pred_cal is not None:
        result["calorie_abs_error"] = round(abs(pred_cal - gt["calories"]), 1)
        result["calorie_pct_error"] = round(abs(pred_cal - gt["calories"]) / gt["calories"] * 100, 1) if gt["calories"] else None
    macro_errors = []
    for pred_key, gt_key in (("protein_g_pred", "protein_g"), ("carbs_g_pred", "carb_g"), ("fat_g_pred", "fat_g")):
        if result.get(pred_key) is not None:
            macro_errors.append(abs(result[pred_key] - gt[gt_key]))
            result[f"{pred_key}_abs_error"] = round(abs(result[pred_key] - gt[gt_key]), 1)
    if macro_errors:
        result["macro_mae_g"] = round(sum(macro_errors) / len(macro_errors), 1)
    pred_ingredients = prediction.get("ingredients")
    pred_names: list[str] = []
    if isinstance(pred_ingredients, list):
        for item in pred_ingredients:
            if isinstance(item, dict):
                name = item.get("name") or item.get("ingredient")
            else:
                name = item
            if name:
                pred_names.append(str(name))
    elif isinstance(pred_ingredients, str):
        pred_names = [part.strip() for part in re.split(r"[,;\n]", pred_ingredients) if part.strip()]
    gt_names = [item["name"] for item in gt.get("ingredients", []) if item.get("grams", 0) >= 3]
    pred_norm = [normalize_ingredient(name) for name in pred_names]
    matched = []
    missed = []
    for name in gt_names:
        norm = normalize_ingredient(name)
        if any(norm in p or p in norm for p in pred_norm if p):
            matched.append(name)
        else:
            missed.append(name)
    extra = []
    for original, norm in zip(pred_names, pred_norm):
        if not any(norm in normalize_ingredient(name) or normalize_ingredient(name) in norm for name in gt_names):
            extra.append(original)
    result["ingredient_matched"] = matched
    result["ingredient_missed"] = missed
    result["ingredient_expected"] = gt_names
    result["ingredient_predicted"] = pred_names
    result["ingredient_extra"] = extra
    result["ingredient_recall"] = round(len(matched) / len(gt_names), 3) if gt_names else None
    result["ingredient_precision"] = round((len(pred_names) - len(extra)) / len(pred_names), 3) if pred_names else (0.0 if gt_names else None)
    return result


def average(values: list[float]) -> float | None:
    return sum(values) / len(values) if values else None


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--api-key", default=os.environ.get("OPENROUTER_API_KEY", ""))
    parser.add_argument("--api-url", default=os.environ.get("OPENROUTER_BASE_URL", "https://openrouter.ai/api/v1"))
    parser.add_argument("--models-config", default=str(ROOT / "models.json"))
    parser.add_argument("--candidates", nargs="*", help="override candidate model ids")
    parser.add_argument("--images", nargs="+", required=True, help="image files or directories")
    parser.add_argument("--ground-truth", default="", help="ground_truth.json from Nutrition5k eval set")
    parser.add_argument("--prompt", default=DEFAULT_PROMPT)
    parser.add_argument("--max-tokens", type=int, default=800)
    parser.add_argument("--max-images", type=int, default=0, help="limit image count (0 = all)")
    parser.add_argument("--out", default=str(ROOT / "eval-runs" / time.strftime("%Y-%m-%d-%H%M%S")))
    parser.add_argument("--delay", type=float, default=0.5, help="seconds between requests")
    args = parser.parse_args()
    if not args.api_key:
        raise SystemExit("No OpenRouter key: pass --api-key or set OPENROUTER_API_KEY")
    images = find_images(args.images)
    if args.max_images > 0:
        images = images[:args.max_images]
    if not images:
        raise SystemExit("No images found.")
    ground = load_ground_truth(args.ground_truth)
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
        model_result = {
            "model": model_id,
            "name": info.get("name"),
            "prompt_usd_per_m": round(float(info.get("prompt_usd_per_token") or 0) * 1e6, 4),
            "completion_usd_per_m": round(float(info.get("completion_usd_per_token") or 0) * 1e6, 4),
            "images": [],
        }
        print(f"[{index}/{len(candidates)}] {model_id} ({len(images)} images) ...", flush=True)
        for image in images:
            result = chat_once(args.api_url, args.api_key, model_id, args.prompt,
                               image, args.max_tokens)
            truth = ground.get(image.stem) or ground.get(image.name)
            prediction = parse_prediction(result.get("text", "")) if result.get("ok") else None
            usage = result.get("usage") or {}
            entry = {
                "image": image.name,
                "ok": bool(result.get("ok")),
                "latency_s": result.get("latency_s"),
                "prompt_tokens": int(usage.get("prompt_tokens") or 0),
                "completion_tokens": int(usage.get("completion_tokens") or 0),
                "cost_usd": round(cost_for(info, usage), 6) if result.get("ok") else 0.0,
                "prediction": prediction,
                "truth_calories": truth["ground_truth"]["calories"] if truth else None,
                "text_preview": (result.get("text") or "")[:600],
            }
            if not result.get("ok"):
                entry["error"] = result.get("error")
            if truth:
                entry["scores"] = score_prediction(prediction, truth)
            model_result["images"].append(entry)
            print(f"    {image.name}: {'ok' if result.get('ok') else 'ERR'} "
                  f"{result.get('latency_s', 0)}s ${entry['cost_usd']:.5f}", flush=True)
            if args.delay:
                time.sleep(args.delay)
        good = [item for item in model_result["images"] if item["ok"]]
        model_result["summary"] = {
            "requests": len(model_result["images"]),
            "ok": len(good),
            "total_cost_usd": round(sum(item["cost_usd"] for item in model_result["images"]), 6),
            "avg_latency_s": round(average([item["latency_s"] for item in good]) or 0, 2),
            "parsed": sum(1 for item in good if item.get("prediction")),
            "avg_calorie_abs_error": average([item["scores"].get("calorie_abs_error") for item in good if item.get("scores", {}).get("calorie_abs_error") is not None]),
            "avg_calorie_pct_error": average([item["scores"].get("calorie_pct_error") for item in good if item.get("scores", {}).get("calorie_pct_error") is not None]),
            "avg_macro_mae_g": average([item["scores"].get("macro_mae_g") for item in good if item.get("scores", {}).get("macro_mae_g") is not None]),
            "avg_ingredient_recall": average([item["scores"].get("ingredient_recall") for item in good if item.get("scores", {}).get("ingredient_recall") is not None]),
            "avg_ingredient_precision": average([item["scores"].get("ingredient_precision") for item in good if item.get("scores", {}).get("ingredient_precision") is not None]),
        }
        results.append(model_result)
    if ground:
        ranked = sorted(
            results,
            key=lambda r: (
                r["summary"]["avg_calorie_pct_error"] is None,
                r["summary"]["avg_calorie_pct_error"] if r["summary"]["avg_calorie_pct_error"] is not None else 1e9,
                r["summary"]["avg_macro_mae_g"] if r["summary"]["avg_macro_mae_g"] is not None else 1e9,
                -(r["summary"]["avg_ingredient_recall"] or 0),
            ),
        )
    else:
        ranked = results
    report = {
        "created_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "prompt": args.prompt,
        "image_count": len(images),
        "has_ground_truth": bool(ground),
        "ranking": [r["model"] for r in ranked],
        "results": results,
    }
    (out_dir / "results.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    lines = [
        "# PlatePal Tracker AI model evaluation",
        "",
        f"Images: {len(images)} · max_tokens: {args.max_tokens} · ground truth: {'yes' if ground else 'no'}",
        "",
        "| # | Model | Cal % err | Cal abs err | Macro MAE g | Ingred. recall | Ingr. prec. | Avg latency | Total cost | OK |",
        "|---:|---|---:|---:|---:|---:|---:|---:|---:|:---:|",
    ]
    for rank, item in enumerate(ranked, 1):
        s = item["summary"]
        def fmt(value, suffix=""):
            return "–" if value is None else f"{value:.1f}{suffix}"
        lines.append(
            f"| {rank} | {item['model']} | {fmt(s['avg_calorie_pct_error'], '%')} "
            f"| {fmt(s['avg_calorie_abs_error'])} | {fmt(s['avg_macro_mae_g'])} "
            f"| {fmt((s['avg_ingredient_recall'] or 0) * 100, '%') if s['avg_ingredient_recall'] is not None else '–'} "
            f"| {fmt((s['avg_ingredient_precision'] or 0) * 100, '%') if s['avg_ingredient_precision'] is not None else '–'} "
            f"| {s['avg_latency_s']:.1f}s | ${s['total_cost_usd']:.5f} | {s['ok']}/{s['requests']} |"
        )
    lines += ["", "## Per-image details", ""]
    for item in ranked:
        lines.append(f"### {item['model']}")
        lines.append("")
        lines.append("| Image | Pred kcal | True kcal | Cal % err | Macro MAE g | Matched ingredients | Missed | Parsed |")
        lines.append("|---|---:|---:|---:|---:|---|---|---|")
        for entry in item["images"]:
            if not entry.get("ok"):
                lines.append(f"| {entry['image']} | – | – | – | – | error | {entry.get('error','')[:80]} | no |")
                continue
            sc = entry.get("scores") or {}
            pred_cal = sc.get("calories_pred")
            truth_cal = entry.get("truth_calories")
            lines.append(
                f"| {entry['image']} | {pred_cal if pred_cal is not None else '–'} | {truth_cal if truth_cal is not None else '–'} "
                f"| {sc.get('calorie_pct_error', '–')} | {sc.get('macro_mae_g', '–')} "
                f"| {', '.join(sc.get('ingredient_matched', [])) or '–'} "
                f"| {', '.join(sc.get('ingredient_missed', [])) or '–'} "
                f"| {'yes' if entry.get('prediction') else 'no'} |"
            )
        lines.append("")
    (out_dir / "report.md").write_text("\n".join(lines), encoding="utf-8")
    print(f"wrote {out_dir / 'results.json'} and {out_dir / 'report.md'}")
    print("\n".join(lines[4:7 + len(results)]))


if __name__ == "__main__":
    main()
