#!/usr/bin/env bash
#
# vpn-status.sh
# Checks whether a WireGuard or OpenVPN tunnel is up, and alerts if down.
# Adjust INTERFACE / SERVICE_NAME for your setup.
#
# Usage:
#   ./vpn-status.sh wg0        # WireGuard interface name
#   ./vpn-status.sh openvpn@client

set -euo pipefail

TARGET="${1:?Usage: $0 <wireguard_interface | openvpn_service_name>}"

if command -v wg &>/dev/null && ip link show "$TARGET" &>/dev/null; then
    echo "[INFO] Checking WireGuard interface $TARGET..."
    if wg show "$TARGET" &>/dev/null; then
        echo "[OK] WireGuard interface $TARGET is up."
        wg show "$TARGET"
        exit 0
    else
        echo "[FAIL] WireGuard interface $TARGET is not active."
        exit 1
    fi
fi

if systemctl list-units --full -all | grep -q "$TARGET"; then
    echo "[INFO] Checking OpenVPN service $TARGET..."
    if systemctl is-active --quiet "$TARGET"; then
        echo "[OK] OpenVPN service $TARGET is active."
        exit 0
    else
        echo "[FAIL] OpenVPN service $TARGET is not active."
        exit 1
    fi
fi

echo "[ERROR] Could not find a WireGuard interface or systemd service matching '$TARGET'."
exit 2
