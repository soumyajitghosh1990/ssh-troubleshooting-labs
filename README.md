# 🛠️ SSH Troubleshooting Laboratory

Welcome to the **SSH Troubleshooting Laboratory**. This repository contains a collection of localized, hands-on broken environments designed to simulate real-world Linux Sysadmin headaches. 

Your mission is to step into the shoes of a Senior Systems Administrator, identify why authentication is failing, correct the systemic faults, and verify the fixes.

---

## 🚀 How to Play

> ⚠️ **Prerequisite:** Run these labs **ONLY** inside a test Linux Virtual Machine (VM) where you have root/`sudo` access. 
  Do not deploy these on critical production infrastructure.

### 1. Spin up a Lab Environment
Navigate to any lab directory and execute its setup script as root. The script will automatically spin up a test user, configure a flawed runtime environment, and hand you a real, freshly minted private key for testing:
cd lab1-permissions/
sudo ./setup.sh

### 2. Diagnose the Fault
Attempt to figure out why the user cannot successfully log in using their keys. Utilize your standard admin toolkit:
*   Inspect system authorization logs: 
    *   **Debian/Ubuntu:** `sudo tail -f /var/log/auth.log`
    *   **RHEL/Rocky Linux:** `sudo tail -f /var/log/secure`
    *   **Systemd Engine:** `sudo journalctl -u ssh -f` or `sudo journalctl -u sshd -f`
*   Audit directory states: `ls -la` or `ls -laZ` (for SELinux contexts).
*   Test client connectivity using maximum verbosity: `ssh -vvv -i ./test_keys/id_xxx student_user@localhost`

### 3. Apply the Fix & Clean Up
Once you have successfully diagnosed and fixed the error, clean up the testing user and reset your environment:
./cleanup.sh

---

## 📂 Laboratory Catalog

| Lab Directory | Difficulty | Core Concept Tested |
| :--- | :--- | :--- |
| **`lab1-permissions`** | 🟢 Easy | OpenSSH `StrictModes` directory permissions |
| **`lab2-ownership`** | 🟢 Easy | User privilege dropping and file owner checks |
| **`lab3-syntax`** | 🟡 Medium | `authorized_keys` options block quoting and structure |
| **`lab4-selinux`** | 🔴 Advanced | Mandatory Access Control security context mismatches |
| **`lab5-shell`** | 🟡 Medium | Login flow dropouts via restricted system shells |
| **`lab6-crypto`** | 🔴 Advanced | Modern cryptographic policy vs legacy key primitives |

---

## 🔍 Cheat Sheet & Hidden Spoilers

If you get completely stuck during an engineering session, expand the menus below to reveal the root cause and standard administrative fix for each lab.

<details>
<summary>📖 Lab 1 Solution: The Classic Lockdown (Permissions)</summary>

*   **Symptoms:** SSH silently rejects the valid key pair and falls back to password authentication. Logs show `Authentication refused: bad ownership or modes`.
*   **The Root Cause:** OpenSSH enforces strict file safety configurations. If a group or the general public has write rights (`chmod 777`) to a user's home folder or `.ssh` folder, an attacker could plant rogue keys.
*   **The Fix:**
    ```bash
    sudo chmod 755 /home/ssh_student1
    sudo chmod 700 /home/ssh_student1/.ssh
    sudo chmod 600 /home/ssh_student1/.ssh/authorized_keys
    ```
</details>

<details>
<summary>📖 Lab 2 Solution: The Ghost Identity (Ownership)</summary>

*   **Symptoms:** Despite numerical file permissions showing exactly `700` and `600`, authentication still fails with `Permission denied`.
*   **The Root Cause:** The configuration directories belong to `root:root`. When the SSH daemon assumes the target user's identity to safely parse their custom keys, it loses access to read files owned exclusively by root.
*   **The Fix:**
    ```bash
    sudo chown -R ssh_student2:ssh_student2 /home/ssh_student2/.ssh
    ```
</details>

<details>
<summary>📖 Lab 3 Solution: The Restricted Sandbox Escape (Syntax)</summary>

*   **Symptoms:** The server logs parse options errors, dropping or flat-out terminating connections when processing option arguments.
*   **The Root Cause:** The admin included additional hardening features *inside* the execution string quotes (e.g., `command="/usr/bin/uptime,no-pty"`). SSH attempts to execute a non-existent binary string named exactly `uptime,no-pty`.
*   **The Fix:** Separate standalone directives by a comma *outside* the target program quotes:
    ```text
    command="/usr/bin/uptime",no-pty ssh-ed25519 ...
    ```
</details>

<details>
<summary>📖 Lab 4 Solution: The SELinux Trap</summary>

*   **Symptoms:** Permissions look flawless (`600`), ownership belongs entirely to the user, yet the server silently drops the key and prompts for a password anyway.
*   **The Root Cause:** The `authorized_keys` file was moved from a temporary folder, carrying over an invalid SELinux type context (`tmp_t`). The standard enforcement sub-engine blocks the service daemon from parsing files not labeled explicitly as `ssh_home_t`.
*   **The Fix:** Restructure the target directory's security context back to its system defaults:
    ```bash
    sudo restorecon -R -v /home/ssh_student4/.ssh
    ```
</details>

<details>
<summary>📖 Lab 5 Solution: The Overly Restrictive Shell</summary>

*   **Symptoms:** Key authentication succeeds, but the console window instantly terminates/closes before presenting a usable shell workspace.
*   **The Root Cause:** The user account has its login shell environment pointing to an invalid binary or a block screen string like `/usr/sbin/nologin` inside `/etc/passwd`.
*   **The Fix:** Assign the system account to a standard, valid user shell listed within `/etc/shells`:
    ```bash
    sudo chsh -s /bin/bash ssh_student5
    ```
</details>

<details>
<summary>📖 Lab 6 Solution: The Legacy Legacy (Crypto Policies)</summary>

*   **Symptoms:** Key authentication fails with no explicit errors on the client terminal, falling back cleanly to a password prompt. Logs reveal `userauth_pubkey: key type ssh-ed25519 not in PubkeyAcceptedAlgorithms`.
*   **The Root Cause:** An overriding configuration directive in the daemon drop-in space (`/etc/ssh/sshd_config.d/`) explicitly excludes the key algorithm from being authorized for the target user.
*   **The Fix:** Locate the configuration block drop-in file and remove the algorithmic exclusion line, or provision an alternative compliant key algorithm profile.
</details>

---

## 🧹 Nuclear Cleanup

To clean all active lab configurations, drop all testing accounts, and safely scrub system modifications from your development instance simultaneously, execute the automated catch-all cleanup script from the repository root:

```bash
./cleanup_all.sh
