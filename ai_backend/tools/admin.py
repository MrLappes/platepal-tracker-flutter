#!/usr/bin/env python3
"""Enrol an existing, verified account as the showcase admin.

There is no web path for this. Run it on the server as the service user:

  python3 tools/admin.py enroll --email <address> [--env-file <path>]

It prints the authenticator URI and ten single-use recovery codes once. Store the
secret in an authenticator app and the recovery codes offline.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

# The script directory is sys.path[0]; the repository root must come first so that
# `import admin` finds ai_backend/admin.py and not this file.
ROOT = Path(__file__).resolve().parent.parent
sys.path[:] = [str(ROOT)] + [p for p in sys.path if Path(p or ".").resolve() != Path(__file__).resolve().parent]


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest="command", required=True)
    enroll = sub.add_parser("enroll", help="enrol an account as admin")
    enroll.add_argument("--email", required=True)
    enroll.add_argument("--env-file", default="")
    args = parser.parse_args(argv)

    import server  # after the path fix

    if args.env_file:
        server.load_dotenv(Path(args.env_file))
    try:
        app = server.TrackerAIApp(ROOT, local_storage_key=False)
        result = app.admin_enroll(args.email)
    except (ValueError, server.ConfigError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1
    print("Authenticator URI (add it to an authenticator app now):")
    print(result["otpauth_uri"])
    print("\nRecovery codes (each works once; store them offline):")
    for code in result["recovery_codes"]:
        print(code)
    return 0


if __name__ == "__main__":
    sys.exit(main())
