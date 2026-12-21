#!/usr/bin/env python3
"""Build the die-cut dark variant of a Tilli pose.

Dark surfaces swallow the plum outline, so every shape gets a cream halo
drawn behind the artwork and the ground shadow is dropped.

Usage: tool/mascot/make_dark.py assets/mascot/tilli_wave.svg [...]
Writes assets/mascot/dark/<name>.svg next to each input.
"""
import pathlib
import re
import sys

HALO = "#FFF4FA"
GROW = 9
TOKEN = re.compile(r"<(?:path|circle|rect|ellipse)\b[^>]*/>|</?g\b[^>]*>")
SHADOW = re.compile(r'<ellipse [^>]*opacity="0\.10"/>')


def attr(element: str, name: str) -> str | None:
    match = re.search(rf' {name}="([^"]*)"', element)
    return match.group(1) if match else None


def set_attr(element: str, name: str, value: str) -> str:
    if attr(element, name) is None:
        return element[:-2] + f' {name}="{value}"/>'
    return re.sub(rf' {name}="[^"]*"', f' {name}="{value}"', element)


def halo(element: str) -> str:
    width = float(attr(element, "stroke-width") or 0) + GROW
    out = re.sub(r' opacity="[^"]*"', "", element)
    if attr(out, "fill") != "none":
        out = set_attr(out, "fill", HALO)
    out = set_attr(out, "stroke", HALO)
    out = set_attr(out, "stroke-width", f"{width:g}")
    out = set_attr(out, "stroke-linejoin", "round")
    out = set_attr(out, "stroke-linecap", "round")
    return out


def make_dark(svg: str) -> str:
    head = svg[: svg.index(">") + 1]
    body = SHADOW.sub("", svg[len(head) :], count=1)
    tokens = TOKEN.findall(body)
    halos = (t if t.startswith(("<g", "</g")) else halo(t) for t in tokens)
    return head + "".join(halos) + "".join(tokens) + "</svg>\n"


def main() -> int:
    for name in sys.argv[1:]:
        source = pathlib.Path(name)
        target = source.parent / "dark" / source.name
        target.write_text(make_dark(source.read_text()))
        print(target)
    return 0


if __name__ == "__main__":
    sys.exit(main())
