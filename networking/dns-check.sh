#!/usr/bin/env bash
#
# dns-check.sh
# Verifies that a list of domains/hosts resolve correctly and compares
# against expected IPs if provided.
#
# Usage:
#   ./dns-check.sh domains.txt
#
# domains.txt format (one per line):
#   example.com
#   internal.local 192.168.1.50   (domain + expected IP, optional)

set -euo pipefail

FILE="${1:?Usage: $0 <domains_file>}"

if [[ ! -f "$FILE" ]]; then
    echo "[ERROR] File not found: $FILE"
    exit 1
fi

exit_code=0

while read -r domain expected_ip; do
    [[ -z "$domain" || "$domain" =~ ^# ]] && continue

    resolved_ip=$(dig +short "$domain" | tail -n1)

    if [[ -z "$resolved_ip" ]]; then
        echo "[FAIL] $domain did not resolve."
        exit_code=1
        continue
    fi

    if [[ -n "${expected_ip:-}" && "$resolved_ip" != "$expected_ip" ]]; then
        echo "[MISMATCH] $domain resolved to $resolved_ip, expected $expected_ip"
        exit_code=1
    else
        echo "[OK] $domain -> $resolved_ip"
    fi
done < "$FILE"

exit $exit_code
