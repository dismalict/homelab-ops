#!/usr/bin/env bash
#
# backup-databases.sh
# Dumps PostgreSQL (or MySQL) databases and syncs them off-host.
# Extend/duplicate for other DB engines as needed.
#
# Usage:
#   ./backup-databases.sh

set -euo pipefail

DATE="$(date +%Y%m%d-%H%M%S)"
WORKDIR="/tmp/homelab-ops-db-backup"
mkdir -p "$WORKDIR"

SECRETS_FILE="$(dirname "$0")/../inventory/secrets.env"
[[ -f "$SECRETS_FILE" ]] && source "$SECRETS_FILE"

: "${PG_HOST:?Set PG_HOST in secrets.env}"
: "${PG_USER:?Set PG_USER in secrets.env}"
: "${PG_PASSWORD:?Set PG_PASSWORD in secrets.env}"

export PGPASSWORD="$PG_PASSWORD"

echo "[INFO] Dumping all databases from $PG_HOST..."
DUMP_FILE="${WORKDIR}/pg-all-${DATE}.sql.gz"

pg_dumpall -h "$PG_HOST" -U "$PG_USER" | gzip > "$DUMP_FILE"
echo "[INFO] Dump complete: $DUMP_FILE ($(du -h "$DUMP_FILE" | cut -f1))"

if [[ -n "${BACKUP_REMOTE_HOST:-}" && -n "${BACKUP_REMOTE_PATH:-}" ]]; then
    rsync -az --mkpath "$DUMP_FILE" \
        "${BACKUP_REMOTE_HOST}:${BACKUP_REMOTE_PATH}/databases/"
    echo "[OK] Synced dump to remote backup target."
else
    echo "[WARN] No remote target configured — dump left in $WORKDIR"
fi

# Keep only the last 7 local dumps
find "$WORKDIR" -name "pg-all-*.sql.gz" -mtime +7 -delete

unset PGPASSWORD
