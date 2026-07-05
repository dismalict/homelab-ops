#!/usr/bin/env bash
#
# firewall-rules-sync.sh
# Applies a baseline set of UFW rules from a version-controlled rules
# file, so firewall policy stays consistent and auditable across hosts.
#
# Usage:
#   ./firewall-rules-sync.sh rules/baseline.rules

set -euo pipefail

RULES_FILE="${1:?Usage: $0 <rules_file>}"

if [[ ! -f "$RULES_FILE" ]]; then
    echo "[ERROR] Rules file not found: $RULES_FILE"
    exit 1
fi

if ! command -v ufw &>/dev/null; then
    echo "[ERROR] ufw is not installed on this host."
    exit 1
fi

echo "[INFO] Resetting UFW to defaults (deny incoming, allow outgoing)..."
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing

echo "[INFO] Applying rules from $RULES_FILE..."
while IFS= read -r rule; do
    [[ -z "$rule" || "$rule" =~ ^# ]] && continue
    echo "  ufw $rule"
    sudo ufw $rule
done < "$RULES_FILE"

echo "[INFO] Enabling UFW..."
sudo ufw --force enable
sudo ufw status verbose

# Example rules/baseline.rules content:
#   allow OpenSSH
#   allow 80/tcp
#   allow 443/tcp
#   allow from 192.168.1.0/24 to any port 5432
