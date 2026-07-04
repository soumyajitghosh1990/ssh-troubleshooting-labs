#!/usr/bin/env bash
# ==============================================================================
# LAB 1 SETUP: OpenSSH StrictModes Permissions Violation
# ==============================================================================

# Ensure the script is run with sudo
if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run this script with sudo: sudo ./setup.sh"
    exit 1
fi

LAB_USER="ssh_student1"
KEY_DIR="./test_keys"
PRIVATE_KEY_PATH="${KEY_DIR}/id_ed25519_student1"

echo "[*] Initializing Lab 1 environment..."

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

# 5. Populate the server-side authorized_keys file
USER_SSH_DIR="/home/${LAB_USER}/.ssh"
mkdir -p "$USER_SSH_DIR"
cat "$PRIVATE_KEY_PATH.pub" > "${USER_SSH_DIR}/authorized_keys"

# 6. BREAK THE ENVIRONMENT (The Tricky Part)
# Give the entire world write permissions to the home folder, .ssh directory, and keys file
chmod 777 "/home/${LAB_USER}"
chmod 777 "$USER_SSH_DIR"
chmod 777 "${USER_SSH_DIR}/authorized_keys"

# Ensure ownership belongs to the student user so ownership isn't the flaw
chown -R "${LAB_USER}:${LAB_USER}" "/home/${LAB_USER}"

# 7. Print actionable instructions for the student
echo -e "\n==============================================================================="
echo "🟢 LAB 1 IS LIVE!"
echo "==============================================================================="
echo "Your private key has been generated and saved locally to:"
echo "   $PRIVATE_KEY_PATH"
echo ""
echo "🚀 TASK: Try logging into the local machine as the student user using this key:"
echo "   ssh -i $PRIVATE_KEY_PATH ${LAB_USER}@localhost"
echo ""
echo "❓ WHAT TO EXPECT: It will reject your key and ask for a password anyway."
echo "📋 YOUR MISSION: Investigate why, check the logs, and fix the issue."
echo "==============================================================================="
