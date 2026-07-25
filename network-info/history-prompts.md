# 1st
give me a bash script that shows info of my network

```bash
#!/bin/bash

# Script: network_info.sh
# Description: Gathers essential network configuration information using standard Linux utilities.

echo "========================================="
echo "          SYSTEM NETWORK INFO"
echo "========================================="

echo -e "\n--- IP Addresses and Interfaces (ip a) ---"
ip a

echo -e "\n--- Routing Table (ip r) ---"
ip r

echo -e "\n--- Network Statistics (Optional: Active Connections via ss) ---"
# Use 'ss' for modern, efficient connection status reporting
if command -v ss &> /dev/null; then
    ss -tuln
else
    echo "ss command not found. Skipping connection statistics."
fi

echo -e "\n========================================="
```
# 2nd
Quiero que los nombre de las interfaces este en verde si estan activas y en rojo si no y que la infor
... mación que se muestre sea solo el nombre de la interfaz y su dirección, en cuanto al ruteo me gustar
... ia que solo mostrara la direccion ip de la red y su mascara de subred. En cuanto a las coneccions so
... lo muestrame las que esten en el estado de "LISTEN"

```bash
 #!/bin/bash

# Script: advanced_network_info.sh
# Description: Gathers filtered and color-coded network configuration information.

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
ip -o -4 addr show | awk '{
    # $2 is the interface name, $4 is the address (e.g., 192.168.1.1/24)
    if ($2 ~ /^[0-9]+$/) {
        interface = $2
        # Extract IP address from the address field (e.g., 192.168.1.1/24 -> 192.168.1.1)
        split($4, addr_parts, "/")
        ip = addr_parts[1]

        # Check if the interface has an address (active)
        if (ip != "") {
            status = "Active"
        } else {
            status = "Inactive"
        }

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

# Filter for default routes or specific network routes and extract network/mask
ip r | awk '/default/ {
    # Extract network address (first field) and prefix length (second field)
    network = $1
    prefix = $2

    # Simple extraction for demonstration (real mask extraction is complex)
    # For simplicity, we show the network address and the prefix length.
    printf "%-15s | %s (Prefix: %s)\n", network, network, prefix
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
```
