"""Small route table for the social and showcase endpoints.

Handlers are ``fn(handler, **params) -> None`` and answer through the handler
(``handler._json``, ``handler._json_public``, ``handler._send``). Templates
like ``/v1/showcase/posts/<id>`` match ``[A-Za-z0-9_-]{1,64}`` per segment.
"""
from __future__ import annotations

import re
from typing import Callable

SEGMENT = r"[A-Za-z0-9_-]{1,64}"
_PLACEHOLDER = re.compile(r"<([a-z_]+)>")

_ROUTES: list[tuple[str, str, "re.Pattern[str]", Callable]] = []


def _compile(template: str) -> "re.Pattern[str]":
    out, last = [], 0
    for found in _PLACEHOLDER.finditer(template):
        out.append(re.escape(template[last:found.start()]))
        out.append(f"(?P<{found.group(1)}>{SEGMENT})")
        last = found.end()
    out.append(re.escape(template[last:]))
    return re.compile("".join(out))


def route(method: str, template: str) -> Callable[[Callable], Callable]:
    """Register ``fn`` for ``method`` and ``template``."""
    pattern = _compile(template)

    def decorate(fn: Callable) -> Callable:
        _ROUTES.append((method.upper(), template, pattern, fn))
        return fn
    return decorate


def match(method: str, path: str) -> tuple[Callable, dict[str, str]] | None:
    method = method.upper()
    for route_method, _template, pattern, fn in _ROUTES:
        if route_method != method:
            continue
        found = pattern.fullmatch(path)
        if found:
            return fn, found.groupdict()
    return None


def all_routes() -> list[tuple[str, str]]:
    """Every registered (method, template), for tests that walk the whole surface."""
    return [(method, template) for method, template, _pattern, _fn in _ROUTES]


def fill(template: str, **params: str) -> str:
    """The template with each placeholder replaced; ``id`` stands in for any ``*_id`` placeholder."""
    def value(found: "re.Match[str]") -> str:
        name = found.group(1)
        if name in params:
            return params[name]
        if name.endswith("_id") and "id" in params:
            return params["id"]
        raise KeyError(name)
    return _PLACEHOLDER.sub(value, template)
