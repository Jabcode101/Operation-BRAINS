#!/bin/bash

# Operation BRAINS
# Controlled System Updates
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
    MAINTENANCE_PROFILE
    ISOLATED_SWITCH
    ROUTE_TEST_DESTINATION
    MAINTENANCE_OFF_SCRIPT
)

for variable in "${REQUIRED_VARIABLES[@]}"; do
    value="${!variable:-}"

    if [[ -z "$value" || "$value" == *"<"* || "$value" == *">"* ]]; then
        echo "ERROR: Invalid configuration value: $variable"
        exit 1
    fi
done

if ! python3 -c '
import ipaddress
import sys

try:
    ipaddress.IPv4Address(sys.argv[1])
except ValueError:
    sys.exit(1)
' "$ROUTE_TEST_DESTINATION"; then
    echo "ERROR: Invalid route validation destination."
    exit 1
fi

# ============================================================
# Cleanup Script Verification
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

# ============================================================
# Error Handling and Rollback
# ============================================================

rollback() {
    trap - ERR INT TERM

    echo "ERROR: Update failed or was interrupted."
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
# Maintenance Preconditions
# ============================================================

if ! firewall_status=$(ufw status) || ! grep -q "^Status: active" <<< "$firewall_status"; then
    echo "ERROR: UFW is not active."
    rollback
fi

if ! ip link show dev "$NETWORK_INTERFACE" >/dev/null 2>&1; then
    echo "ERROR: Configured network interface unavailable."
    rollback
fi

ACTIVE_PROFILE=$(nmcli -g GENERAL.CONNECTION \
    device show "$NETWORK_INTERFACE")

if [[ "$ACTIVE_PROFILE" != "$MAINTENANCE_PROFILE" ]]; then
    echo "ERROR: Maintenance profile is not active."
    rollback
fi

if ! ip -4 route get "$ROUTE_TEST_DESTINATION" >/dev/null 2>&1; then
    echo "ERROR: No route to the external validation destination."
    rollback
fi

# ============================================================
# Operating System Updates
# ============================================================

echo "Starting Ubuntu system updates..."

apt-get -o APT::Update::Error-Mode=any update

echo "Installing eligible package upgrades..."

apt-get upgrade

# ============================================================
# Snap Application Updates
# ============================================================

if command -v snap >/dev/null 2>&1; then
    echo "Updating Snap applications..."
    snap refresh
else
    echo "Snap is not installed. Skipping Snap updates."
fi

# ============================================================
# Reboot Requirement Verification
# ============================================================

if [[ -f /var/run/reboot-required ]]; then
    echo "WARNING: System reboot required."
    echo "Restore isolation before rebooting."
fi

# ============================================================
# Maintenance Completion
# ============================================================

echo "System update commands completed."
echo "WARNING: Maintenance connectivity remains enabled."
echo "Run maintenance-off to restore guest isolation."
echo "Restore the isolated virtual switch:"
echo "$ISOLATED_SWITCH"
