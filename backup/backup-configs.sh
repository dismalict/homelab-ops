#!/usr/bin/env bash
#
# backup-configs.sh
# Archives key config directories on this host and copies the archive
# to a remote backup target (via rsync/scp).
#
# Usage:
#   ./backup-configs.sh

set -euo pipefail

HOSTNAME="$(hostname)"
DATE="$(date +%Y%m%d-%H%M%S)"
WORKDIR="/tmp/homelab-ops-backup"
ARCHIVE="${WORKDIR}/${HOSTNAME}-configs-${DATE}.tar.gz"

SECRETS_FILE="$(dirname "$0")/../inventory/secrets.env"
[[ -f "$SECRETS_FILE" ]] && source "$SECRETS_FILE"

# Adjust this list to whatever matters on your systems.
CONFIG_PATHS=(
    /etc/nginx
    /etc/ssh/sshd_config
    /etc/systemd/system
    /etc/fail2ban
    /etc/crontab
    /etc/hosts
)

mkdir -p "$WORKDIR"

echo "[INFO] Archiving configs on $HOSTNAME..."
tar -czf "$ARCHIVE" --ignore-failed-read "${CONFIG_PATHS[@]}" 2>/dev/null || true
echo "[INFO] Archive created: $ARCHIVE ($(du -h "$ARCHIVE" | cut -f1))"

if [[ -n "${BACKUP_REMOTE_HOST:-}" && -n "${BACKUP_REMOTE_PATH:-}" ]]; then
    echo "[INFO] Syncing to ${BACKUP_REMOTE_HOST}:${BACKUP_REMOTE_PATH}/${HOSTNAME}/"
    rsync -az --mkpath "$ARCHIVE" \
        "${BACKUP_REMOTE_HOST}:${BACKUP_REMOTE_PATH}/${HOSTNAME}/"
    echo "[OK] Remote sync complete."
else
    echo "[WARN] BACKUP_REMOTE_HOST/BACKUP_REMOTE_PATH not set — archive left in $WORKDIR"
fi

# Clean up local archives older than 3 days
find "$WORKDIR" -name "${HOSTNAME}-configs-*.tar.gz" -mtime +3 -delete
