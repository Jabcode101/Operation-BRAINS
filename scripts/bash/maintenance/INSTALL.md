# Maintenance Automation Installation and Validation

## Overview

This guide describes the proposed installation, configuration, and validation procedures for the Operation BRAINS maintenance automation scripts.

The public scripts are adapted from the original implementation and include additional configuration validation, security checks, and error handling mechanisms.

The public templates require independent testing before operational deployment.

## 1. Prerequisites

The target environment should include:

- Ubuntu Linux running within Hyper-V.
- Administrative virtual machine console access.
- A configured and active UFW firewall.
- Restrictive default firewall policies.
- NetworkManager.
- Bash.
- Python 3.
- GNU Coreutils.
- AWK and grep.
- iproute2.
- APT.
- Snap, if applicable.

The maintenance scripts assume that the underlying network security architecture has already been configured.

## 2. Virtual Network Requirements

Two virtual network attachments are required.

| Virtual Network | Purpose |
| --- | --- |
| Dedicated Internal Virtual Switch | Normal isolated infrastructure operation. |
| Maintenance Virtual Switch | Temporary external connectivity during authorized maintenance. |

The original implementation uses the Hyper-V Default Switch for maintenance connectivity.

Two corresponding NetworkManager connection profiles are required within the guest operating system.

| Network Profile | Purpose |
| --- | --- |
| Isolated Profile | Static network configuration without an external default gateway. |
| Maintenance Profile | Temporary dynamically assigned network configuration. |

The maintenance profile should not automatically activate during normal isolated operation.

Virtual switch transitions remain administrator-controlled.

## 3. Dependency Verification

Verify that the required commands are available:

```bash
for command in bash python3 ufw nmcli ip awk grep stat install apt-get; do
    if command -v "$command" >/dev/null 2>&1; then
        echo "AVAILABLE: $command"
    else
        echo "MISSING: $command"
    fi
done
```

Snap is optional and is checked separately by the maintenance update script.

## 4. Script Review and Syntax Validation

Review all script source code before installation.

From the maintenance scripts directory, perform Bash syntax validation:

```bash
bash -n maintenance-on.sh
bash -n maintenance-update.sh
bash -n maintenance-off.sh
bash -n maintenance.conf.example
```

If ShellCheck is available, perform additional static analysis:

```bash
shellcheck maintenance-on.sh
shellcheck maintenance-update.sh
shellcheck maintenance-off.sh
```

Review all reported findings before proceeding.

Syntax validation and static analysis do not establish runtime correctness or security effectiveness.

## 5. Configuration Directory Preparation

Create a dedicated root-managed configuration directory:

```bash
sudo install -d -o root -g root -m 700 /etc/brains
```

Verify ownership and permissions:

```bash
sudo stat -c '%U:%G %a %n' /etc/brains
```

Expected ownership and permissions:

```text
root:root 700
```

Confirm that the directory and its parent directories are appropriately protected against unauthorized modification.

## 6. Operational Configuration

For a fresh installation, copy the configuration template:

```bash
sudo install -o root -g root -m 600 \
    maintenance.conf.example \
    /etc/brains/maintenance.conf
```

Do not overwrite an existing operational configuration without reviewing and preserving it.

Edit the configuration:

```bash
sudoedit /etc/brains/maintenance.conf
```

Populate all required deployment-specific values.

| Configuration Variable | Required Information |
| --- | --- |
| NETWORK_INTERFACE | Guest network interface identifier. |
| ISOLATED_PROFILE | Normal NetworkManager profile name. |
| MAINTENANCE_PROFILE | Maintenance NetworkManager profile name. |
| ISOLATED_SWITCH | Isolated virtual switch name. |
| MAINTENANCE_SWITCH | Maintenance virtual switch name. |
| RESTRICTED_NETWORKS | IPv4 network ranges requiring outbound restrictions. |
| DNS_PORT | DNS service port. |
| HTTP_PORT | HTTP service port. |
| HTTPS_PORT | HTTPS service port. |
| ROUTE_TEST_DESTINATION | External IPv4 route validation destination. |
| MAINTENANCE_RULE_PREFIX | Reserved maintenance firewall rule identifier. |
| MAINTENANCE_OFF_SCRIPT | Approved installed cleanup script location. |

The operational configuration must not contain unresolved placeholders.

Because the configuration is sourced as Bash code by privileged scripts, only trusted administrators should modify it.

Never commit the populated operational configuration to public version control.

## 7. Configuration Permission Verification

Verify the operational configuration permissions:

```bash
sudo stat -c '%U:%G %a %n' \
    /etc/brains/maintenance.conf
```

Expected ownership and permissions:

```text
root:root 600
```

Validate configuration syntax:

```bash
sudo bash -n /etc/brains/maintenance.conf
```

Syntax validation does not verify that the configured values are appropriate for the target infrastructure.

## 8. Script Installation

The following commands are intended for a fresh, authorized test deployment.

Review existing destination files before installation. These commands can overwrite previously installed scripts.

```bash
sudo install -o root -g root -m 700 \
    maintenance-on.sh \
    /usr/local/sbin/maintenance-on

sudo install -o root -g root -m 700 \
    maintenance-update.sh \
    /usr/local/sbin/maintenance-update

sudo install -o root -g root -m 700 \
    maintenance-off.sh \
    /usr/local/sbin/maintenance-off
```

Verify installed file ownership and permissions:

