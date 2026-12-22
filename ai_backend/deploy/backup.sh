#!/usr/bin/env bash
# Daily online backup of the PlatePal Tracker SQLite database.
#
# Uses the SQLite online backup API (safe while the service is running), gzips the
# copy, restricts it to the owner and keeps the last 14 daily backups (the privacy policy promises
# that deleted data is gone from backups after 14 days; set KEEP_MONTHLY only if
# the policy is updated).
# The storage key is NOT part of the backup on purpose: keep it elsewhere
# (password manager / root-only credential), otherwise a stolen backup would also
# contain the key to the encrypted dishes.
#
# Crontab (user lappy), 03:17 every day:
#   17 3 * * * /home/lappy/all_projects/platepal-tracker-ai/deploy/backup.sh >> /home/lappy/all_projects/platepal-tracker-ai/data/backup.log 2>&1
#
# The showcase photos (data/media, sealed files plus the published plain ones) are copied
# next to the database copy into daily/media-<stamp>/ and pruned with the same rule.
#
# Environment overrides: DB, MEDIA_DIR, BACKUP_DIR, KEEP_DAILY (14), KEEP_MONTHLY (0)
set -euo pipefail
umask 077

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DB="${DB:-${PLATEPAL_TRACKER_DB:-$APP_DIR/data/usage.sqlite3}}"
BACKUP_DIR="${BACKUP_DIR:-$APP_DIR/data/backups}"
MEDIA_DIR="${MEDIA_DIR:-${PLATEPAL_TRACKER_DATA_DIR:-$APP_DIR/data}/media}"
KEEP_DAILY="${KEEP_DAILY:-14}"
KEEP_MONTHLY="${KEEP_MONTHLY:-0}"

[ -f "$DB" ] || { echo "database not found: $DB" >&2; exit 1; }
mkdir -p "$BACKUP_DIR/daily" "$BACKUP_DIR/monthly"
chmod 700 "$BACKUP_DIR" "$BACKUP_DIR/daily" "$BACKUP_DIR/monthly"

stamp="$(date -u +%Y-%m-%dT%H%M%SZ)"
month="$(date -u +%Y-%m)"
target="$BACKUP_DIR/daily/usage-$stamp.sqlite3"

python3 - "$DB" "$target" <<'PY'
import sqlite3, sys
source = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True, timeout=30)
dest = sqlite3.connect(sys.argv[2])
with dest:
    source.backup(dest)
check = dest.execute("PRAGMA integrity_check").fetchone()[0]
dest.close()
source.close()
if check != "ok":
    sys.exit(f"integrity check failed: {check}")
PY

gzip -9 "$target"
chmod 600 "$target.gz"

# showcase photos: a plain copy of the media tree, if there is one
if [ -d "$MEDIA_DIR" ]; then
  cp -a "$MEDIA_DIR" "$BACKUP_DIR/daily/media-$stamp"
  chmod -R go-rwx "$BACKUP_DIR/daily/media-$stamp"
fi

# first backup of a month becomes the monthly backup (only if enabled)
if [ "$KEEP_MONTHLY" -gt 0 ] && ! ls "$BACKUP_DIR/monthly/usage-$month".sqlite3.gz >/dev/null 2>&1; then
  cp "$target.gz" "$BACKUP_DIR/monthly/usage-$month.sqlite3.gz"
  chmod 600 "$BACKUP_DIR/monthly/usage-$month.sqlite3.gz"
fi

# retention: newest N kept
ls -1t "$BACKUP_DIR"/daily/usage-*.sqlite3.gz 2>/dev/null | tail -n +"$((KEEP_DAILY + 1))" | xargs -r rm -f -- || true
# cp -a keeps the source mtime, so order by the stamp in the name instead
ls -1d "$BACKUP_DIR"/daily/media-* 2>/dev/null | sort -r | tail -n +"$((KEEP_DAILY + 1))" | xargs -r rm -rf -- || true
ls -1t "$BACKUP_DIR"/monthly/usage-*.sqlite3.gz 2>/dev/null | tail -n +"$((KEEP_MONTHLY + 1))" | xargs -r rm -f -- || true

echo "$(date -u +%FT%TZ) backup ok: $target.gz"
