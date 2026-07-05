#!/usr/bin/env python3
"""
bandwidth-monitor.py

Samples network interface throughput over an interval and reports
average bandwidth usage. Useful for spotting a host/VM hogging bandwidth.

Usage:
    ./bandwidth-monitor.py eth0 --interval 5
"""

import argparse
import time
from pathlib import Path

NET_DEV = Path("/proc/net/dev")


def read_bytes(interface: str):
    with open(NET_DEV) as f:
        for line in f:
            if interface + ":" in line:
                parts = line.split(":")[1].split()
                rx_bytes = int(parts[0])
                tx_bytes = int(parts[8])
                return rx_bytes, tx_bytes
    raise ValueError(f"Interface '{interface}' not found in {NET_DEV}")


def human_readable(num_bytes_per_sec: float) -> str:
    for unit in ["B/s", "KB/s", "MB/s", "GB/s"]:
        if num_bytes_per_sec < 1024:
            return f"{num_bytes_per_sec:.2f} {unit}"
        num_bytes_per_sec /= 1024
    return f"{num_bytes_per_sec:.2f} TB/s"


def main():
    parser = argparse.ArgumentParser(description="Monitor interface bandwidth.")
    parser.add_argument("interface", help="Network interface, e.g. eth0")
    parser.add_argument("--interval", type=float, default=5.0, help="Sample interval in seconds")
    parser.add_argument("--count", type=int, default=0, help="Number of samples (0 = infinite)")
    args = parser.parse_args()

    print(f"Monitoring {args.interface} every {args.interval}s (Ctrl+C to stop)...")
    rx_prev, tx_prev = read_bytes(args.interface)

    samples = 0
    try:
        while args.count == 0 or samples < args.count:
            time.sleep(args.interval)
            rx_now, tx_now = read_bytes(args.interface)

            rx_rate = (rx_now - rx_prev) / args.interval
            tx_rate = (tx_now - tx_prev) / args.interval

            print(f"[{args.interface}] RX: {human_readable(rx_rate)}  TX: {human_readable(tx_rate)}")

            rx_prev, tx_prev = rx_now, tx_now
            samples += 1
    except KeyboardInterrupt:
        print("\nStopped.")


if __name__ == "__main__":
    main()
