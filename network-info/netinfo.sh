#!/usr/bin/env bash
set -euo pipefail

# --- ANSI Color Definitions ---
readonly GREEN='\033[0;32m'
readonly RED='\033[0;31m'
readonly YELLOW='\033[0;33m'
readonly NC='\033[0m' # No Color

get_iface_info() {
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
    return 0
}

get_routing_info() {
# 2. Routing Table
    echo -e "\n--- Routing Table (Network & Mask) ---"
    echo "---------------------------------------------------------------------------------"
    printf "%-10s | %-18s | %-10s | %-12s | %s\n" "TYPE" "NETWORK/MASK" "INTERFACE" "SRC IP"
    echo "---------------------------------------------------------------------------------"

    # Parseo dinámico de 'ip route' evaluando palabras clave en lugar de columnas fijas
    ip route | awk '
    {
	type = "Subred"
	network = $1
	iface = "N/A"
	src_ip = "N/A"

	if ($1 == "default") {
	    type = "Gateway"
	    network = $3
	} else if (index($1, "/") > 0) {
	    network = $1
	}

	# Escanear los campos buscando las palabras clave 'dev' y 'src'
	for (i = 1; i <= NF; i++) {
	    if ($i == "dev") iface = $(i+1)
	    if ($i == "src") src_ip = $(i+1)
	}

	printf "%-10s | %-18s | %-12s | %s\n", type, network, iface, src_ip
    }'
    return 0
}

get_connections_info() {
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
    return 0
}

# adding main
main() {
    echo "========================================="
    echo "      ADVANCED NETWORK INFO"
    echo "========================================="
    get_iface_info
    get_routing_info
    get_connections_info

}

# trick to only run if the script is invoked, useful to import the functions
# with source
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
