#!/usr/bin/env bash
# Deploy ai_backend/ from a git checkout to the install directory.
#
#   deploy.sh --source /path/to/checkout --target /home/lappy/all_projects/platepal-tracker-ai \
#             --restart "sudo systemctl restart platepal-tracker-ai"
#
# Steps: run the test suite, take an online SQLite backup, snapshot the current code,
# rsync the new code (data/ and .env are never touched), write DEPLOYED_COMMIT, restart,
# health check. If the health check fails the previous code AND the pre-deploy database
# are restored and the service is restarted again.
#
# Why the database is restored too: the new version rewrites cloud dishes as enc:v2
# on first start, which older code cannot read. Changes made during the failed window
# are lost; that window is a few seconds.
#
# Options:
#   --source DIR        git checkout containing ai_backend/ (required, must be clean)
#   --target DIR        install directory (required)
#   --restart CMD       command that (re)starts the service (required)
#   --health-cmd CMD    must exit 0 when healthy
#                       (default: curl -fsS http://127.0.0.1:8092/healthz | grep -q '"status": "ok"')
#   --health-timeout S  seconds to wait for a healthy service (default 30)
#   --backup-dir DIR    where pre-deploy backups go (default: TARGET/data/backups/predeploy)
#   --skip-tests        do not run the unit tests (not recommended)
#   --allow-dirty       deploy a checkout with uncommitted changes (recorded as -dirty)
set -euo pipefail
umask 077

SOURCE="" TARGET="" RESTART="" BACKUP_DIR="" SKIP_TESTS=0 ALLOW_DIRTY=0 HEALTH_TIMEOUT=30
HEALTH_CMD="curl -fsS http://127.0.0.1:8092/healthz | grep -q '\"status\": \"ok\"'"

die() { echo "deploy: $*" >&2; exit 1; }
while [ $# -gt 0 ]; do
  case "$1" in
    --source) SOURCE="$2"; shift 2;;
    --target) TARGET="$2"; shift 2;;
    --restart) RESTART="$2"; shift 2;;
    --health-cmd) HEALTH_CMD="$2"; shift 2;;
    --health-timeout) HEALTH_TIMEOUT="$2"; shift 2;;
    --backup-dir) BACKUP_DIR="$2"; shift 2;;
    --skip-tests) SKIP_TESTS=1; shift;;
    --allow-dirty) ALLOW_DIRTY=1; shift;;
    -h|--help) sed -n '2,30p' "$0"; exit 0;;
    *) die "unknown option: $1";;
  esac
done
[ -n "$SOURCE" ] && [ -n "$TARGET" ] && [ -n "$RESTART" ] || die "--source, --target and --restart are required"
[ -d "$SOURCE/ai_backend" ] || die "no ai_backend/ in $SOURCE"
git -C "$SOURCE" rev-parse --git-dir >/dev/null 2>&1 || die "$SOURCE is not a git checkout"
mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"
SOURCE="$(cd "$SOURCE" && pwd)"
BACKUP_DIR="${BACKUP_DIR:-$TARGET/data/backups/predeploy}"

SHA="$(git -C "$SOURCE" rev-parse HEAD)"
if ! git -C "$SOURCE" diff --quiet HEAD -- ai_backend; then
  [ "$ALLOW_DIRTY" = 1 ] || die "ai_backend has uncommitted changes (use --allow-dirty to override)"
  SHA="$SHA-dirty"
fi
echo "deploying $SHA to $TARGET"

if [ "$SKIP_TESTS" = 0 ]; then
  echo "running tests"
  (cd "$SOURCE/ai_backend" && PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests >/dev/null) \
    || die "tests failed, nothing deployed"
fi

DB="$TARGET/data/usage.sqlite3"
BACKUP=""
if [ -f "$DB" ]; then
  mkdir -p "$BACKUP_DIR"
  BACKUP="$BACKUP_DIR/pre-deploy-$(date -u +%Y%m%dT%H%M%SZ)-$$.sqlite3"
  python3 - "$DB" "$BACKUP" <<'PY'
import sqlite3, sys
source = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True, timeout=30)
dest = sqlite3.connect(sys.argv[2])
with dest:
    source.backup(dest)
ok = dest.execute("PRAGMA integrity_check").fetchone()[0]
dest.close(); source.close()
sys.exit(0 if ok == "ok" else f"integrity check failed: {ok}")
PY
  chmod 600 "$BACKUP"
  echo "database backup: $BACKUP"
fi

ROLLBACK="$(mktemp -d "${TARGET}.rollback.XXXXXX")"
trap 'rm -rf "$ROLLBACK"' EXIT
RSYNC_EXCLUDES=(--exclude data/ --exclude .env --exclude __pycache__/ --exclude '*.pyc' --exclude '.git*')
rsync -a "${RSYNC_EXCLUDES[@]}" "$TARGET/" "$ROLLBACK/"
rsync -a --checksum --delete "${RSYNC_EXCLUDES[@]}" "$SOURCE/ai_backend/" "$TARGET/"
echo "$SHA" > "$TARGET/DEPLOYED_COMMIT"

healthy() {
  local deadline=$((SECONDS + HEALTH_TIMEOUT))
  while [ $SECONDS -lt $deadline ]; do
    if bash -c "$HEALTH_CMD" >/dev/null 2>&1; then return 0; fi
    sleep 1
  done
  return 1
}

echo "restarting"
bash -c "$RESTART"
if healthy; then
  echo "deployed $SHA"
  exit 0
fi

echo "deploy: health check failed, rolling back" >&2
rsync -a --checksum --delete "${RSYNC_EXCLUDES[@]}" "$ROLLBACK/" "$TARGET/"
if [ -n "$BACKUP" ]; then
  python3 - "$BACKUP" "$DB" <<'PY'
import sqlite3, sys
source = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
dest = sqlite3.connect(sys.argv[2], timeout=30)
source.backup(dest)
dest.close(); source.close()
PY
  echo "database restored from $BACKUP" >&2
fi
bash -c "$RESTART" || true
if healthy; then
  echo "deploy: rolled back, previous version is running" >&2
else
  echo "deploy: ROLLBACK ALSO UNHEALTHY, check the service manually" >&2
fi
exit 1
