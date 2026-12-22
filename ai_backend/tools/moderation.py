#!/usr/bin/env python3
"""Record and decide complaints about moderation decisions (DSA Art. 20).

There is no web path for this. Run it on the server as the service user:

  python3 tools/moderation.py record-complaint --event <id> --text <text> [--kind author|reporter]
  python3 tools/moderation.py decide-complaint --id <id> --outcome upheld|reversed --answer <text>

A reversed complaint restores the post. The deciding admin is the enrolled admin
(``--admin-email`` picks one when there are several).
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

# The script directory is sys.path[0]; the repository root must come first so that
# `import moderation` finds ai_backend/moderation.py and not this file.
ROOT = Path(__file__).resolve().parent.parent
sys.path[:] = [str(ROOT)] + [p for p in sys.path if Path(p or ".").resolve() != Path(__file__).resolve().parent]


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--env-file", default="")
    sub = parser.add_subparsers(dest="command", required=True)
    record = sub.add_parser("record-complaint", help="record a complaint against a decision")
    record.add_argument("--event", type=int, required=True)
    record.add_argument("--text", required=True)
    record.add_argument("--kind", default="author", choices=("author", "reporter"))
    decide = sub.add_parser("decide-complaint", help="close a complaint")
    decide.add_argument("--id", type=int, required=True)
    decide.add_argument("--outcome", required=True, choices=("upheld", "reversed"))
    decide.add_argument("--answer", required=True)
    decide.add_argument("--admin-email", default="")
    args = parser.parse_args(argv)

    import server  # after the path fix

    if args.env_file:
        server.load_dotenv(Path(args.env_file))
    try:
        app = server.TrackerAIApp(ROOT, local_storage_key=False)
        if args.command == "record-complaint":
            print(app.complaint_record(args.kind, args.event, args.text))
        else:
            with app._connect() as conn:
                admin = conn.execute(
                    "SELECT a.user_id FROM admin_accounts a JOIN users u ON u.id=a.user_id "
                    "WHERE (?='' OR u.email=?) ORDER BY a.user_id LIMIT 1",
                    (args.admin_email.lower(), args.admin_email.lower())).fetchone()
            if admin is None:
                print("error: no enrolled admin; run tools/admin.py enroll first", file=sys.stderr)
                return 1
            app.complaint_decide(args.id, args.outcome, args.answer, admin["user_id"])
            print(f"complaint {args.id}: {args.outcome}")
    except (ValueError, server.ConfigError, server.APIError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
