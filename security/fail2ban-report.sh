#!/usr/bin/env bash
#
# fail2ban-report.sh
# Summarizes currently banned IPs and recent ban activity across all
# configured fail2ban jails.
#
# Usage:
#   ./fail2ban-report.sh

set -euo pipefail

if ! command -v fail2ban-client &>/dev/null; then
    echo "[ERROR] fail2ban-client not found. Is fail2ban installed?"
    exit 1
fi

echo "=== fail2ban report for $(hostname) — $(date) ==="

JAILS=$(sudo fail2ban-client status | grep "Jail list" | sed -E 's/.*:\s*//; s/,//g')

if [[ -z "$JAILS" ]]; then
    echo "[INFO] No active jails found."
    exit 0
fi

for jail in $JAILS; do
    echo ""
    echo "--- Jail: $jail ---"
    sudo fail2ban-client status "$jail"
done

echo ""
echo "=== Recent bans (last 50 lines from fail2ban.log) ==="
grep "Ban" /var/log/fail2ban.log 2>/dev/null | tail -n 50 || echo "No ban log entries found."