```bash
sudo ls -l /usr/local/sbin/maintenance-*
```

Expected permissions for each installed script:

```text
-rwx------ root root
```

Review effective administrative privileges and parent directory permissions.

## 9. Baseline Security Inspection

Before initiating maintenance, inspect the existing infrastructure configuration.

```bash
sudo ufw status verbose

nmcli connection show

nmcli connection show --active

ip -4 route

ip -6 route

ip -6 addr show
```

Verify that:

- The firewall is active.
- Intended default-deny policies are configured.
- Required permanent firewall rules are present.
- No unexpected maintenance exceptions exist.
- The isolated network profile is active.
- The intended isolated virtual switch is attached.
- External network routing is unavailable.
- IPv6 restrictions are appropriately configured.

Resolve unexpected findings before continuing.

## 10. Maintenance Execution Procedure

Perform maintenance through the virtual machine administrative console.

### Phase A: Preparation

1. Authorize the maintenance operation.
2. Confirm administrative console access.
3. Stop unnecessary application services.
4. Review the current security configuration.
5. Establish an appropriate recovery procedure.
6. Confirm that no other maintenance operation is running.
7. Attach the maintenance virtual switch.

### Phase B: Maintenance Activation

Execute:

```bash
sudo /usr/local/sbin/maintenance-on
```

Review the resulting firewall and routing configuration.

Confirm that temporary connectivity is limited to the intended maintenance requirements.

### Phase C: System Updates

Execute:

```bash
sudo /usr/local/sbin/maintenance-update
```

Review proposed package upgrades before approving installation.

Monitor the update process and investigate reported errors.

Record whether a system reboot is required.

### Phase D: Isolation Restoration

Execute:

```bash
sudo /usr/local/sbin/maintenance-off
```

Restore the dedicated isolated virtual switch through Hyper-V.

Complete all required manual security validation.

Do not resume normal application operations if cleanup fails or isolation cannot be established.

### Phase E: Post-Maintenance Recovery

After confirming that isolation has been restored:

1. Perform any required system reboot.
2. Revalidate the firewall and network configuration.
3. Restart authorized application services.
4. Verify local application functionality.
5. Record maintenance results and unexpected findings.

## 11. Functional Validation Plan

| Test ID | Test Description | Expected Result |
| --- | --- | --- |
| SCRIPT-001 | Execute without administrative privileges. | Execution rejected. |
| SCRIPT-002 | Inspect insecure configuration permissions. | Execution rejected. |
| SCRIPT-003 | Inspect unresolved configuration placeholders. | Execution rejected. |
| SCRIPT-004 | Supply an invalid IPv4 configuration value. | Validation failure reported. |
| SCRIPT-005 | Cancel maintenance activation. | Guest maintenance activation does not proceed. |
| SCRIPT-006 | Activate authorized maintenance connectivity. | Intended profile and temporary rules established. |
| SCRIPT-007 | Execute authorized system updates. | Update commands complete or failures are reported. |
| SCRIPT-008 | Execute maintenance cleanup. | Temporary rules removed and isolated profile restored. |
| SCRIPT-009 | Repeat maintenance cleanup. | No unintended firewall rules removed. |
| SCRIPT-010 | Verify post-maintenance routing. | Intended external routing restrictions restored. |

These tests are proposed validation activities for the public templates.

Successful execution of the original scripts does not establish that the public templates have passed these tests.

## 12. Failure and Recovery Testing

Failure scenarios should be evaluated within a disposable or appropriately recoverable test environment.

| Scenario | Expected Behavior |
| --- | --- |
| Invalid network profile | Activation fails and cleanup is attempted where applicable. |
| Invalid DNS configuration | Maintenance activation fails and cleanup is attempted. |
| Package update failure | Cleanup is attempted. |
| Interrupted update operation | Cleanup is attempted when the interruption is handled. |
| Firewall rule deletion failure | Failure recorded and network restoration attempted. |
| Inactive firewall during cleanup | Failure recorded and network restoration attempted. |
| Unexpected external route | Security validation failure reported. |
| Unexpected restart | Administrator verifies and restores the restrictive baseline. |

Recovery behavior is not guaranteed under every failure condition.

Network rollback does not reverse installed package changes.

## 13. Emergency Recovery

If automated cleanup fails:

1. Use the virtual machine administrative console.
2. Disconnect the maintenance virtual network attachment.
3. Restore the intended isolated virtual network.
4. Inspect the guest network profile.
5. Inspect and restore the restrictive firewall configuration.
6. Remove unauthorized temporary firewall exceptions.
7. Verify IPv4 and IPv6 routing restrictions.
8. Investigate the cause of the failure.
9. Complete security validation before restarting application services.

Do not rely exclusively on automated cleanup mechanisms.

## 14. Validation Status

| Validation Activity | Public Template Status |
| --- | --- |
| Manual source review | Initial review completed |
| Bash syntax testing | Pending |
| ShellCheck analysis | Pending |
| Fresh deployment testing | Pending |
| Functional testing | Pending |
| Negative testing | Pending |
| Recovery testing | Pending |
| Security regression testing | Pending |

The public maintenance scripts are engineering templates and should not be considered production-ready.

## Related Documentation

- [Maintenance Automation](README.md)
- [Secure Maintenance](../../../docs/secure-maintenance.md)
- [Network Security](../../../docs/network-security.md)
- [Security Testing and Validation](../../../docs/security-testing.md)
