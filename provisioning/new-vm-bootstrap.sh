#!/usr/bin/env bash
#
# new-vm-bootstrap.sh
# Baseline setup for a freshly provisioned Debian/Ubuntu VM:
# updates, essential packages, timezone, hostname, and calls out to
# user-setup.sh and ssh-hardening.sh.
#
# Usage (run as root or with sudo on the new VM):
#   ./new-vm-bootstrap.sh <hostname>

set -euo pipefail

NEW_HOSTNAME="${1:?Usage: $0 <hostname>}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[INFO] Setting hostname to $NEW_HOSTNAME..."
hostnamectl set-hostname "$NEW_HOSTNAME"
echo "127.0.1.1   $NEW_HOSTNAME" >> /etc/hosts

echo "[INFO] Setting timezone (adjust as needed)..."
timedatectl set-timezone America/Chicago

echo "[INFO] Updating and installing baseline packages..."
apt-get update -qq
apt-get install -y -qq \
    curl wget vim git htop unattended-upgrades \
    ufw fail2ban net-tools ca-certificates

echo "[INFO] Enabling unattended security upgrades..."
dpkg-reconfigure -f noninteractive unattended-upgrades

echo "[INFO] Enabling basic firewall (allow SSH only by default)..."
ufw allow OpenSSH
ufw --force enable

echo "[INFO] Running user-setup.sh..."
"${SCRIPT_DIR}/user-setup.sh"

echo "[INFO] Running ssh-hardening.sh..."
"${SCRIPT_DIR}/ssh-hardening.sh"

echo "[OK] Bootstrap complete for $NEW_HOSTNAME. Reboot recommended."
