#!/usr/bin/env bash
#
# disk-usage-alert.sh
# Checks disk usage on this host and alerts if any mount exceeds threshold.
#
# Usage:
#   ./disk-usage-alert.sh [threshold_percent]
#
# Env (optional, loaded from inventory/secrets.env if present):
#   SLACK_WEBHOOK_URL / NTFY_TOPIC_URL

set -euo pipefail

THRESHOLD="${1:-85}"
HOSTNAME="$(hostname)"
SECRETS_FILE="$(dirname "$0")/../inventory/secrets.env"
[[ -f "$SECRETS_FILE" ]] && source "$SECRETS_FILE"

send_alert() {
    local message="$1"
    echo "[ALERT] $message"

    if [[ -n "${SLACK_WEBHOOK_URL:-}" ]]; then
        curl -s -X POST -H 'Content-type: application/json' \
            --data "{\"text\":\"$message\"}" "$SLACK_WEBHOOK_URL" >/dev/null || true
    fi

    if [[ -n "${NTFY_TOPIC_URL:-}" ]]; then
        curl -s -d "$message" "$NTFY_TOPIC_URL" >/dev/null || true
    fi
}

exit_code=0

# Exclude pseudo/virtual filesystems
while read -r line; do
    usage=$(echo "$line" | awk '{print $5}' | tr -d '%')
    mount=$(echo "$line" | awk '{print $6}')
    fs=$(echo "$line" | awk '{print $1}')

    if [[ "$usage" =~ ^[0-9]+$ ]] && (( usage >= THRESHOLD )); then
        send_alert "[$HOSTNAME] Disk usage on $mount ($fs) is at ${usage}% (threshold: ${THRESHOLD}%)"
        exit_code=1
    fi
done < <(df -hP -x tmpfs -x devtmpfs -x squashfs | tail -n +2)

if [[ $exit_code -eq 0 ]]; then
    echo "[OK] All mounts on $HOSTNAME are below ${THRESHOLD}% usage."
fi

exit $exit_code
