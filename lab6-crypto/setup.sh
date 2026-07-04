#!/usr/bin/env bash
# ==============================================================================
# LAB 6 SETUP: Service-Level Cryptographic Policy Mismatch
# ==============================================================================

if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run this script with sudo: sudo ./setup.sh"
    exit 1
fi

LAB_USER="ssh_student6"
KEY_DIR="./test_keys"
PRIVATE_KEY_PATH="${KEY_DIR}/id_ed25519_student6"
SSHD_DROPIN="/etc/ssh/sshd_config.d/lab6_crypto.conf"

echo "[*] Initializing Lab 6 environment..."

# 1. Clean up any leftover artifacts from previous runs
userdel -r "$LAB_USER" 2>/dev/null
rm -rf "$KEY_DIR"
rm -f "$SSHD_DROPIN"

# 2. Create the test user account
useradd -m -s /bin/bash "$LAB_USER"

# 3. Create the local directory to hand the private key to the student
mkdir -p "$KEY_DIR"

# 4. Generate a modern Ed25519 key pair for testing
echo "[*] Generating a modern Ed25519 key pair for the student..."
ssh-keygen -t ed25519 -N "" -f "$PRIVATE_KEY_PATH" -q
chown "$SUDO_USER:$SUDO_USER" "$PRIVATE_KEY_PATH" "$PRIVATE_KEY_PATH.pub"

# 5. Populate the server-side authorized_keys file normally (clean)
USER_SSH_DIR="/home/${LAB_USER}/.ssh"
mkdir -p "$USER_SSH_DIR"
cat "$PRIVATE_KEY_PATH.pub" > "${USER_SSH_DIR}/authorized_keys"

# 6. Set correct permissions and ownership
chmod 700 "$USER_SSH_DIR"
chmod 600 "${USER_SSH_DIR}/authorized_keys"
chmod 755 "/home/${LAB_USER}"
chown -R "${LAB_USER}:${LAB_USER}" "/home/${LAB_USER}"

# 7. THE TRAP: Write a Match block to the system's sshd config drop-in folder
# This explicitly subtracts the ed25519 algorithm ONLY for this user account.
echo "[*] Injecting targeted SSH daemon restriction block..."
mkdir -p /etc/ssh/sshd_config.d
cat << EOF > "$SSHD_DROPIN"
Match User $LAB_USER
    PubkeyAcceptedAlgorithms -ssh-ed25519
EOF

# Restart the SSH service to pick up the configuration drop-in safely
if systemctl is-active --quiet sshd; then
    systemctl restart sshd
elif systemctl is-active --quiet ssh; then
    systemctl restart ssh
fi

echo -e "\n==============================================================================="
echo "🟢 LAB 6 IS LIVE!"
echo "==============================================================================="
echo "Your private key has been generated and saved locally to:"
echo "   $PRIVATE_KEY_PATH"
echo ""
echo "🚀 TASK: Try logging into the local machine as the student user using this key:"
echo "   ssh -i $PRIVATE_KEY_PATH ${LAB_USER}@localhost"
echo ""
echo "❓ WHAT TO EXPECT: The server will fall back to asking for a password."
echo "📋 YOUR MISSION: Locate the underlying administrative failure and resolve it."
echo "==============================================================================="
