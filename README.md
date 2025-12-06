# 🔍 SubHunt Advanced - API Enhanced Edition

A **powerful multi-source subdomain enumeration tool** that combines OSINT, Shodan, VirusTotal, and live verification to discover all subdomains associated with a target domain.

```
   _____       __    __  __            __     
  / ___/__  __/ /_  / / / /_  ______  / /_    
  \__ \/ / / / __ \/ /_/ / / / / __ \/ __/    
 ___/ / /_/ / /_/ / __  / /_/ / / / / /_      
/____/\__,_/_.___/_/ /_/\__,_/_/ /_/\__/      

   :: API ENHANCED EDITION :: v6.0-Pro ::
```

---

## 📋 Features

✨ **Multi-Source Intelligence Gathering**
- 🔓 **Free Open Source OSINT** - Certificate Transparency (Crt.sh), HackerTarget, ThreatCrowd
- 🔐 **Shodan API Integration** - Real-time subdomain discovery from Shodan database
- 🛡️ **VirusTotal v3 API** - Comprehensive subdomain enumeration with pagination support
- ⚡ **Live Domain Verification** - HTTP/HTTPS status checking with parallel threading
- 🎯 **Automatic Deduplication** - Clean, sorted unique results

---

## 🚀 Quick Start

### Prerequisites

Install required dependencies:
```bash
sudo apt-get install curl jq coreutils
```

### API Keys Setup

1. Get your **Shodan API Key** at https://shodan.io
2. Get your **VirusTotal API Key** at https://www.virustotal.com/gui/home/upload

3. Edit the script and add your keys:
```bash
nano advance_subdomain.sh
```

Replace these lines:
```bash
SHODAN_API_KEY="your_key_here"
VT_API_KEY="your_key_here"
```

### Basic Usage

```bash
chmod +x advance_subdomain.sh
./advance_subdomain.sh google.com
```

---

## 📊 How It Works

### Phase 1: Free Open Source Intelligence (OSINT)
Queries three free OSINT sources with no authentication required:
- **Crt.sh** - CT logs from Certificate Transparency
- **HackerTarget** - Public subdomain database
- **ThreatCrowd** - Crowdsourced threat intelligence

### Phase 2: Shodan API Scan
- Fetches subdomains indexed in Shodan
- Requires valid Shodan API key (upgrade for more results)
- Returns count of discovered entries

### Phase 3: VirusTotal v3 API
- Comprehensive subdomain enumeration
- Handles pagination automatically
- Returns all subdomains in VirusTotal's database

### Phase 4: Live Domain Verification (Optional)
- Probes discovered subdomains with HTTP/HTTPS requests
- Uses parallel threading (configurable)
- Returns HTTP status codes for live domains
- Saves results to separate file

---

## 📁 Output Files

| File | Description |
|------|-------------|
| `subs_<domain>.txt` | All unique subdomains discovered |
| `alive_<domain>.txt` | Only live/responding subdomains with HTTP status |

---

## ⚙️ Configuration

Edit these variables in the script to customize:

```bash
THREADS=50        # Number of parallel threads for live checks
TIMEOUT=5         # Connection timeout in seconds (seconds)
```

---

## 📈 Example Output

```
[*] Target: google.com
[*] Output: subs_google.com.txt
------------------------------------------------------
[1/3] Querying Free Sources...
      [+] Crt.sh
      [+] HackerTarget
      [+] ThreatCrowd
[2/3] Querying Shodan API...
      [+] Found 1247 entries
[3/3] Querying VirusTotal v3...
      [+] Fetching pages: ............... Done (15 pages)
------------------------------------------------------
[*] Cleaning and Sorting results...
[SUCCESS] Total Unique Subdomains: 3847

Run live check (Ping/HTTP)? (y/n): y
[*] Probing 3847 domains with 50 threads...
[ALIVE] api.google.com (200)
[ALIVE] mail.google.com (301)
[ALIVE] drive.google.com (200)
...
[DONE] Saved 523 live domains to alive_google.com.txt
```

---

## 🔧 Troubleshooting

| Issue | Solution |
|-------|----------|
| `curl: command not found` | Install curl: `sudo apt-get install curl` |
| `jq: command not found` | Install jq: `sudo apt-get install jq` |
| Shodan API Error | Check API key validity and your plan limits |
| VirusTotal returns 0 | Verify API key and domain exists |
| Live check is slow | Reduce `THREADS` or `TIMEOUT` values |

---

## 🎯 Use Cases

✔️ **Security Research** - Comprehensive subdomain mapping  
✔️ **Penetration Testing** - Scope expansion for authorized assessments  
✔️ **Bug Bounty Hunting** - Discover hidden targets  
✔️ **OSINT Investigation** - Deep domain reconnaissance  
✔️ **Asset Discovery** - Find all company-owned subdomains  

---

## ⚠️ Legal Disclaimer

This tool is designed for **authorized security testing only**. Users are responsible for:
- Obtaining proper authorization before scanning any domain
- Complying with all applicable laws and regulations
- Respecting website terms of service and privacy policies

**Unauthorized access to computer systems is illegal.**

---

## 🛠️ Technical Stack

- **Language**: Bash
- **APIs**: Shodan v2, VirusTotal v3
- **Data Sources**: Crt.sh, HackerTarget, ThreatCrowd
- **HTTP Client**: curl
- **JSON Parser**: jq

---

## 📝 Version History

- **v6.0-Pro** - API Enhanced Edition with VirusTotal v3, pagination support
- Previous versions included basic OSINT only

---

## 💡 Tips & Tricks

**Speed up enumeration:**
```bash
# Increase threads for faster live checking
sed -i 's/THREADS=50/THREADS=100/' advance_subdomain.sh
```

**Reduce false positives:**
```bash
# Increase timeout for slow servers
sed -i 's/TIMEOUT=5/TIMEOUT=10/' advance_subdomain.sh
```

**Filter results:**
```bash
# Find only specific subdomain patterns
grep "api\|staging\|dev" subs_domain.txt
```

---

## 🤝 Contributing

Found a bug or have suggestions? Feel free to:
1. Test the tool thoroughly
2. Document any issues
3. Suggest improvements

---

## 📞 Support

For issues with:
- **Shodan API**: Check https://shodan.io/api
- **VirusTotal API**: Check https://www.virustotal.com/gui/home/api-overview
- **Script Logic**: Review the inline comments in the script

---

**Happy Hunting! 🎯**
