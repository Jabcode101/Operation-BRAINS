# Infrastructure Scripts and Utilities

## Overview

This directory contains custom infrastructure automation
scripts and security utilities developed for Operation BRAINS.

These utilities support controlled system maintenance,
network isolation restoration, offline file transfers,
cryptographic integrity verification, and reproducible
infrastructure deployments.

## Engineering Objectives

- Reduce repetitive administrative tasks.
- Support controlled maintenance operations.
- Restore intended network isolation following maintenance.
- Reduce administrative configuration errors.
- Support secure offline file transfers.
- Implement deterministic file integrity verification.
- Promote reusable and maintainable infrastructure tooling.
- Support future infrastructure security automation.

## Directory Structure

```text
scripts/
├── README.md
├── bash/
│   ├── maintenance/
│   │   ├── README.md
│   │   ├── INSTALL.md
│   │   ├── maintenance-on.sh
│   │   ├── maintenance-update.sh
│   │   ├── maintenance-off.sh
│   │   └── maintenance.conf.example
│   └── offline-transfer/
│       └── verify-file-integrity.sh
├── powershell/
│   └── offline-transfer/
│       ├── README.md
│       ├── New-TransferISO.ps1
│       └── Test-FileIntegrity.ps1
└── csharp/
    └── offline-transfer/
        └── BrainsIsoWriter.cs
```

## Utility Collections

| Collection | Documentation | Purpose |
|---|---|---|
| Maintenance Automation | [Maintenance Utilities](bash/maintenance/README.md) | Controlled network activation, software updates, and isolation restoration. |
| Offline File Transfer | [Offline Transfer Utilities](powershell/offline-transfer/README.md) | ISO generation and cross-platform file integrity verification. |

## Maintenance Automation

| Utility | Purpose |
|---|---|
| [maintenance-on.sh](bash/maintenance/maintenance-on.sh) | Activates the authorized maintenance network profile and temporary firewall exceptions. |
| [maintenance-update.sh](bash/maintenance/maintenance-update.sh) | Performs controlled software updates. |
| [maintenance-off.sh](bash/maintenance/maintenance-off.sh) | Removes temporary firewall exceptions and restores the isolated network profile. |
| [maintenance.conf.example](bash/maintenance/maintenance.conf.example) | Provides deployment-specific configuration placeholders. |
| [INSTALL.md](bash/maintenance/INSTALL.md) | Documents installation, operation, and proposed validation procedures. |

The maintenance utilities support an operator-controlled
maintenance lifecycle.

```text
Normal Isolated Operation
           |
           v
Authorized Maintenance Activation
           |
           v
Controlled Software Updates
           |
           v
Temporary Firewall Rule Removal
           |
           v
Network Isolation Restoration
           |
           v
Post-Maintenance Validation
```

Manual hypervisor network changes and operator verification
remain necessary.

## Offline File Transfer

| Utility | Language | Purpose |
|---|---|---|
| [New-TransferISO.ps1](powershell/offline-transfer/New-TransferISO.ps1) | PowerShell | Generates UDF ISO images and reports image integrity information. |
| [Test-FileIntegrity.ps1](powershell/offline-transfer/Test-FileIntegrity.ps1) | PowerShell | Verifies Windows-side SHA-256 file integrity. |
| [BrainsIsoWriter.cs](csharp/offline-transfer/BrainsIsoWriter.cs) | C# | Writes COM image streams to disk using buffered processing. |
| [verify-file-integrity.sh](bash/offline-transfer/verify-file-integrity.sh) | Bash | Verifies Linux-side SHA-256 file integrity. |

The offline transfer utilities support authorized file
movement without requiring external guest network access.

```text
Authorized File Acquisition
           |
           v
Windows-Side Integrity Verification
           |
           v
ISO Image Generation
           |
           v
Hyper-V Virtual Media Attachment
           |
           v
Linux-Side Integrity Verification
           |
           v
Authorized File Handling
```

## Technologies and Dependencies

