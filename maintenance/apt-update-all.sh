#!/usr/bin/env bash
#
# apt-update-all.sh
# Updates apt package lists and upgrades packages, with a summary report.
# Intended to run locally on each Debian/Ubuntu host (via cron or SSH loop).
#
# Usage:
#   ./apt-update-all.sh            # upgrade
#   ./apt-update-all.sh --dry-run  # show what would be upgraded only

set -euo pipefail

HOSTNAME="$(hostname)"
DRY_RUN=false
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true

echo "[INFO] Updating package lists on $HOSTNAME..."
sudo apt-get update -qq

UPGRADABLE=$(apt list --upgradable 2>/dev/null | grep -v "^Listing" || true)

if [[ -z "$UPGRADABLE" ]]; then
    echo "[OK] $HOSTNAME is up to date. No packages to upgrade."
    exit 0
fi

echo "[INFO] Packages available for upgrade on $HOSTNAME:"
echo "$UPGRADABLE"

if $DRY_RUN; then
    echo "[DRY-RUN] Skipping actual upgrade."
    exit 0
fi

sudo apt-get upgrade -y -qq
sudo apt-get autoremove -y -qq
sudo apt-get autoclean -qq

echo "[OK] Upgrade complete on $HOSTNAME."

if [[ -f /var/run/reboot-required ]]; then
    echo "[WARN] Reboot required on $HOSTNAME after this update."
fi
