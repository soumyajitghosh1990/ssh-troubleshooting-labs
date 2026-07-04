#!/usr/bin/env bash
# ==============================================================================
# LAB 3 SETUP: authorized_keys Configuration Syntax Error
# ==============================================================================

if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run this script with sudo: sudo ./setup.sh"
    exit 1
fi

LAB_USER="ssh_student3"
KEY_DIR="./test_keys"
PRIVATE_KEY_PATH="${KEY_DIR}/id_ed25519_student3"

echo "[*] Initializing Lab 3 environment..."

# 1. Clean up any leftover artifacts from previous runs
userdel -r "$LAB_USER" 2>/dev/null
rm -rf "$KEY_DIR"

# 2. Create the test user account
useradd -m -s /bin/bash "$LAB_USER"

# 3. Create the local directory to hand the private key to the student
mkdir -p "$KEY_DIR"

# 4. Generate a REAL temporary SSH key pair for testing
echo "[*] Generating a temporary SSH key pair for the student..."
ssh-keygen -t ed25519 -N "" -f "$PRIVATE_KEY_PATH" -q
chown "$SUDO_USER:$SUDO_USER" "$PRIVATE_KEY_PATH" "$PRIVATE_KEY_PATH.pub"

# 5. Populate the server-side authorized_keys file WITH BROKEN SYNTAX
USER_SSH_DIR="/home/${LAB_USER}/.ssh"
mkdir -p "$USER_SSH_DIR"

# READ THE TRAP: We wrap an options directive inside the executable's double quotes
RAW_PUB_KEY=$(cat "$PRIVATE_KEY_PATH.pub")
echo "command=\"/usr/bin/uptime,no-pty\" $RAW_PUB_KEY" > "${USER_SSH_DIR}/authorized_keys"

# 6. Set correct permissions and ownership so ONLY the syntax is broken
chmod 700 "$USER_SSH_DIR"
chmod 600 "${USER_SSH_DIR}/authorized_keys"
chmod 755 "/home/${LAB_USER}"
chown -R "${LAB_USER}:${LAB_USER}" "/home/${LAB_USER}"

echo -e "\n==============================================================================="
echo "🟢 LAB 3 IS LIVE!"
echo "==============================================================================="
echo "Your private key has been generated and saved locally to:"
echo "   $PRIVATE_KEY_PATH"
echo ""
echo "🚀 TASK: Try logging into the local machine as the student user using this key:"
echo "   ssh -i $PRIVATE_KEY_PATH ${LAB_USER}@localhost"
echo ""
echo "❓ WHAT TO EXPECT: The server drops the connection instantly, or complains about bad key options in the logs."
echo "📋 YOUR MISSION: Locate the underlying administrative failure and resolve it."
echo "==============================================================================="
