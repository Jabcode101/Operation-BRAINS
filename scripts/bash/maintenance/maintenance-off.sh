#!/bin/bash

# Operation BRAINS
# Controlled Isolation Restoration
#
# Sanitized and adapted from the original implementation.
# Requires deployment-specific configuration and validation.
# Execute through the virtual machine administrative console.

set -euo pipefail

export LC_ALL=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

CONFIG_DIR="/etc/brains"
CONFIG_FILE="$CONFIG_DIR/maintenance.conf"

FAILURES=0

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
    ISOLATED_SWITCH
    ROUTE_TEST_DESTINATION
    MAINTENANCE_RULE_PREFIX
)

for variable in "${REQUIRED_VARIABLES[@]}"; do
    value="${!variable:-}"

    if [[ -z "$value" || "$value" == *"<"* || "$value" == *">"* ]]; then
        echo "ERROR: Invalid configuration value: $variable"
        exit 1
    fi
done

if [[ "$MAINTENANCE_RULE_PREFIX" != "BRAINS-MAINT-" ]]; then
    echo "ERROR: Invalid maintenance rule prefix."
    exit 1
fi

# ============================================================
# Failure Reporting
# ============================================================

record_failure() {
    echo "CRITICAL: $1" >&2
    FAILURES=$((FAILURES + 1))
}

# ============================================================
# Temporary Firewall Rule Removal
# ============================================================

remove_maintenance_rules() {
    local status
    local rule

    while true; do

        if ! status=$(ufw status numbered); then
            return 1
        fi

        if ! rule=$(printf '%s\n' "$status" | awk \
            -v prefix="$MAINTENANCE_RULE_PREFIX" '
            /^[[:space:]]*[[]/ {
                number=$0
                sub(/^[[:space:]]*[[][[:space:]]*/, "", number)
                sub(/[]].*$/, "", number)

                if (index($0, prefix) > 0) {
                    found=number
                }
            }
            END { print found }
        '); then
            return 1
        fi

        [[ -n "$rule" ]] || break

        if [[ ! "$rule" =~ ^[1-9][0-9]*$ ]]; then
            echo "ERROR: Invalid firewall rule number."
            return 1
        fi

        echo "Removing maintenance rule $rule..."

        if ! ufw --force delete "$rule"; then
            return 1
        fi
    done

    if ! status=$(ufw status numbered); then
        return 1
    fi

    if grep -Fq -- "$MAINTENANCE_RULE_PREFIX" <<< "$status"; then
        echo "ERROR: Temporary maintenance rules remain."
        return 1
    fi

    return 0
}

# ============================================================
# Firewall Cleanup
# ============================================================

echo "Removing temporary maintenance firewall rules..."

if firewall_status=$(ufw status); then

    if grep -q "^Status: active" <<< "$firewall_status"; then

        if remove_maintenance_rules; then
            echo "Temporary maintenance rule cleanup completed."
        else
            record_failure "Firewall rule cleanup failed."
        fi

    else
        record_failure "UFW is not active. Firewall cleanup could not be verified."
    fi

else
    record_failure "Unable to inspect firewall status."
fi

# ============================================================
# Isolated Network Profile Restoration
# ============================================================

echo "Restoring isolated network profile..."

if nmcli connection up "$ISOLATED_PROFILE" \
    ifname "$NETWORK_INTERFACE"; then

    echo "Isolated network profile activation completed."

else
    record_failure "Unable to activate isolated network profile."
fi

# ============================================================
# Active Network Profile Verification
# ============================================================

if active_profile=$(nmcli -g GENERAL.CONNECTION \
    device show "$NETWORK_INTERFACE"); then

    if [[ "$active_profile" == "$ISOLATED_PROFILE" ]]; then
        echo "PASS: Intended isolated network profile is active."
    else
        record_failure "Unexpected active network profile."
    fi

else
    record_failure "Unable to verify active network profile."
fi

# ============================================================
# Firewall Policy Verification
# ============================================================

echo "Verifying firewall configuration..."

if firewall_status=$(ufw status verbose); then

    printf '%s\n' "$firewall_status"

    if ! grep -q "^Status: active" <<< "$firewall_status"; then
        record_failure "Guest firewall is not active."
    fi

    if ! grep -Eq '^Default: deny \(incoming\), deny \(outgoing\)' \
        <<< "$firewall_status"; then

        record_failure "Expected default-deny firewall policies not detected."
    fi

else
    record_failure "Unable to verify firewall configuration."
fi

# ============================================================
# Routing Configuration Verification
# ============================================================

echo "Inspecting IPv4 routing configuration..."

if ! ip -4 route; then
    record_failure "Unable to inspect IPv4 routing configuration."
fi

if default_routes=$(ip -4 route show default); then

    if [[ -n "$default_routes" ]]; then
        record_failure "Unexpected default IPv4 route detected."
    else
        echo "PASS: No default IPv4 route detected."
    fi

else
    record_failure "Unable to inspect default IPv4 routes."
fi

# ============================================================
# External Route Validation
# ============================================================

if python3 -c '
import ipaddress
import sys

try:
    ipaddress.IPv4Address(sys.argv[1])
except ValueError:
    sys.exit(1)
' "$ROUTE_TEST_DESTINATION"; then

    if route_result=$(ip -4 route get \
        "$ROUTE_TEST_DESTINATION" 2>&1); then

        record_failure "External validation destination remains routable."

    elif [[ "$route_result" == *"Network is unreachable"* ]]; then

        echo "PASS: External IPv4 validation route unavailable."

    else
        record_failure "External route validation was inconclusive."
    fi

else
    record_failure "Invalid route validation destination."
fi

# ============================================================
# IPv6 Configuration Inspection
# ============================================================

echo "Inspecting IPv6 configuration..."

if ! ip -6 addr show; then
    record_failure "Unable to inspect IPv6 configuration."
fi

if ! ip -6 route; then
    record_failure "Unable to inspect IPv6 routing configuration."
fi

echo "Manual verification of IPv6 restrictions is required."

# ============================================================
# Virtual Network Restoration Reminder
# ============================================================

echo "IMPORTANT: Restore and verify the isolated virtual switch:"
echo "$ISOLATED_SWITCH"

# ============================================================
# Final Security Status
# ============================================================

if [[ "$FAILURES" -gt 0 ]]; then

    echo "CRITICAL: Cleanup reported $FAILURES failure(s)."
    echo "Do not resume normal application operations."
    echo "Manual isolation restoration and investigation required."

    exit 1
fi

echo "Automated guest cleanup checks passed."
echo "Complete manual security validation before resuming operations."

exit 0
