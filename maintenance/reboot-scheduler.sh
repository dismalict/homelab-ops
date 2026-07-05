#!/usr/bin/env bash
#
# reboot-scheduler.sh
# Reboots the host only if /var/run/reboot-required exists AND no
# critical services show active connections (simple safety check).
# Intended for cron on non-critical hosts, or with a maintenance-window
# guard for critical ones.
#
# Usage:
#   ./reboot-scheduler.sh
#   ./reboot-scheduler.sh --force   # skip safety checks

set -euo pipefail

FORCE=false
[[ "${1:-}" == "--force" ]] && FORCE=true

if [[ ! -f /var/run/reboot-required ]]; then
    echo "[OK] No reboot required on $(hostname)."
    exit 0
fi

echo "[INFO] Reboot is required on $(hostname)."

if ! $FORCE; then
    ACTIVE_SSH=$(who | wc -l)
    if (( ACTIVE_SSH > 0 )); then
        echo "[WARN] $ACTIVE_SSH active session(s) detected — skipping reboot. Use --force to override."
        exit 1
    fi
fi

echo "[INFO] Rebooting $(hostname) now..."
sudo shutdown -r now
