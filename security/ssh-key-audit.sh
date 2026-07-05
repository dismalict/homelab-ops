#!/usr/bin/env bash
#
# ssh-key-audit.sh
# Lists all authorized_keys entries for every user on this host, so you
# can review who has SSH access and spot stale/unknown keys.
#
# Usage:
#   ./ssh-key-audit.sh

set -euo pipefail

echo "=== SSH authorized_keys audit for $(hostname) — $(date) ==="

while IFS=: read -r user _ uid _ _ home _; do
    [[ "$uid" -lt 1000 && "$uid" -ne 0 ]] && continue  # skip system accounts except root
    key_file="${home}/.ssh/authorized_keys"
    if [[ -f "$key_file" ]]; then
        echo ""
        echo "--- User: $user ($key_file) ---"
        while IFS= read -r line; do
            [[ -z "$line" || "$line" =~ ^# ]] && continue
            comment=$(echo "$line" | awk '{print $NF}')
            fingerprint=$(echo "$line" | ssh-keygen -lf /dev/stdin 2>/dev/null | awk '{print $2}')
            echo "  fingerprint: ${fingerprint:-unknown}  comment: ${comment}"
        done < "$key_file"
    fi
done < /etc/passwd
