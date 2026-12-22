"""Feature switches shared by the social and showcase endpoints.

``PLATEPAL_TRACKER_SOCIAL``: ``off`` (default), ``friends`` or ``showcase``.
``PLATEPAL_TRACKER_SHOWCASE``: public showcase reads on or off (default on).
``PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS``: ``all`` (default) or ``admin``.

Methods are a mixin of ``TrackerAIApp`` and raise ``self.APIError`` and
``self.ConfigError``.
"""
from __future__ import annotations

from typing import Any

import routes

SOCIAL_LEVELS = {"off": 0, "friends": 1, "showcase": 2}
_OFF_VALUES = ("0", "false", "no", "off")


class SocialMixin:
    def _init_social(self, env: dict[str, Any]) -> None:
        mode = str(env.get("PLATEPAL_TRACKER_SOCIAL", "off")).strip().lower() or "off"
        if mode not in SOCIAL_LEVELS:
            raise self.ConfigError("PLATEPAL_TRACKER_SOCIAL must be off, friends or showcase")
        submissions = str(env.get("PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS", "all")).strip().lower() or "all"
        if submissions not in ("all", "admin"):
            raise self.ConfigError("PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS must be all or admin")
        if mode == "showcase" and submissions == "all":
            raise self.ConfigError(
                "PLATEPAL_TRACKER_SHOWCASE_SUBMISSIONS=all needs the plan 'Opening submissions'; "
                "set it to admin")
        self.social_mode = mode
        self.showcase_submissions = submissions
        self.showcase_on = str(env.get("PLATEPAL_TRACKER_SHOWCASE", "on")).strip().lower() not in _OFF_VALUES

    def _require_social(self, level: str) -> None:
        if SOCIAL_LEVELS[self.social_mode] < SOCIAL_LEVELS[level]:
            raise self.APIError(404, "Not found.", "platepal_not_found")
        if level == "showcase" and not self.showcase_on:
            raise self.APIError(503, "The showcase is switched off.", "platepal_showcase_off",
                                "server_error")


# Placeholders: later tasks replace the bodies. The admin one must call
# ``_admin_for_token`` once the admin session exists (task 2).
@routes.route("GET", "/v1/social/me")
def social_me(handler) -> None:
    handler.app._require_social("showcase")
    handler._json(200, {})


@routes.route("GET", "/v1/showcase/posts")
def showcase_posts(handler) -> None:
    handler.app._require_social("showcase")
    handler._json_public(200, {"posts": []})


@routes.route("GET", "/v1/admin/queue")
def admin_queue(handler) -> None:
    handler.app._require_social("showcase")
    handler._json(200, {"posts": []})
