#!/usr/bin/env bash
set -euo pipefail

# --- ANSI Color Definitions ---
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

echo "========================================="
echo "      ADVANCED NETWORK INFO"
echo "========================================="

# 1. Interface Information
echo -e "\n--- Network Interfaces (Name and IP) ---"
printf "%-15s | %-18s | %s\n" "Interface" "IP Address" "Status"
echo "----------------------------------------------------"

ip -br addr show | awk -v green="$GREEN" -v red="$RED" -v yellow="$YELLOW" -v nc="$NC" '
{
    iface = $1
    status = $2
    ip = ($3 != "") ? $3 : "N/A"
    
    # Asignación estricta de color según el estado
    if (status == "UP") {
        color = green
    } else if (status == "DOWN") {
        color = red
    } else {
        color = yellow  # Captura UNKNOWN, LOWERLAYERDOWN, etc.
    }
    
    printf "%s%-15s | %-18s | %s%s\n", color, iface, ip, status, nc
}'
# 2. Routing Table
echo -e "\n--- Routing Table (Network & Mask) ---"
echo "---------------------------------------------------------------------------------"
printf "%-10s | %-18s | %-10s | %-12s | %s\n" "TYPE" "NETWORK/GW" "PREFIX" "INTERFACE" "SRC IP"
echo "---------------------------------------------------------------------------------"

# Parseo dinámico de 'ip route' evaluando palabras clave en lugar de columnas fijas
ip route | awk '
{
    type = "Subred"
    network = $1
    prefix = "N/A"
    iface = "N/A"
    src_ip = "N/A"

    if ($1 == "default") {
        type = "Gateway"
        network = $3
    } else if (index($1, "/") > 0) {
        split($1, net_parts, "/")
        network = net_parts[1]
        prefix = "/" net_parts[2]
    }

    # Escanear los campos buscando las palabras clave 'dev' y 'src'
    for (i = 1; i <= NF; i++) {
        if ($i == "dev") iface = $(i+1)
        if ($i == "src") src_ip = $(i+1)
    }

    printf "%-10s | %-18s | %-10s | %-12s | %s\n", type, network, prefix, iface, src_ip
}'

# 3. Listening Connections
echo -e "\n--- Listening TCP/UDP Connections ---"
if command -v ss &> /dev/null; then
    # -t (tcp) -u (udp) -l (listening) -n (numeric) -H (no header para personalizar si se desea)
    # ss filtra por estado de forma nativa sin pasar por grep
    ss -tuln state listening
else
    echo -e "${RED}Error: 'ss' command not found.${NC}" >&2
fi

echo -e "\n=============================================="
