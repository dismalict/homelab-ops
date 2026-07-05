#!/usr/bin/env bash
#
# log-rotation-check.sh
# Flags log files that have grown too large without being rotated,
# which usually means logrotate isn't configured for that path.
#
# Usage:
#   ./log-rotation-check.sh [size_threshold_mb] [search_dir]

set -euo pipefail

THRESHOLD_MB="${1:-500}"
SEARCH_DIR="${2:-/var/log}"

echo "[INFO] Scanning $SEARCH_DIR for log files over ${THRESHOLD_MB}MB..."

found=0
while IFS= read -r -d '' file; do
    size_mb=$(du -m "$file" | cut -f1)
    echo "[WARN] $file is ${size_mb}MB (threshold: ${THRESHOLD_MB}MB)"
    ((found++))
done < <(find "$SEARCH_DIR" -type f -name "*.log" -size "+${THRESHOLD_MB}M" -print0 2>/dev/null)

if (( found == 0 )); then
    echo "[OK] No oversized log files found in $SEARCH_DIR."
else
    echo "[INFO] $found log file(s) exceed the threshold. Check logrotate config for these paths."
fi
