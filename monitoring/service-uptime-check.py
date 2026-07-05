#!/usr/bin/env python3
"""
service-uptime-check.py

Checks whether given TCP ports/services on remote hosts are reachable.
Reads host list from inventory/hosts.yml (or pass hosts manually).

Usage:
    ./service-uptime-check.py
    ./service-uptime-check.py --host 192.168.1.20 --port 443

Requires: pyyaml (pip install pyyaml --break-system-packages)
"""

import argparse
import socket
import sys
import yaml
from pathlib import Path
from datetime import datetime

DEFAULT_PORTS = {
    "web": [80, 443],
    "database": [5432],
    "monitoring": [3000, 9090],
}

INVENTORY_PATH = Path(__file__).resolve().parent.parent / "inventory" / "hosts.yml"


def check_port(host: str, port: int, timeout: float = 3.0) -> bool:
    try:
        with socket.create_connection((host, port), timeout=timeout):
            return True
    except (socket.timeout, ConnectionRefusedError, OSError):
        return False


def load_inventory():
    if not INVENTORY_PATH.exists():
        return []
    with open(INVENTORY_PATH) as f:
        data = yaml.safe_load(f)
    return data.get("hosts", [])


def main():
    parser = argparse.ArgumentParser(description="Check service/port reachability.")
    parser.add_argument("--host", help="Single host/IP to check")
    parser.add_argument("--port", type=int, help="Single port to check")
    args = parser.parse_args()

    timestamp = datetime.now().isoformat(timespec="seconds")
    failures = 0

    if args.host and args.port:
        targets = [{"name": args.host, "ip": args.host, "role": "manual"}]
        ports_by_role = {"manual": [args.port]}
    else:
        targets = load_inventory()
        ports_by_role = DEFAULT_PORTS

    if not targets:
        print("No hosts found. Provide --host/--port or populate inventory/hosts.yml")
        sys.exit(2)

    for host in targets:
        role = host.get("role", "")
        ports = ports_by_role.get(role, [])
        if not ports:
            continue
        for port in ports:
            ok = check_port(host["ip"], port)
            status = "UP" if ok else "DOWN"
            print(f"[{timestamp}] {host['name']} ({host['ip']}:{port}) -> {status}")
            if not ok:
                failures += 1

    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
