#!/usr/bin/env bash
#
# restic-wrapper.sh
# Thin wrapper around restic for consistent snapshotting of important
# directories to a configured repository (local, SFTP, S3, B2, etc).
#
# Usage:
#   ./restic-wrapper.sh backup
#   ./restic-wrapper.sh snapshots
#   ./restic-wrapper.sh check

set -euo pipefail

SECRETS_FILE="$(dirname "$0")/../inventory/secrets.env"
[[ -f "$SECRETS_FILE" ]] && source "$SECRETS_FILE"

: "${RESTIC_REPOSITORY:?Set RESTIC_REPOSITORY in secrets.env}"
: "${RESTIC_PASSWORD:?Set RESTIC_PASSWORD in secrets.env}"

export RESTIC_REPOSITORY
export RESTIC_PASSWORD

# Adjust to the paths you actually want snapshotted on this host.
BACKUP_PATHS=(
    /etc
    /home
    /var/www
)

ACTION="${1:-backup}"

case "$ACTION" in
    backup)
        restic backup "${BACKUP_PATHS[@]}" \
            --exclude-caches \
            --tag "$(hostname)"
        ;;
    snapshots)
        restic snapshots
        ;;
    check)
        restic check
        ;;
    prune)
        restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune
        ;;
    *)
        echo "Usage: $0 {backup|snapshots|check|prune}"
        exit 1
        ;;
esac
