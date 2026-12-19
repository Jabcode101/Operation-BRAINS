# Controlled Maintenance Automation

## Overview

The Operation BRAINS maintenance automation system provides a controlled mechanism for temporarily enabling network connectivity, performing authorized system updates, and restoring network isolation.

The public scripts are adapted from the original implementation, with deployment-specific information replaced by configurable values.

## Script Inventory

| File | Purpose |
| --- | --- |
| [maintenance-on.sh](maintenance-on.sh) | Activate temporary maintenance connectivity. |
| [maintenance-update.sh](maintenance-update.sh) | Perform authorized system and application updates. |
| [maintenance-off.sh](maintenance-off.sh) | Remove temporary firewall exceptions and restore isolation. |
| [maintenance.conf.example](maintenance.conf.example) | Provide a reusable configuration template. |
| [INSTALL.md](INSTALL.md) | Document installation, configuration, validation, and recovery procedures. |

## Engineering Objectives

- Maintain restrictive network security during normal operation.
- Enable temporary connectivity for authorized maintenance.
- Reduce repetitive administrative operations.
- Validate configuration and execution preconditions.
- Attempt isolation restoration following applicable failures.
- Support repeatable infrastructure administration.
- Separate deployment configuration from script logic.

## Dependencies

| Technology | Purpose |
| --- | --- |
| Bash | Script execution and error handling. |
| Python 3 | IPv4 address and network range validation. |
| UFW | Firewall configuration and rule management. |
| NetworkManager | Network profile management. |
| iproute2 | Network and routing inspection. |
| GNU Coreutils | File management and permission verification. |
| APT | Ubuntu package management. |
| Snap | Optional application updates. |
| AWK | Firewall rule identification and text processing. |
| grep | Command output inspection. |
| Hyper-V | Virtual network attachment and administrative console access. |

## Network Architecture

The maintenance architecture requires two virtual network attachments:

- Dedicated internal virtual switch for normal isolated operation.
- Maintenance virtual switch for temporary external connectivity.

Two corresponding NetworkManager connection profiles are configured within the guest operating system.

Virtual switch transitions remain administrator-controlled.

## Operational Lifecycle

    Normal Isolated Operation
              |
              v
    Administrator Authorization
              |
              v
    Stop Unnecessary Application Services
              |
              v
    Attach Maintenance Virtual Switch
              |
              v
    maintenance-on
              |
              v
    maintenance-update
              |
              v
    maintenance-off
              |
              v
    Restore Isolated Virtual Switch
              |
              v
    Complete Security Validation
              |
              v
    Normal Isolated Operation

## Security Mechanisms

| Mechanism | Purpose |
| --- | --- |
| Root Privilege Verification | Prevent unsupported non-administrative execution. |
| Configuration Permission Checks | Protect privileged configuration loading. |
| Input Validation | Reject selected invalid configuration values. |
| Restricted PATH | Reduce unintended executable resolution. |
| Administrator Confirmation | Require explicit maintenance authorization. |
| Signal Trapping | Attempt cleanup following applicable interruptions. |
| Dynamic Firewall Rule Identification | Identify temporary firewall exceptions. |
| Failure Reporting | Record unsuccessful cleanup and validation operations. |
| Post-Maintenance Validation | Evaluate selected security conditions. |

## Configuration Management

Deployment-specific values are maintained separately from reusable script logic.

The operational configuration must be protected against unauthorized modification and must not be committed to public version control.

The proposed installation uses the following permission settings:

| Resource | Ownership | Permissions |
| --- | --- | --- |
| Installed Scripts | root:root | 700 |
| Operational Configuration | root:root | 600 |
| Configuration Directory | root:root | 700 |

Trusted parent directory permissions must also be maintained.

## Error Handling and Rollback

The maintenance activation and update scripts attempt to invoke the isolation restoration script following applicable failures.

The isolation restoration script attempts firewall cleanup and network profile restoration independently.

Rollback refers to network and firewall recovery. It does not reverse installed software updates.

Automatic recovery is not guaranteed under every failure condition.

## Known Limitations

- Manual virtual switch transitions.
- Manual application service shutdown.
- Broad maintenance-related outbound permissions.
- No automatic maintenance expiration.
- No concurrent execution locking.
- Incomplete automated IPv6 security validation.
- Incomplete unexpected restart recovery testing.
- No package version rollback mechanism.
- Public template runtime validation remains pending.

## Installation and Validation

Detailed installation, configuration, execution, testing, and recovery procedures are available in:

[Maintenance Automation Installation and Validation](INSTALL.md)

## Implementation Status

The original maintenance scripts were developed and used within the original infrastructure environment.

The public versions incorporate additional portability, configuration security, and defensive programming mechanisms.

These enhancements require independent validation before operational use.

The public templates should not be considered production-ready.

## Related Documentation

- [System Architecture](../../../docs/architecture.md)
- [Network Security](../../../docs/network-security.md)
- [Secure Maintenance](../../../docs/secure-maintenance.md)
- [Operating System Hardening](../../../docs/os-hardening.md)
- [Security Testing and Validation](../../../docs/security-testing.md)
