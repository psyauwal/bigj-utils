# Kali Red Team / PenTest Installer — BigJ's Jungle Edition

**Installer file:** `kali-redteam-setup.sh`  
**Repo:** psyauwal/bigj-utils  
**Author:** psyauwal (dcodesnetwork@gmail.com)  
**Version:** v1.0

# Important — Legal & Safety First
This installer and the tools it installs are intended **only** for defensive, educational, research, or authorized penetration testing use. By downloading, running, or using the script or any tools recommended here you accept full responsibility for your actions.

**Do not** run this script on computers or networks you do not own or do not have explicit written permission to test. Unauthorized scanning, exploitation or data access is illegal and may cause harm.

# What this script does (summary)
- Updates the system and installs a curated set of pentest / network assessment tools from Kali repositories and common package sources.
- Installs common Python libraries used for security tooling.
- Sets up a lightweight Go path and installs discovery tools if Go is present.
- Configures Tor / proxychains / torsocks and adds a helper wrapper `run-via-tor`.
- Adds small helper files (e.g., `CHEATSHEET.md`) for quick reference.

# Who should run this
- Operators running **Kali Linux** (or a Kali VM) who need a quick, repeatable environment for research, classroom labs, or authorized assessments.
- Not intended for running on personal laptops/desktops using other distributions — it may change system configurations and install many packages.

# Quick install (on Kali)
Fetch and run (run only on Kali, with root):
```bash
curl -L https://raw.githubusercontent.com/psyauwal/bigj-utils/main/kali-redteam-setup.sh -o /tmp/kali-redteam-setup.sh
chmod +x /tmp/kali-redteam-setup.sh
sudo bash /tmp/kali-redteam-setup.sh

Quick notes

The script can take a long time and use a lot of disk space. Check df -h before running.

Review the script before running to ensure you understand what it will install and change.

If you want a reversible, low-risk run: test in a fresh Kali VM snapshot first.


Support / Contributions

If you want to modify the package list, add safe defaults, or contribute a lab plan or scope template, open an issue or submit a PR. Keep changes focused on safety, repeatability, and documentation.
