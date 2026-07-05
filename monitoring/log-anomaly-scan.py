#!/usr/bin/env python3
"""
log-anomaly-scan.py

Tails a log file and flags lines matching common error/anomaly patterns.
Meant to be run periodically via cron against system or app logs.

Usage:
    ./log-anomaly-scan.py /var/log/syslog
    ./log-anomaly-scan.py /var/log/nginx/error.log --lines 500
"""

import argparse
import re
import sys
from pathlib import Path

PATTERNS = [
    r"\berror\b",
    r"\bfailed\b",
    r"\bfailure\b",
    r"\bcritical\b",
    r"\bpanic\b",
    r"\bout of memory\b",
    r"\bsegfault\b",
    r"\bconnection refused\b",
    r"\bunauthorized\b",
    r"\btimed? ?out\b",
]

COMBINED_PATTERN = re.compile("|".join(PATTERNS), re.IGNORECASE)


def tail(path: Path, lines: int):
    with open(path, "r", errors="ignore") as f:
        return f.readlines()[-lines:]


def main():
    parser = argparse.ArgumentParser(description="Scan a log file for anomalies.")
    parser.add_argument("logfile", type=Path, help="Path to log file")
    parser.add_argument("--lines", type=int, default=1000, help="Lines to scan from the end")
    args = parser.parse_args()

    if not args.logfile.exists():
        print(f"Log file not found: {args.logfile}")
        sys.exit(2)

    matches = [
        line.strip()
        for line in tail(args.logfile, args.lines)
        if COMBINED_PATTERN.search(line)
    ]

    if matches:
        print(f"[ANOMALIES] {len(matches)} suspicious lines found in {args.logfile}:")
        for line in matches[-50:]:  # cap output
            print(f"  {line}")
        sys.exit(1)
    else:
        print(f"[OK] No anomalies found in last {args.lines} lines of {args.logfile}")
        sys.exit(0)


if __name__ == "__main__":
    main()
