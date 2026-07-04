#!/usr/bin/env bash
# ==============================================================================
# LAB 4 SETUP: SSH Environmental Security Context Mismatch
# ==============================================================================

if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run this script with sudo: sudo ./setup.sh"
    exit 1
fi

LAB_USER="ssh_student4"
KEY_DIR="./test_keys"
PRIVATE_KEY_PATH="${KEY_DIR}/id_ed25519_student4"

echo "[*] Initializing Lab 4 environment..."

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

# 6. Set core ownership and baseline permissions
chmod 700 "$USER_SSH_DIR"
chmod 600 "${USER_SSH_DIR}/authorized_keys"
chown -R "${LAB_USER}:${LAB_USER}" "/home/${LAB_USER}"

# 7. BREAK THE ENVIRONMENT (The Hidden Subsystem Trap)
if command -v getenforce &>/dev/null && [ "$(getenforce)" = "Enforcing" ]; then
    # SELinux is active (RHEL/Rocky/Fedora) - change context to a bad type label
    chcon -t tmp_t "${USER_SSH_DIR}/authorized_keys"
    chmod 755 "/home/${LAB_USER}"
else
    # Fallback for systems without SELinux (Ubuntu/Debian)
    # BREAK IT: Change parent home directory ownership to root so SSH daemon drops it
    chown root:root "/home/${LAB_USER}"
    chmod 755 "/home/${LAB_USER}"
fi

echo -e "\n==============================================================================="
echo "🟢 LAB 4 IS LIVE!"
echo "==============================================================================="
echo "Your private key has been generated and saved locally to:"
echo "   $PRIVATE_KEY_PATH"
echo ""
echo "🚀 TASK: Try logging into the local machine as the student user using this key:"
echo "   ssh -i $PRIVATE_KEY_PATH ${LAB_USER}@localhost"
echo ""
echo "❓ WHAT TO EXPECT: The server will silently reject the key and fall back to asking"
echo "   for a password, despite the 700/600 file permissions looking completely correct."
echo "📋 YOUR MISSION: Locate the underlying administrative failure and resolve it."
echo "==============================================================================="
