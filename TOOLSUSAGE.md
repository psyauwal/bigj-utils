# `TOOLS_USAGE.md`
```markdown
# Tools Usage Guide — B Edition

This file explains practical usage, safe examples, and key tips for the most important tools installed by `kali-redteam-setup.sh`. Use this as a lab-style reference and checklist. Always follow the legal and safety rules in `README.md`.

---

## Table of contents
1. Network discovery & scanning
2. Web discovery & testing
3. Passwords & cracking
4. Wireless
5. Packet capture & analysis
6. MITM & proxy tools
7. Recon & OSINT
8. Exploit DB & search
9. Go-based discovery tools
10. Helpers & proxying (Tor, proxychains, run-via-tor)
11. Safe scanning & ethics checklist
12. Troubleshooting

---

## 1. Network discovery & scanning

### nmap — network mapping
**Purpose:** discover hosts, open ports, and services.
**Safe example (connect scan):**

nmap -sT -Pn -p 1-1000 example.com

**Common options:**
- `-sT` — TCP connect (works without raw sockets; better for proxied runs).
- `-sS` — SYN scan (requires raw sockets; won't work via socks proxies).
- `-A` — aggressive (OS/service detection, scripts).
- `-Pn` — skip ping discovery (scan directly).
**Tip:** Start with `-sT -Pn` and limited ports, then expand.

### masscan — high-speed scanning
**Purpose:** scan huge ranges quickly.
**Example (lab only):**

masscan -p80,443 10.0.0.0/24 --rate=1000

**Caution:** High traffic; always test in a controlled network.

---

## 2. Web discovery & testing

### gobuster / dirsearch — discover directories & files
**Purpose:** find hidden directories or files on web servers.
**Example:**

gobuster dir -u https://example.com -w /usr/share/wordlists/dirb/common.txt

**Tip:** Use `-t` to adjust threads and `-s` to filter status codes.

### nikto — webserver scanning
**Purpose:** identify webserver misconfigurations and common vulnerabilities.
**Example:**

nikto -h https://example.com

**Note:** Produces noisy traffic; use in scope and low-traffic windows.

### burpsuite — manual web testing proxy
**Purpose:** intercept requests, modify and replay them; scan web apps (Pro).
**How to use (basic):**
1. Launch `burpsuite`.
2. Configure browser proxy to `127.0.0.1:8080`.
3. Import Burp CA cert into the browser to intercept HTTPS.
**Tip:** Use Burp Intruder/Repeater for controlled request replay.

---

## 3. Passwords & cracking

### john / hashcat — offline cracking
**john example:**

john --wordlist=/usr/share/wordlists/rockyou.txt hashfile.txt

**hashcat example (GPU):**

hashcat -m 0 hashes.txt /usr/share/wordlists/rockyou.txt

**Tip:** Use smaller wordlists, tune rules, and know hash types (`hashcat -m`).

### hydra — online brute-force
**Example (authorized):**

hydra -l admin -P passwords.txt ssh://10.0.0.5

**Caution:** Online attacks are disruptive and slow; only in-scope.

---

## 4. Wireless

### aircrack-ng suite
**Common sequence:**

airmon-ng start wlan0 airodump-ng wlan0mon

capture handshake and use aircrack-ng:

aircrack-ng -w wordlist.txt capture.cap

**Note:** Wireless cracking touches radio regulations. Use only permitted networks.

---

## 5. Packet capture & analysis

### tcpdump / tshark / wireshark
**Capture example:**

sudo tcpdump -i eth0 -w capture.pcap

**View in Wireshark:** open `capture.pcap` for GUI analysis.
**Tip:** Use `tshark -r capture.pcap -T fields -e ip.src -e ip.dst` for quick extraction.

---

## 6. MITM & proxy tools

### mitmproxy
**Interactive proxy:**

mitmproxy

**Notes:** install the mitmroot certificate in the test browser for HTTPS interception.

### sslyze
**TLS analysis example:**

sslyze --regular example.com

---

## 7. Recon & OSINT

### theHarvester
**Example:**

theharvester -d example.com -b google

### amass / subfinder / httpx
**Enumerate subdomains:**

amass enum -d example.com -o amass_out.txt subfinder -d example.com -o subs.txt httpx -l subs.txt -o live.txt

**Tip:** Chain tools (subfinder → httpx) to find live web targets.

---

## 8. Exploit DB & search

### searchsploit
**Find known exploits:**

searchsploit apache 2.4

**Tip:** Read each exploit thoroughly and test only in a lab environment.

---

## 9. Go-based discovery tools (httpx, subfinder)
**Install via `go install`** (script attempts this if `go` present).
**Run examples:**

subfinder -d example.com -o subs.txt httpx -l subs.txt -o live.txt

---

## 10. Helpers & proxying (Tor, proxychains, run-via-tor)

### run-via-tor (installed by script)
**Usage:**

run-via-tor curl https://check.torproject.org/ run-via-tor nmap -sT -Pn -p80,443 example.com

**How it works:** wraps `torsocks` if available, otherwise `proxychains4`.

### torsocks / proxychains4
- `torsocks` — run SOCKS-aware apps via Tor.
  - `torsocks curl https://check.torproject.org/`
- `proxychains4` — force apps through a proxy list; use `TCP connect` scans when proxied.
  - `proxychains4 nmap -sT -Pn -p80 example.com`

**Important proxy caveats:**
- RAW socket operations (SYN scans, packet injection) typically fail over SOCKS/Tor.
- UDP scans and some tools may leak traffic — test carefully.

---

## 11. Safe scanning & ethics checklist
- Have written permission and a scope (IP ranges, time windows, allowed tools).
- Start light: passive DNS, subdomain enumeration, banner grabbing.
- Use low rate limits and monitor target responsiveness.
- Keep logs of all commands and findings.
- If you find sensitive data or a critical issue, follow coordinated disclosure or site owner policies.

---

## 12. Troubleshooting & common fixes
- **apt errors:** `sudo apt update && sudo apt upgrade -y` and check `/etc/apt/sources.list`.
- **Tor not starting:** `journalctl -u tor` or `systemctl status tor`.
- **Go installs failing:** ensure `go` binary is installed and `GOPATH` exported. Run `source /etc/profile.d/gotools.sh`.
- **Low disk space:** `df -h` then remove unneeded images/packages or increase VM disk size.
