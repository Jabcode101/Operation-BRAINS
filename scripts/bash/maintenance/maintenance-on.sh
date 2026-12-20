#!/bin/bash

# Operation BRAINS
# Controlled Maintenance Activation
#
# Sanitized and adapted from the original implementation.
# Requires deployment-specific configuration and validation.
# Execute through the virtual machine administrative console.

set -euo pipefail

export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

CONFIG_DIR="/etc/brains"
CONFIG_FILE="$CONFIG_DIR/maintenance.conf"

# ============================================================
# Administrative Privilege Verification
# ============================================================

if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: Run this script using sudo."
    exit 1
fi

# ============================================================
# Configuration Security Verification
# ============================================================

if [[ ! -d "$CONFIG_DIR" || -L "$CONFIG_DIR" ]]; then
    echo "ERROR: Invalid configuration directory."
    exit 1
fi

if [[ "$(stat -c '%u:%g:%a' "$CONFIG_DIR")" != "0:0:700" ]]; then
    echo "ERROR: Insecure configuration directory permissions."
    exit 1
fi

if [[ ! -f "$CONFIG_FILE" || -L "$CONFIG_FILE" ]]; then
    echo "ERROR: Operational configuration file unavailable."
    exit 1
fi

if [[ "$(stat -c '%u:%g:%a' "$CONFIG_FILE")" != "0:0:600" ]]; then
    echo "ERROR: Insecure configuration file permissions."
    exit 1
fi

source "$CONFIG_FILE"

# ============================================================
# Configuration Validation
# ============================================================

REQUIRED_VARIABLES=(
    NETWORK_INTERFACE
    ISOLATED_PROFILE
    MAINTENANCE_PROFILE
    ISOLATED_SWITCH
    MAINTENANCE_SWITCH
    DNS_PORT
    HTTP_PORT
    HTTPS_PORT
    ROUTE_TEST_DESTINATION
    MAINTENANCE_RULE_PREFIX
    MAINTENANCE_OFF_SCRIPT
)

for variable in "${REQUIRED_VARIABLES[@]}"; do
    value="${!variable:-}"

    if [[ -z "$value" || "$value" == *"<"* || "$value" == *">"* ]]; then
        echo "ERROR: Invalid configuration value: $variable"
        exit 1
    fi
done

if [[ "$ISOLATED_PROFILE" == "$MAINTENANCE_PROFILE" ]]; then
    echo "ERROR: Network profiles must be distinct."
    exit 1
fi

if [[ "$ISOLATED_SWITCH" == "$MAINTENANCE_SWITCH" ]]; then
    echo "ERROR: Virtual switches must be distinct."
    exit 1
fi

if [[ "$MAINTENANCE_RULE_PREFIX" != "BRAINS-MAINT-" ]]; then
    echo "ERROR: Invalid maintenance rule prefix."
    exit 1
fi

if ! declare -p RESTRICTED_NETWORKS >/dev/null 2>&1; then
    echo "ERROR: Restricted networks are not configured."
    exit 1
fi

if [[ "${#RESTRICTED_NETWORKS[@]}" -eq 0 ]]; then
    echo "ERROR: Restricted network list is empty."
    exit 1
fi

# Validate IPv4 addresses using Python's standard library.

validate_ipv4() {
    python3 -c '
import ipaddress
import sys

try:
    ipaddress.IPv4Address(sys.argv[1])
except ValueError:
    sys.exit(1)
' "$1"
}

validate_network() {
    python3 -c '
import ipaddress
import sys

try:
    ipaddress.IPv4Network(sys.argv[1], strict=True)
except ValueError:
    sys.exit(1)
' "$1"
}

