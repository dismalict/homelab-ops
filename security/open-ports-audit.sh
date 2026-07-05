#!/usr/bin/env bash
#
# open-ports-audit.sh
# Lists all listening TCP/UDP ports on this host along with the owning
# process, so you can spot anything unexpected.
#
# Usage:
#   ./open-ports-audit.sh

set -euo pipefail

echo "=== Listening ports on $(hostname) — $(date) ==="

if command -v ss &>/dev/null; then
    ss -tulnp 2>/dev/null | column -t
else
    netstat -tulnp 2>/dev/null | column -t
fi

echo ""
echo "=== UFW status (if installed) ==="
if command -v ufw &>/dev/null; then
    sudo ufw status verbose
else
    echo "ufw not installed."
fi
