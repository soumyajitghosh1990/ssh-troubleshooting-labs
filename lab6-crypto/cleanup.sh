#!/usr/bin/env bash
sudo userdel -r ssh_student6 2>/dev/null
sudo rm -f /etc/ssh/sshd_config.d/lab6_crypto.conf

if systemctl is-active --quiet sshd; then
    sudo systemctl restart sshd
elif systemctl is-active --quiet ssh; then
    sudo systemctl restart ssh
fi
echo "[+] Lab 6 cleaned up cleanly."
