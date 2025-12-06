#!/bin/bash

# ============================================================
#  SUBHUNT ADVANCED: Shodan + VirusTotal + Passive + Liveness
# ============================================================

# --- [1] API CONFIGURATION (ENTER YOUR KEYS HERE) ---
# Get free keys at: shodan.io and virustotal.com
SHODAN_API_KEY="HeV0WKEJd4AILxWW5QIEzf731jSXH824
"
VT_API_KEY="2ae9db99a95e3a4d63c2e73051e6c61d9459489ec5566ba999926c2dcdbaa11a"

# --- [2] DEVELOPER INFO ---
DEV_NAME="MD Fahad Hosen"
DEV_GITHUB="https://github.com/mdfahadhosen-dev/Advance_subdomain.git"
TOOL_VERSION="v6.0-Pro"

# --- [3] SETTINGS ---
THREADS=50   # Parallel threads for live check
TIMEOUT=5    # Connection timeout in seconds

# --- COLORS ---
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'

# --- HELPER FUNCTIONS ---

display_banner() {
    clear
    echo -e "${BLUE}"
    echo "   _____       __    __  __            __     "
    echo "  / ___/__  __/ /_  / / / /_  ______  / /_    "
    echo "  \__ \/ / / / __ \/ /_/ / / / / __ \/ __/    "
    echo " ___/ / /_/ / /_/ / __  / /_/ / / / / /_      "
    echo "/____/\__,_/_.___/_/ /_/\__,_/_/ /_/\__/      "
    echo -e "${RESET}"
    echo -e "${CYAN}   :: API ENHANCED EDITION :: $TOOL_VERSION ::${RESET}"
    echo "------------------------------------------------------"
}

show_footer() {
    echo ""
    echo "------------------------------------------------------"
    echo -e "${CYAN}   DEVELOPER INFORMATION${RESET}"
    echo "------------------------------------------------------"
    echo -e "${YELLOW}   [>] Coded By   :${RESET} $DEV_NAME"
    echo -e "${YELLOW}   [>] Github     :${RESET} $DEV_GITHUB"
    echo -e "${YELLOW}   [>] Modules    :${RESET} Shodan, VirusTotal, OTX, Crt.sh"
    echo "------------------------------------------------------"
    echo ""
}

check_deps() {
    for cmd in curl jq xargs; do
        if ! command -v $cmd &> /dev/null; then
            echo -e "${RED}[!] Error: '$cmd' is missing. Install it first.${RESET}"
            exit 1
        fi
    done
}

# --- MAIN LOGIC ---

if [ -z "$1" ]; then
    display_banner
    echo -e "${YELLOW}Usage: $0 <domain>${RESET}"
    show_footer
    exit 1
fi

TARGET=$1
ALL_SUBS="subs_$TARGET.txt"
ALIVE_FILE="alive_$TARGET.txt"
TEMP_FILE="raw.tmp"

check_deps
display_banner

echo -e "${BLUE}[*] Target: ${YELLOW}$TARGET${RESET}"
echo -e "${BLUE}[*] Output: ${YELLOW}$ALL_SUBS${RESET}"
echo "------------------------------------------------------"

# Initialize temp file
> "$TEMP_FILE"

# ============================================================
#  MODULE 1: FREE OPEN SOURCE INTEL (OSINT)
# ============================================================
echo -e "${YELLOW}[1/3] Querying Free Sources...${RESET}"

# CRT.SH
echo -e "      ${GREEN}[+] Crt.sh${RESET}"
curl -s "https://crt.sh/?q=%25.$TARGET&output=json" | jq -r '.[].name_value' 2>/dev/null | sed 's/\*\.//g' >> "$TEMP_FILE"

# HACKERTARGET
echo -e "      ${GREEN}[+] HackerTarget${RESET}"
curl -s "https://api.hackertarget.com/hostsearch/?q=$TARGET" | cut -d, -f1 >> "$TEMP_FILE"

# THREATCROWD
echo -e "      ${GREEN}[+] ThreatCrowd${RESET}"
curl -s "https://www.threatcrowd.org/searchApi/v2/domain/report/?domain=$TARGET" | jq -r '.subdomains[]' 2>/dev/null >> "$TEMP_FILE"


# ============================================================
#  MODULE 2: SHODAN API
# ============================================================
echo -e "${YELLOW}[2/3] Querying Shodan API...${RESET}"

if [ -z "$SHODAN_API_KEY" ]; then
    echo -e "      ${RED}[!] Skipped (No API Key)${RESET}"
