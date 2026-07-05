#!/usr/bin/env bash
#
# cert-expiry-check.sh
# Checks TLS certificate expiry for one or more domains/hosts.
#
# Usage:
#   ./cert-expiry-check.sh example.com [warn_days]
#   ./cert-expiry-check.sh -f domains.txt [warn_days]

set -euo pipefail

WARN_DAYS_DEFAULT=14
DOMAINS=()

if [[ "${1:-}" == "-f" ]]; then
    mapfile -t DOMAINS < "$2"
    WARN_DAYS="${3:-$WARN_DAYS_DEFAULT}"
else
    DOMAINS=("${1:?Usage: $0 <domain> [warn_days]  OR  $0 -f domains.txt [warn_days]}")
    WARN_DAYS="${2:-$WARN_DAYS_DEFAULT}"
fi

exit_code=0

for domain in "${DOMAINS[@]}"; do
    [[ -z "$domain" ]] && continue

    expiry_date=$(echo | openssl s_client -servername "$domain" -connect "$domain:443" 2>/dev/null \
        | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)

    if [[ -z "$expiry_date" ]]; then
        echo "[ERROR] Could not retrieve certificate for $domain"
        exit_code=1
        continue
    fi

    expiry_epoch=$(date -d "$expiry_date" +%s)
    now_epoch=$(date +%s)
    days_left=$(( (expiry_epoch - now_epoch) / 86400 ))

    if (( days_left <= WARN_DAYS )); then
        echo "[WARN] $domain certificate expires in $days_left days ($expiry_date)"
        exit_code=1
    else
        echo "[OK] $domain certificate valid for $days_left more days"
    fi
done

exit $exit_code
