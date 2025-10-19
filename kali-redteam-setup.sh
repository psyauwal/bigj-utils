#!/usr/bin/env bash
#
# kali-redteam-setup.sh
# Purpose: install common pentest/network-assessment tools on Kali and configure Tor/torsocks/proxychains.
# USAGE: sudo bash kali-redteam-setup.sh
#
# IMPORTANT: Use only for legitimate security testing with permission.
#

set -euo pipefail
IFS=$'\n\t'

if [ "$(id -u)" -ne 0 ]; then
  echo "Please run as root: sudo $0"
  exit 2
fi

echo "== Kali Red Team / PenTest Tool Installer =="
echo "Starting at $(date). This can take a while depending on your network."

apt update -y
apt full-upgrade -y

echo
echo "== Installing packages from apt (Kali repos) =="
apt install -y --no-install-recommends \
  build-essential git wget curl unzip ca-certificates \
  python3 python3-pip python3-venv python3-dev python-is-python3 \
  golang-go golang \
  nmap masscan nikto dirb dirsearch gobuster \
  sqlmap nikto wfuzz \
  metasploit-framework \
  john hashcat hydra medusa \
  aircrack-ng iw tcpdump wireshark \
  netcat-openbsd socat \
  wireshark-common \
  wireshark-qt \
  burpsuite \
  proxychains4 torsocks tor torbrowser-launcher \
  mitmproxy sslyze \
  seclists exploitdb \
  theharvester dnsrecon recon-ng \
  samba-common-bin ftp \
  openvpn \
  seclists \
  rpm2cpio build-essential \
  && apt autoremove -y && apt clean

echo
echo "== Installing/updating python tooling via pip =="
python -m pip install --upgrade pip setuptools wheel
python -m pip install \
  scapy \
  impacket \
  paramiko \
  requests \
  urllib3 \
  beautifulsoup4 \
  pandas \
  python-nmap \
  pyOpenSSL \
  cryptography \
  pwntools \
  && python -m pip cache purge || true

echo
echo "== Setting up Go environment (if you use Go tools) =="
# ensure GOPATH
export GOPATH=/usr/local/go
mkdir -p /opt/go/bin
if ! grep -q 'GOPATH' /etc/profile.d/gotools.sh 2>/dev/null; then
  cat <<'GOSH' > /etc/profile.d/gotools.sh
export GOPATH=/opt/go
export PATH=$PATH:$GOPATH/bin
GOSH
  chmod +x /etc/profile.d/gotools.sh
fi
mkdir -p /opt/go/bin

echo
echo "== Installing some popular Go tools (gobuster already installed via apt) =="
# Example: amass (recon), subfinder, httprobe
if command -v go >/dev/null 2>&1; then
  export PATH=$PATH:/opt/go/bin
  GOPATH=/opt/go
  /usr/bin/env bash -c "GOPATH=${GOPATH} go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest || true"
  /usr/bin/env bash -c "GOPATH=${GOPATH} go install github.com/OWASP/Amass/v3/...@latest || true"
  /usr/bin/env bash -c "GOPATH=${GOPATH} go install github.com/tomnomnom/httprobe@latest || true"
  /usr/bin/env bash -c "GOPATH=${GOPATH} go install github.com/projectdiscovery/httpx/cmd/httpx@latest || true"
else
  echo "go not found — skipping Go-based tool installs. You can install go (apt install golang-go) and re-run specific installs."
fi

echo
echo "== Configure proxychains4 to use Tor (127.0.0.1:9050) =="
# Backup default config
PCONF="/etc/proxychains4.conf"
if [ -f "${PCONF}" ]; then
  cp -n "${PCONF}" "${PCONF}.bak.$(date +%s)" || true
fi

# Replace or ensure the dynamic_chain with Tor SOCKS5 at the end
cat > "${PCONF}" <<'PCONT'
# proxychains4 configuration file
# dynamic_chain tries proxies in order and skips dead ones.
strict_chain
proxy_dns
tcp_read_time_out 15000
tcp_connect_time_out 8000

[ProxyList]
# Tor SOCKS5 proxy:
socks5  127.0.0.1 9050
PCONT

echo "proxychains4 configured to use socks5 127.0.0.1:9050"

echo
echo "== Ensure torsocks config points to Tor default (127.0.0.1:9050) =="
TORSOCKS_CONF="/etc/tor/torsocks.conf"
if [ -f "${TORSOCKS_CONF}" ]; then
  cp -n "${TORSOCKS_CONF}" "${TORSOCKS_CONF}.bak.$(date +%s)" || true
fi
cat > "${TORSOCKS_CONF}" <<'TORSOCKS'
# torsocks system config
TorAddress 127.0.0.1
TorPort 9050
# Leave other defaults
TORSOCKS

echo "torsocks config written to ${TORSOCKS_CONF}"

echo
echo "== Enable and start Tor service =="
systemctl enable tor || true
systemctl restart tor || true
sleep 3
if systemctl is-active --quiet tor; then
  echo "Tor is active."
else
  echo "Warning: Tor failed to start. Check /var/log/syslog or journalctl -u tor for details."
fi

echo
echo "== Install exploitdb (local copy) and update databases =="
if command -v searchsploit >/dev/null 2>&1; then
  echo "searchsploit present, updating exploitdb database..."
  searchsploit -u || true
else
  echo "searchsploit not found or not in PATH; exploitdb package was requested earlier — check installation."
fi

echo
echo "== Quick helper wrappers (no system-wide transparent proxying) =="
# Add helper script for using proxychains/torsocks
cat > /usr/local/bin/run-via-tor <<'HELPER'
#!/usr/bin/env bash
# Usage: run-via-tor <command...>
if [ $# -lt 1 ]; then
  echo "Usage: run-via-tor <command...>"
  exit 1
fi
# prefer torsocks when available
if command -v torsocks >/dev/null 2>&1; then
  exec torsocks "$@"
else
  # fallback to proxychains4
  exec proxychains4 "$@"
fi
HELPER
chmod +x /usr/local/bin/run-via-tor

echo "Created helper: /usr/local/bin/run-via-tor"
echo "Use it like: run-via-tor nmap -sT -Pn scanme.nmap.org   (example only; ensure authorization!)"

echo
echo "== Post-install notes and examples =="
cat <<'NOTES'

Examples (ONLY use against systems you are authorized to test):

  # run a tool through Tor (where possible) using torsocks helper:
  sudo run-via-tor curl https://check.torproject.org/

  # run nmap via proxychains (torsocks + nmap raw scans can be problematic; prefer safe TCP scans)
  sudo proxychains4 nmap -sT -Pn -p80,443 example.com

  # run metasploit normally:
  msfconsole

  # use burpsuite for web proxying and configure your browser to use Burp (local usage, not via Tor)

Important safety notes:
  - Tor provides anonymity for many TCP protocols but not all tools are Tor-friendly.
  - Using UDP-heavy scans, raw packet injection, or active exploitation via Tor is often unreliable and may leak information.
  - Do NOT attempt system-wide transparent Tor routing without understanding consequences & legal implications.

Authorization:
  Only perform scanning/assessment on assets you own or have written permission to test.

NOTES

echo
echo "== Done. Completed at $(date) =="
echo "Reboot recommended if you installed many new kernel modules or drivers."

exit 0
