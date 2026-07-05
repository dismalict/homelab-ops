#!/usr/bin/env bash
#
# prune-old-backups.sh
# Deletes local/remote backup archives older than a retention window.
# Use alongside restic-wrapper.sh's own snapshot pruning if you use restic
# for everything — this is aimed at raw tar/sql.gz dumps.
#
# Usage:
#   ./prune-old-backups.sh /path/to/backups 30   # keep last 30 days

set -euo pipefail

BACKUP_DIR="${1:?Usage: $0 <backup_dir> [retention_days]}"
RETENTION_DAYS="${2:-30}"

if [[ ! -d "$BACKUP_DIR" ]]; then
    echo "[ERROR] Backup directory not found: $BACKUP_DIR"
    exit 1
fi

echo "[INFO] Pruning backups older than $RETENTION_DAYS days in $BACKUP_DIR"

deleted=0
while IFS= read -r -d '' file; do
    echo "  removing: $file"
    rm -f "$file"
    ((deleted++))
done < <(find "$BACKUP_DIR" -type f \( -name "*.tar.gz" -o -name "*.sql.gz" \) -mtime "+${RETENTION_DAYS}" -print0)

echo "[OK] Removed $deleted old backup file(s)."
