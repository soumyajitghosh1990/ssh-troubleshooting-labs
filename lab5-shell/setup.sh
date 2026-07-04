#!/usr/bin/env bash
# ==============================================================================
# LAB 5 SETUP: Restricted or Invalid User Shell Mismatch
# ==============================================================================

if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run this script with sudo: sudo ./setup.sh"
    exit 1
fi

LAB_USER="ssh_student5"
KEY_DIR="./test_keys"
PRIVATE_KEY_PATH="${KEY_DIR}/id_ed25519_student5"

echo "[*] Initializing Lab 5 environment..."

# 1. Clean up any leftover artifacts from previous runs
userdel -r "$LAB_USER" 2>/dev/null
rm -rf "$KEY_DIR"

# 2. Create the test user account WITH A BROKEN LOGIN SHELL
# Assign /usr/sbin/nologin (or /bin/false if nologin isn't found)
TARGET_SHELL="/usr/sbin/nologin"
if [ ! -f "$TARGET_SHELL" ]; then
    TARGET_SHELL="/bin/false"
fi
useradd -m -s "$TARGET_SHELL" "$LAB_USER"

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

# 6. Set core ownership and textbook permissions
chmod 700 "$USER_SSH_DIR"
chmod 600 "${USER_SSH_DIR}/authorized_keys"
chmod 755 "/home/${LAB_USER}"
chown -R "${LAB_USER}:${LAB_USER}" "/home/${LAB_USER}"

echo -e "\n==============================================================================="
echo "🟢 LAB 5 IS LIVE!"
echo "==============================================================================="
echo "Your private key has been generated and saved locally to:"
echo "   $PRIVATE_KEY_PATH"
echo ""
echo "🚀 TASK: Try logging into the local machine as the student user using this key:"
echo "   ssh -i $PRIVATE_KEY_PATH ${LAB_USER}@localhost"
echo ""
echo "❓ WHAT TO EXPECT: Key authentication will look successful, but the connection"
echo "   will drop or close instantly without ever giving you an interactive prompt."
echo "📋 YOUR MISSION: Locate the underlying administrative failure and resolve it."
echo "==============================================================================="