else
    # Shodan DNS endpoint
    SHODAN_URL="https://api.shodan.io/dns/domain/$TARGET?key=$SHODAN_API_KEY"
    RESPONSE=$(curl -s "$SHODAN_URL")
    
    if echo "$RESPONSE" | grep -q "error"; then
         echo -e "      ${RED}[!] Shodan Error: Invalid Key or Plan${RESET}"
    else
        # Shodan returns subdomains like "www", "mail". We must append .$TARGET
        count=$(echo "$RESPONSE" | jq '.data | length' 2>/dev/null)
        echo "$RESPONSE" | jq -r '.data[].subdomain' 2>/dev/null | sed "s/$/.$TARGET/" >> "$TEMP_FILE"
        echo -e "      ${GREEN}[+] Found $count entries${RESET}"
    fi
fi


# ============================================================
#  MODULE 3: VIRUSTOTAL v3 API (With Pagination)
# ============================================================
echo -e "${YELLOW}[3/3] Querying VirusTotal v3...${RESET}"

if [ -z "$VT_API_KEY" ]; then
    echo -e "      ${RED}[!] Skipped (No API Key)${RESET}"
else
    # VT requires looping because it limits results per page
    NEXT_URL="https://www.virustotal.com/api/v3/domains/$TARGET/subdomains?limit=40"
    VT_COUNT=0
    
    echo -n "      [+] Fetching pages: "
    while [ "$NEXT_URL" != "null" ] && [ -n "$NEXT_URL" ]; do
        RESPONSE=$(curl -s --request GET --url "$NEXT_URL" --header "x-apikey: $VT_API_KEY")
        
        # Extract IDs (domains)
        echo "$RESPONSE" | jq -r '.data[].id' 2>/dev/null >> "$TEMP_FILE"
        
        # Get next page URL
        NEXT_URL=$(echo "$RESPONSE" | jq -r '.links.next')
        
        echo -n "."
        VT_COUNT=$((VT_COUNT+1))
    done
    echo -e " ${GREEN}Done ($VT_COUNT pages)${RESET}"
fi

# ============================================================
#  PROCESSING
# ============================================================
echo "------------------------------------------------------"
echo -e "${BLUE}[*] Cleaning and Sorting results...${RESET}"

cat "$TEMP_FILE" \
    | tr '[:upper:]' '[:lower:]' \
    | sed 's/^\*\.//g' \
    | grep -F "$TARGET" \
    | sort -u \
    | grep -v " " \
    > "$ALL_SUBS"

rm "$TEMP_FILE"
TOTAL=$(wc -l < "$ALL_SUBS")
echo -e "${GREEN}[SUCCESS] Total Unique Subdomains: $TOTAL${RESET}"


# ============================================================
#  LIVE CHECK (HTTPX STYLE)
# ============================================================
read -p "Run live check (Ping/HTTP)? (y/n): " RUN_CHECK

if [[ "$RUN_CHECK" == "y" || "$RUN_CHECK" == "Y" ]]; then
    echo -e "${BLUE}[*] Probing $TOTAL domains with $THREADS threads...${RESET}"
    
    export RED GREEN RESET
    
    check_domain() {
        local domain=$1
        local timeout=$2
        # Check HTTPS then HTTP
        code=$(curl -s -o /dev/null -I -w "%{http_code}" --max-time "$timeout" "https://$domain")
        if [[ "$code" == "000" ]]; then
            code=$(curl -s -o /dev/null -I -w "%{http_code}" --max-time "$timeout" "http://$domain")
        fi
        
        if [[ "$code" != "000" ]]; then
            echo -e "${GREEN}[ALIVE] $domain ($code)${RESET}"
            echo "$domain" >> "alive_results.tmp"
        else
            echo -e "${RED}[DEAD]  $domain${RESET}"
        fi
    }
    export -f check_domain
    
    > "alive_results.tmp"
    cat "$ALL_SUBS" | xargs -P "$THREADS" -n 1 -I {} bash -c "check_domain {} $TIMEOUT"
    
    if [ -f "alive_results.tmp" ]; then
        sort -u "alive_results.tmp" > "$ALIVE_FILE"
        rm "alive_results.tmp"
        LIVE_COUNT=$(wc -l < "$ALIVE_FILE")
        echo -e "${GREEN}[DONE] Saved $LIVE_COUNT live domains to $ALIVE_FILE${RESET}"
    fi
fi

show_footer