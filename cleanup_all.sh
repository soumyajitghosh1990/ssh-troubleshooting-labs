#!/usr/bin/env bash
echo "[*] Cleaning up all lab environments..."
for script in lab*/cleanup.sh; do
    bash "$script"
done
echo "[+] Done."
