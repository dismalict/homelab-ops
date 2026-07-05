#!/usr/bin/env bash
#
# ssh-hardening.sh
# Applies basic SSH hardening: disable root login, disable password auth,
# change default port (optional), restart sshd.
#
# IMPORTANT: Make sure you have a working SSH key installed for an admin
# user (see user-setup.sh) BEFORE running this, or you may lock yourself out.
#
# Usage:
#   ./ssh-hardening.sh [ssh_port]

set -euo pipefail

SSH_PORT="${1:-22}"
SSHD_CONFIG="/etc/ssh/sshd_config"
BACKUP="${SSHD_CONFIG}.bak.$(date +%Y%m%d%H%M%S)"

echo "[INFO] Backing up current sshd_config to $BACKUP"
cp "$SSHD_CONFIG" "$BACKUP"

set_option() {
    local key="$1"
    local value="$2"
    if grep -qE "^\s*#?\s*${key}\s+" "$SSHD_CONFIG"; then
        sed -i -E "s|^\s*#?\s*${key}\s+.*|${key} ${value}|" "$SSHD_CONFIG"
    else
        echo "${key} ${value}" >> "$SSHD_CONFIG"
    fi
}

echo "[INFO] Applying hardened SSH settings..."
set_option "PermitRootLogin" "no"
set_option "PasswordAuthentication" "no"
set_option "ChallengeResponseAuthentication" "no"
set_option "X11Forwarding" "no"
set_option "MaxAuthTries" "3"
set_option "Port" "$SSH_PORT"

echo "[INFO] Validating sshd config..."
sshd -t

echo "[INFO] Restarting sshd..."
systemctl restart sshd

echo "[OK] SSH hardened. Listening on port $SSH_PORT. Root login and password auth disabled."
echo "[REMINDER] Test a new SSH connection in a separate terminal before closing this session."
