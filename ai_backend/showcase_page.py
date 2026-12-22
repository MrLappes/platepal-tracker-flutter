"""Link preview head and sitemap for showcase posts: pure functions.

Every user string reaches the page through ``html.escape(..., quote=True)``; the one JSON-LD
block is escaped for its own context (``<``, ``>``, ``&``, U+2028 and U+2029).
"""
from __future__ import annotations

import html
import json
import re
import unicodedata
from typing import Iterable

DESCRIPTION_MAX = 200
ELLIPSIS = "\u2026"
SITEMAP_NS = "http://www.sitemaps.org/schemas/sitemap/0.9"

_ZWJ = 0x200D
_HEAD_END = re.compile(r"</head\s*>", re.IGNORECASE)
_TITLE = re.compile(r"<title\b[^>]*>.*?</title\s*>", re.IGNORECASE | re.DOTALL)
_META = re.compile(r"""<meta\b[^>]*?\b(?:name|property)\s*=\s*["'](?:description|og:[^"']*|twitter:[^"']*)["'][^>]*>""",
                   re.IGNORECASE)
_CANONICAL = re.compile(r"""<link\b[^>]*?\brel\s*=\s*["']canonical["'][^>]*>""", re.IGNORECASE)


def _extends(prev: str, ch: str, regional_run: int) -> bool:
    """True when ``ch`` continues the grapheme cluster that ends with ``prev`` (simplified UAX 29)."""
    code = ord(ch)
    if code == _ZWJ or unicodedata.category(ch)[0] == "M" or 0x1F3FB <= code <= 0x1F3FF \
            or 0xE0020 <= code <= 0xE007F or 0xFE00 <= code <= 0xFE0F:
        return True
    if ord(prev) == _ZWJ:
        return True                      # the character a joiner binds to
    return 0x1F1E6 <= code <= 0x1F1FF and 0x1F1E6 <= ord(prev) <= 0x1F1FF and regional_run % 2 == 1


def graphemes(text: str) -> list[str]:
    """Split into user-perceived characters: combining marks, ZWJ sequences, skin tones, flags."""
    clusters: list[str] = []
    regional_run = 0
    for ch in text:
        is_regional = 0x1F1E6 <= ord(ch) <= 0x1F1FF
        if clusters and _extends(clusters[-1][-1], ch, regional_run):
            clusters[-1] += ch
        else:
            clusters.append(ch)
        regional_run = regional_run + 1 if is_regional else 0
    return clusters


def cut_text(text: str, limit: int) -> str:
    """Collapse whitespace; when longer than ``limit`` code points cut at a grapheme boundary, add an ellipsis."""
    text = " ".join(text.split())
    if len(text) <= limit:
        return text
    out, size = [], 0
    for cluster in graphemes(text):
        if size + len(cluster) > limit - len(ELLIPSIS):
            break
        out.append(cluster)
        size += len(cluster)
    return "".join(out).rstrip() + ELLIPSIS


def _esc(value: object) -> str:
    return html.escape(str(value), quote=True)


def _json_ld(data: dict) -> str:
    raw = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    for char, escaped in (("<", "\\u003c"), (">", "\\u003e"), ("&", "\\u0026"),
                          ("\u2028", "\\u2028"), ("\u2029", "\\u2029")):
        raw = raw.replace(char, escaped)
    return raw


def _num(value: object) -> str:
    number = float(value)
    return str(int(number)) if number == int(number) else f"{number:g}"


def _insert_in_head(index_html: str, block: str, strip_old: bool) -> str:
    if strip_old:
        index_html = _CANONICAL.sub("", _META.sub("", _TITLE.sub("", index_html)))
    found = _HEAD_END.search(index_html)
    if found is None:
        return block + index_html
    return index_html[:found.start()] + block + index_html[found.start():]


def _nutrition_ld(post: dict) -> dict | None:
    nutrition = post.get("nutrition")
    if not nutrition:
        return None
    servings = float(post.get("servings") or 1) or 1.0

    def per(key: str) -> float:
        return round(float(nutrition.get(key) or 0) / servings, 2)

    return {"@type": "NutritionInformation", "servingSize": "1 serving",
            "calories": f"{_num(per('calories'))} kcal", "proteinContent": f"{_num(per('protein'))} g",
            "carbohydrateContent": f"{_num(per('carbs'))} g", "fatContent": f"{_num(per('fat'))} g",
            "fiberContent": f"{_num(per('fiber'))} g", "sugarContent": f"{_num(per('sugar'))} g",
            "sodiumContent": f"{_num(per('sodium'))} g"}


def inject_head(index_html: str, post: dict, site_url: str) -> str:
    site = site_url.rstrip("/")
    url = f"{site}/recipes/p/{post['id']}"
    title = f"{post['title']} \u2013 PlatePal"
    description = cut_text(post.get("caption") or post["title"], DESCRIPTION_MAX)
    image = post["image"]["og"]
    ingredients = []
    for item in post["ingredients"]:
        amount = f"{_num(item['amount'])} " if item.get("amount") is not None else ""
        unit = f"{item['unit']} " if item.get("unit") else ""
        ingredients.append(f"{amount}{unit}{item['name']}")
    data = {"@context": "https://schema.org", "@type": "Recipe", "name": post["title"],
            "description": description, "image": [image],
            "author": {"@type": "Person", "name": post["author"]["public_id"]},
            "datePublished": post["published_at"], "recipeYield": _num(post["servings"]),
            "recipeIngredient": ingredients}
    nutrition = _nutrition_ld(post)
    if nutrition:
        data["nutrition"] = nutrition
    tags = [
        f"<title>{_esc(title)}</title>",
        f'<meta name="description" content="{_esc(description)}">',
        f'<link rel="canonical" href="{_esc(url)}">',
        '<meta property="og:type" content="article">',
        '<meta property="og:site_name" content="PlatePal">',
        f'<meta property="og:title" content="{_esc(post["title"])}">',
        f'<meta property="og:description" content="{_esc(description)}">',
        f'<meta property="og:url" content="{_esc(url)}">',
        f'<meta property="og:image" content="{_esc(image)}">',
        '<meta property="og:image:width" content="1200">',
        '<meta property="og:image:height" content="630">',
        '<meta name="twitter:card" content="summary_large_image">',
        f'<meta name="twitter:title" content="{_esc(post["title"])}">',
        f'<meta name="twitter:description" content="{_esc(description)}">',
        f'<meta name="twitter:image" content="{_esc(image)}">',
        f'<script type="application/ld+json">{_json_ld(data)}</script>',
    ]
    return _insert_in_head(index_html, "\n".join(tags) + "\n", strip_old=True)


def gone_head(index_html: str) -> str:
    return _insert_in_head(index_html, '<meta name="robots" content="noindex">\n', strip_old=False)


def sitemap_xml(rows: Iterable[tuple[str, str]], site_url: str) -> bytes:
    site = site_url.rstrip("/")
    lines = ['<?xml version="1.0" encoding="UTF-8"?>', f'<urlset xmlns="{SITEMAP_NS}">']
    for post_id, modified in rows:
        lines.append(f"<url><loc>{_esc(f'{site}/recipes/p/{post_id}')}</loc>"
                     f"<lastmod>{_esc(modified)}</lastmod></url>")
    lines.append("</urlset>")
    return ("\n".join(lines) + "\n").encode("utf-8")
