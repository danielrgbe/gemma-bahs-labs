#!/bin/bash

# Script: advanced_network_info_corrected.sh
k# Description: Gathers filtered and color-coded network configuration information with robust parsing.

# --- ANSI Color Definitions ---
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "========================================="
echo "      ADVANCED NETWORK INFO"
echo "======================================"

# 1. Interface Information (Name and IP with Status Coloring)
echo -e "\n--- Network Interfaces (Name and IP) ---"
echo -e "Interface Name | IP Address"
echo "-------------------------------------"

# Use 'ip -o -4 addr show' to get IPv4 addresses and filter for interfaces with addresses
# We iterate over the output and check the state (up/down)
ip -o -4 addr show | awk '
    /^type/ { next } # Skip header lines
    {
        if ($2 ~ /^[0-9]+$/) {
            interface = $2
            # Check if the interface is UP (active)
            if ($3 == "UP") {
                status = "Active"
            } else {
                status = "Inactive"
            }
            # Extract IP address (the field after the /)
            split($4, addr_parts, "/")
            ip = addr_parts[1]

            printf "%-15s | %s (%s)\n", interface, ip, status
        }
    }' | while read line; do
    # Apply color based on the status determined by awk
    if [[ "$line" =~ "Active" ]]; then
        echo -e "${GREEN}${line}"
    else
        echo -e "${RED}${line}"
    fi
done

# 2. Routing Table (Network Address and Subnet Mask)
echo -e "\n--- Routing Table (Network & Mask) ---"
echo "Network Address | Subnet Mask"
echo "-------------------------------------"

# Extract network and prefix length from the default route
ip r | awk '/default/ {
    network = $1
    prefix = $2
    # Note: In Linux routing, the mask is derived from the prefix length (e.g., /24)
    printf "%-15s | %s (Mask: /%s)\n", network, network, prefix
}'

# 3. Listening Connections (Only LISTEN state)
echo -e "\n--- Listening TCP Connections (LISTEN State Only) ---"
if command -v ss &> /dev/null; then
    # Filter ss output for lines containing LISTEN state
    ss -tuln | grep -i LISTEN
else
    echo "ss command not found. Cannot display listening connections."
fi

echo -e "\n=============================================="