| Technology | Purpose |
|---|---|
| Bash | Linux infrastructure automation. |
| PowerShell | Windows administration and ISO generation. |
| C# | COM stream processing and file operations. |
| Python 3 | Network address and configuration validation. |
| NetworkManager | Network profile management. |
| UFW | Firewall policy management. |
| APT | Linux software package management. |
| Snap | Software updates where applicable. |
| Windows IMAPI2FS | UDF filesystem image generation. |
| GNU Coreutils | Linux file integrity verification. |
| SHA-256 | Cryptographic integrity verification. |
| Hyper-V | Virtual media attachment and network management. |

## Security Engineering Principles

### Least Privilege

Utilities should operate with only the permissions
required for their intended responsibilities.

Administrative privileges are required for maintenance
operations but are not inherently required for file
integrity verification.

### Fail-Closed Design

Where practical, failed validation prevents progression
to subsequent operational stages.

Error handling and rollback mechanisms reduce risk but
do not guarantee recovery from every failure condition.

### Deterministic Security Validation

Security decisions such as hash comparison, configuration
validation, and firewall rule inspection are performed
using deterministic programming rather than AI-generated
judgments.

### Defense in Depth

Infrastructure utilities complement existing virtualization,
network, operating system, and application security controls.

### Controlled Configuration

Deployment-specific values are separated from public
templates to support portability and information protection.

### Resource Efficiency

Buffered file processing and controlled maintenance
operations support resource-conscious infrastructure
management.

## Implementation Classification

| Collection | Classification | Validation Status |
|---|---|---|
| Maintenance scripts | Sanitized and enhanced adaptations | Original maintenance lifecycle demonstrated; public versions require testing. |
| Maintenance configuration | Public configuration template | Independent validation pending. |
| C# stream writer | Sanitized and enhanced adaptation | Original ISO generation demonstrated; public version requires compilation and testing. |
| PowerShell ISO utility | Sanitized and enhanced adaptation | Original ISO generation demonstrated; public version requires testing. |
| File integrity utilities | Adaptations of manual verification procedures | Independent script testing pending. |

## Deployment Requirements

Before using these utilities:

- Review all source code.
- Confirm operating system and dependency compatibility.
- Replace deployment-specific configuration placeholders.
- Verify required filesystem permissions.
- Preserve existing configurations and application data.
- Test utilities within an authorized environment.
- Validate expected behavior and failure handling.
- Document unexpected results and remediation activities.

Do not replace working infrastructure scripts with public
adaptations without completing appropriate validation.

## Privacy and Information Handling

Public utilities exclude personal identifiers, private
network addresses, deployment-specific service ports,
credentials, private keys, and proprietary workflows.

Populated configuration files and sensitive operational
information must remain outside the public repository.

## Known Limitations

- Public script adaptations require independent testing.
- Maintenance operations require manual operator coordination.
- Rollback mechanisms cannot guarantee recovery from every
  failure or abrupt process termination.
- Maintenance network access is not restricted exclusively
  to approved software repositories.
- File integrity verification does not establish publisher
  authenticity or detect malware.
- Offline transfer utilities do not provide file encryption.
- Comprehensive symbolic link and reparse point protection
  is not implemented.
- Automated regression testing and infrastructure auditing
  remain future improvements.

## Future Improvements

- Automated script syntax validation.
- Static code analysis.
- Automated infrastructure security auditing.
- Configuration drift detection.
- Automated regression testing.
- Maintenance timeout enforcement.
- Enhanced software supply chain verification.
- Automated backup and recovery procedures.
- Structured security event reporting.

## Related Documentation

- [System Architecture](../docs/architecture.md)
- [Network Security](../docs/network-security.md)
- [Operating System Hardening](../docs/os-hardening.md)
- [Secure Maintenance](../docs/secure-maintenance.md)
- [Secure Offline File Transfer](../docs/offline-file-transfer.md)
- [Security Testing and Validation](../docs/security-testing.md)
- [Infrastructure Configurations](../configs/README.md)