validate_port() {
    [[ "$1" =~ ^[1-9][0-9]{0,4}$ ]] &&
        (( 10#$1 <= 65535 ))
}

for network in "${RESTRICTED_NETWORKS[@]}"; do
    if ! validate_network "$network"; then
        echo "ERROR: Invalid restricted network configuration."
        exit 1
    fi
done

for port in "$DNS_PORT" "$HTTP_PORT" "$HTTPS_PORT"; do
    if ! validate_port "$port"; then
        echo "ERROR: Invalid service port configuration."
        exit 1
    fi
done

if ! validate_ipv4 "$ROUTE_TEST_DESTINATION"; then
    echo "ERROR: Invalid route validation destination."
    exit 1
fi

# ============================================================
# Maintenance Preconditions
# ============================================================

if [[ "$MAINTENANCE_OFF_SCRIPT" != "/usr/local/sbin/maintenance-off" ||
      ! -f "$MAINTENANCE_OFF_SCRIPT" ||
      -L "$MAINTENANCE_OFF_SCRIPT" ||
      ! -x "$MAINTENANCE_OFF_SCRIPT" ]]; then
    echo "ERROR: Maintenance cleanup script unavailable."
    exit 1
fi

if [[ "$(stat -c '%u:%g:%a' "$MAINTENANCE_OFF_SCRIPT")" != "0:0:700" ]]; then
    echo "ERROR: Insecure cleanup script permissions."
    exit 1
fi

if ! firewall_status=$(ufw status) || ! grep -q "^Status: active" <<< "$firewall_status"; then
    echo "ERROR: UFW is not active."
    exit 1
fi

if ! ip link show dev "$NETWORK_INTERFACE" >/dev/null 2>&1; then
    echo "ERROR: Configured network interface unavailable."
    exit 1
fi

for profile in "$ISOLATED_PROFILE" "$MAINTENANCE_PROFILE"; do
    if ! nmcli connection show "$profile" >/dev/null 2>&1; then
        echo "ERROR: Required network profile unavailable."
        exit 1
    fi
done

# ============================================================
# Administrator Confirmation
# ============================================================

echo "Confirm that unnecessary application services are stopped."
echo "Confirm that the baseline firewall policies are restrictive."
echo "Switch to the configured maintenance virtual switch:"
echo "$MAINTENANCE_SWITCH"

read -r -p "Continue? [y/N]: " confirm

if [[ "$confirm" != "y" ]]; then
    echo "Maintenance cancelled."
    echo "Confirm that the isolated virtual switch is restored."
    exit 1
fi

# ============================================================
# Error Handling and Rollback
# ============================================================

rollback() {
    trap - ERR INT TERM

    echo "ERROR: Maintenance interrupted or failed."
    echo "Attempting to restore isolation..."

    if "$MAINTENANCE_OFF_SCRIPT"; then
        echo "Guest maintenance cleanup completed."
    else
        echo "CRITICAL: Automatic cleanup failed."
    fi

    echo "Restore the isolated virtual switch immediately:"
    echo "$ISOLATED_SWITCH"

    exit 1
}

set -E
trap rollback ERR INT TERM

# ============================================================
# Maintenance Network Activation
# ============================================================

echo "Activating maintenance network profile..."

nmcli connection up "$MAINTENANCE_PROFILE" \
    ifname "$NETWORK_INTERFACE"

# ============================================================
# Dynamic DNS Discovery
# ============================================================

DNS_SERVERS=$(nmcli -g IP4.DNS device show "$NETWORK_INTERFACE")
DNS="${DNS_SERVERS%%$'\n'*}"

if ! validate_ipv4 "$DNS"; then
    echo "ERROR: No valid IPv4 DNS server found."
    rollback
fi

# ============================================================
# Temporary Firewall Configuration
# ============================================================

echo "Applying maintenance firewall rules..."

ufw insert 1 allow out on "$NETWORK_INTERFACE" \
    to "$DNS" port "$DNS_PORT" proto udp \
    comment "${MAINTENANCE_RULE_PREFIX}DNS"

for network in "${RESTRICTED_NETWORKS[@]}"; do
    ufw deny out on "$NETWORK_INTERFACE" to "$network"
done

ufw allow out on "$NETWORK_INTERFACE" \
    to any port "$HTTP_PORT" proto tcp \
    comment "${MAINTENANCE_RULE_PREFIX}HTTP"

ufw allow out on "$NETWORK_INTERFACE" \
    to any port "$HTTPS_PORT" proto tcp \
    comment "${MAINTENANCE_RULE_PREFIX}HTTPS"

# ============================================================
# Maintenance Status
# ============================================================

echo "Maintenance mode enabled."
echo "WARNING: Full network isolation is suspended."

ufw status numbered
ip route
