#!/usr/bin/env python3
"""Print a read-only usage report from the PlatePal Tracker AI SQLite DB."""
import argparse
import os
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DB = Path(os.environ.get("PLATEPAL_TRACKER_DB") or (ROOT / "data" / "usage.sqlite3"))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--db", default=str(DEFAULT_DB))
    parser.add_argument("--month", default=None, help="UTC month, e.g. 2026-12")
    args = parser.parse_args()
    conn = sqlite3.connect(args.db)
    conn.row_factory = sqlite3.Row
    where = "WHERE status IN ('pending','settled')"
    params = []
    if args.month:
        where += " AND month=?"
        params.append(args.month)
    rows = conn.execute(
        f"SELECT month, COUNT(DISTINCT user_id) AS users, COUNT(*) AS requests, "
        f"COALESCE(SUM(cost_usd),0) AS cost FROM requests {where} GROUP BY month ORDER BY month",
        params).fetchall()
    for row in rows:
        print(f"{row['month']}  users={row['users']}  requests={row['requests']}  cost=${row['cost']:.4f}")
    total_users = conn.execute("SELECT COUNT(*) FROM users").fetchone()[0]
    print(f"registered devices: {total_users}")
    conn.close()


if __name__ == "__main__":
    main()
