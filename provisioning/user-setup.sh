#!/usr/bin/env bash
#
# user-setup.sh
# Creates an admin user with sudo access and installs an SSH public key,
# as part of new VM bootstrap. Edit ADMIN_USER and PUBKEY before running,
# or pass them as arguments.
#
# Usage:
#   ./user-setup.sh [username] [path_to_pubkey]

set -euo pipefail

ADMIN_USER="${1:-opsadmin}"
PUBKEY_PATH="${2:-$HOME/.ssh/id_ed25519_ops.pub}"

if ! id "$ADMIN_USER" &>/dev/null; then
    echo "[INFO] Creating user $ADMIN_USER..."
    adduser --disabled-password --gecos "" "$ADMIN_USER"
    usermod -aG sudo "$ADMIN_USER"
else
    echo "[INFO] User $ADMIN_USER already exists, skipping creation."
fi

USER_SSH_DIR="/home/${ADMIN_USER}/.ssh"
mkdir -p "$USER_SSH_DIR"

if [[ -f "$PUBKEY_PATH" ]]; then
    cat "$PUBKEY_PATH" >> "${USER_SSH_DIR}/authorized_keys"
    echo "[INFO] Installed SSH key from $PUBKEY_PATH for $ADMIN_USER."
else
    echo "[WARN] Public key not found at $PUBKEY_PATH — add authorized_keys manually."
fi

chmod 700 "$USER_SSH_DIR"
chmod 600 "${USER_SSH_DIR}/authorized_keys" 2>/dev/null || true
chown -R "${ADMIN_USER}:${ADMIN_USER}" "$USER_SSH_DIR"

# Allow passwordless sudo for this admin user (optional — comment out if undesired)
echo "${ADMIN_USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/90-${ADMIN_USER}"
chmod 440 "/etc/sudoers.d/90-${ADMIN_USER}"

echo "[OK] User $ADMIN_USER configured."
