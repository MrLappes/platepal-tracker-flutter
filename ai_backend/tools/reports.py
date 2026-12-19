#!/usr/bin/env python3
"""List or export AI malfunction reports (``POST /v1/ai/report``) for the operator.

Read-only: the database is opened with ``mode=ro``. Reports contain user comments and a
short message excerpt, so treat the output as personal data and do not share it.

Examples:
  python3 tools/reports.py --db data/usage.sqlite3 list --since-days 30
  python3 tools/reports.py --db data/usage.sqlite3 list --category harmful_advice
  python3 tools/reports.py --db data/usage.sqlite3 export --format csv > reports.csv
"""
from __future__ import annotations

import argparse
import csv
import json
import sqlite3
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

COLUMNS = ("id", "created_at", "category", "model", "request_id", "app_version", "locale",
           "comment", "message_excerpt")
CATEGORIES = ("incorrect_nutrition", "harmful_advice", "offensive", "other")


def fetch(db: Path, category: str | None, since_days: int | None, limit: int | None) -> list[dict]:
    conn = sqlite3.connect(f"file:{db}?mode=ro", uri=True)
    conn.row_factory = sqlite3.Row
    try:
        query = f"SELECT {', '.join(COLUMNS)} FROM ai_reports WHERE 1=1"
        params: list = []
        if category:
            query += " AND category=?"
            params.append(category)
        if since_days is not None:
            cutoff = (datetime.now(timezone.utc) - timedelta(days=since_days)).replace(microsecond=0)
            query += " AND created_at>=?"
            params.append(cutoff.isoformat().replace("+00:00", "Z"))
        query += " ORDER BY created_at DESC"
        if limit:
            query += " LIMIT ?"
            params.append(limit)
        return [dict(row) for row in conn.execute(query, params)]
    finally:
        conn.close()


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--db", required=True, type=Path, help="path to usage.sqlite3")
    sub = parser.add_subparsers(dest="command", required=True)
    for name in ("list", "export"):
        cmd = sub.add_parser(name)
        cmd.add_argument("--category", choices=CATEGORIES)
        cmd.add_argument("--since-days", type=int)
        cmd.add_argument("--limit", type=int)
        if name == "export":
            cmd.add_argument("--format", choices=("json", "csv"), default="json")
    args = parser.parse_args(argv)
    rows = fetch(args.db, args.category, args.since_days, args.limit)
    if args.command == "list":
        for row in rows:
            print(f"{row['created_at']}  {row['id']}  {row['category']:<20} model={row['model'] or '-'} "
                  f"req={row['request_id'] or '-'} app={row['app_version'] or '-'}")
            for key in ("comment", "message_excerpt"):
                if row[key]:
                    print(f"    {key}: {row[key]}")
        print(f"{len(rows)} report(s)", file=sys.stderr)
    elif args.format == "csv":
        writer = csv.DictWriter(sys.stdout, fieldnames=COLUMNS)
        writer.writeheader()
        writer.writerows(rows)
    else:
        json.dump(rows, sys.stdout, ensure_ascii=False, indent=2)
        print()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
