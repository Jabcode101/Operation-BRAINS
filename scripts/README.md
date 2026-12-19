# Infrastructure Automation Scripts

## Overview

Operation BRAINS incorporates custom infrastructure automation scripts designed to support controlled system administration, security configuration, and repeatable infrastructure deployment.

These scripts demonstrate practical applications of cybersecurity engineering, system administration, defensive programming, and infrastructure automation.

The public implementations are derived from scripts developed during the original infrastructure deployment, with deployment-specific information removed or replaced with configurable values.

## Engineering Objectives

The infrastructure automation scripts are designed to support:

- Repeatable administrative procedures.
- Controlled maintenance connectivity.
- Restoration of network isolation.
- Secure offline file transfer.
- Cryptographic file integrity verification.
- Reduced manual configuration errors.
- Defensive error handling.
- Least-privilege operation.
- Configuration portability.
- Infrastructure reproducibility.
- Security validation.

## Technologies

| Technology | Purpose |
| --- | --- |
| Bash | Linux administration and infrastructure automation. |
| PowerShell | Windows administration and host-side automation. |
| C# | Custom utility development and virtual media generation. |
| NetworkManager | Linux network profile management. |
| UFW | Host-based firewall configuration. |
| APT | Ubuntu package management. |
| Snap | Application package management. |
| AWK | Structured text processing and firewall rule identification. |
| SHA-256 | Cryptographic file integrity verification. |

## Planned Directory Structure

    scripts/
    ├── README.md
    ├── bash/
    │   └── maintenance/
    │       ├── README.md
    │       ├── maintenance.conf.example
    │       ├── maintenance-on.sh
    │       ├── maintenance-update.sh
    │       └── maintenance-off.sh
    ├── powershell/
    └── csharp/

The directory structure will expand as additional infrastructure automation utilities are reviewed and published.

## Script Inventory

| Script | Language | Purpose | Publication Status |
| --- | --- | --- | --- |
| maintenance-on.sh | Bash | Activate controlled maintenance connectivity. | Under preparation |
| maintenance-update.sh | Bash | Perform controlled system and application updates. | Under preparation |
| maintenance-off.sh | Bash | Remove temporary firewall exceptions and restore isolation. | Under preparation |
| ISO Creation Utility | PowerShell and C# | Generate virtual media for offline file transfer. | Planned |
| File Integrity Verification | PowerShell and Bash | Calculate and compare cryptographic file hashes. | Planned |
| Infrastructure Validation Utilities | Bash and PowerShell | Support repeatable security configuration validation. | Future development |

## Script Design Principles

### Least Privilege

Scripts should execute with the minimum privileges required for their intended operations.

Administrative privileges are required for operations involving firewall modification, network configuration, and system package management.

Elevated privileges should not be granted to unrelated automation components.

### Defensive Programming

Infrastructure automation should anticipate invalid inputs, unexpected system states, and execution failures.

Relevant defensive programming mechanisms include:

- Input validation.
- Precondition verification.
- Explicit error handling.
- Controlled execution environments.
- Administrator confirmation.
- Signal handling.
- Cleanup procedures.
- Post-execution validation.

### Configuration Separation

Deployment-specific configuration should remain separate from reusable script logic.

Configurable values may include:

- Network interface identifiers.
- Network profile names.
- Virtual switch names.
- Network addressing information.
- Service port assignments.
- Restricted network ranges.
- Validation destinations.

Configuration files used by privileged scripts must be protected against unauthorized modification.

### Fail-Secure Design

Security-sensitive automation should attempt to preserve or restore restrictive infrastructure conditions following execution failures.

The maintenance scripts incorporate cleanup mechanisms intended to restore network isolation following applicable errors or interruptions.

These mechanisms do not guarantee successful recovery under every possible failure condition.

### Maintainability

Scripts should remain readable, appropriately documented, and organized according to their operational responsibilities.

Maintainability considerations include:

- Descriptive variable names.
- Consistent error messages.
- Documented dependencies.
- Clearly defined responsibilities.
- Reusable configuration.
- Version control.
- Repeatable validation procedures.

## Script Implementation Status

The following classifications distinguish original implementations from public templates and future development.

| Classification | Description |
| --- | --- |
| Original Implementation | Script developed and used within the original infrastructure environment. |
| Sanitized Template | Public implementation adapted to remove deployment-specific information. |
| Proposed Enhancement | Modification intended to improve security, portability, or maintainability. |
| Validated Template | Public implementation successfully tested under documented deployment conditions. |
| Future Development | Utility or capability that has not yet been implemented. |

Successful execution of an original implementation does not independently establish successful execution of its sanitized or modified public equivalent.

## Security Requirements

Before executing infrastructure automation scripts:

- Review the complete script source code.
- Verify required dependencies.
- Review deployment-specific configuration.
- Confirm appropriate execution privileges.
- Protect privileged scripts and configuration files.
- Establish an appropriate recovery procedure.
- Confirm administrative console accessibility.
- Evaluate potential infrastructure disruption.
- Conduct testing within an authorized environment.

Scripts that modify network or firewall configuration may interrupt remote administrative connectivity.

Virtual machine console access should remain available during security-sensitive network operations.

## Public Repository Privacy

Public scripts and configuration templates intentionally exclude:

- Internal hostnames.
- Internal account identifiers.
- Specific network addresses.
- Specific service port assignments.
- Deployment-specific network identifiers.
- Authentication credentials.
- Cryptographic private keys.
- Access tokens.
- Proprietary application data.

Deployment-specific values should be supplied through appropriately protected local configuration.

Sensitive operational configuration should not be committed to public version control.

## Testing and Validation

Infrastructure automation should undergo appropriate validation before operational use.

Recommended testing activities include:

- Script syntax validation.
- Static code analysis.
- Configuration validation.
- Positive functional testing.
- Negative testing.
- Error handling validation.
- Recovery testing.
- Repeated execution testing.
- Security regression testing.

Bash scripts may be evaluated using tools such as Bash syntax checking and ShellCheck.

Static analysis does not independently establish runtime correctness or security effectiveness.

Additional testing methodology is documented in:

[Security Testing and Validation](../docs/security-testing.md)

## Related Documentation

| Document | Description |
| --- | --- |
| [System Architecture](../docs/architecture.md) | Infrastructure architecture and engineering decisions. |
| [Network Security](../docs/network-security.md) | Network isolation and firewall configuration. |
| [Operating System Hardening](../docs/os-hardening.md) | Operating system security and privilege restrictions. |
| [Secure Maintenance](../docs/secure-maintenance.md) | Controlled maintenance architecture and procedures. |
| [Secure Offline File Transfer](../docs/offline-file-transfer.md) | Offline transfer mechanisms and integrity verification. |
| [Security Testing and Validation](../docs/security-testing.md) | Security testing methodology and validation requirements. |

## Known Limitations

The public automation collection remains under development.

Recognized limitations include:

- Deployment-specific configuration requirements.
- Incomplete public template validation.
- Incomplete automated regression testing.
- Manual virtualization platform operations.
- Incomplete recovery scenario testing.
- Potential operating system and dependency compatibility differences.

Public templates should not be considered production-ready without appropriate review, configuration, and validation.

## Engineering Rationale

Infrastructure automation was incorporated into Operation BRAINS to improve administrative consistency, reduce repetitive manual operations, and establish reusable infrastructure deployment procedures.

The objective is to develop maintainable automation that supports security requirements rather than prioritizing convenience at the expense of infrastructure protection.

Future development will expand automation capabilities alongside corresponding security controls, documentation, and validation procedures.

# Controlled Maintenance Automation

## Overview

The Operation BRAINS maintenance scripts provide a controlled mechanism for temporarily enabling external network connectivity, performing system updates, and restoring normal network isolation.

The scripts were developed to address the operational challenges associated with maintaining a restrictively configured, locally hosted infrastructure.

The public versions are adapted from the original implementation and use configurable deployment-specific values.

## Script Inventory

| Script | Responsibility |
| --- | --- |
| maintenance-on.sh | Activate temporary maintenance connectivity and configure firewall exceptions. |
| maintenance-update.sh | Perform operating system and application updates. |
| maintenance-off.sh | Remove temporary firewall exceptions and restore network isolation. |
| maintenance.conf.example | Provide a reusable deployment configuration template. |

## Engineering Objectives

- Maintain restrictive network configuration during normal operation.
- Enable temporary connectivity for authorized maintenance.
- Reduce unnecessary manual firewall modifications.
- Validate required system conditions before execution.
- Attempt isolation restoration following applicable failures.
- Verify selected post-maintenance security conditions.
- Support repeatable infrastructure administration.
- Separate deployment configuration from script logic.

## Dependencies

| Dependency | Purpose |
| --- | --- |
| Bash | Script execution and error handling. |
| UFW | Firewall configuration and temporary rule management. |
| NetworkManager | Network profile activation and inspection. |
| iproute2 | Routing and network interface inspection. |
| APT | Ubuntu package metadata retrieval and package upgrades. |
| Snap | Installed Snap application updates. |
| AWK | Firewall rule identification and text processing. |
| Hyper-V | Virtual network attachment and administrative console access. |

The scripts were originally developed for an Ubuntu guest operating system running within Hyper-V.

Compatibility with other Linux distributions and virtualization platforms has not been established.

## Maintenance Architecture

The maintenance architecture separates normal isolated operation from temporary maintenance connectivity.

    Normal Isolated Operation
              |
              v
    Administrator Authorization
              |
              v
    Stop Relevant Application Services
              |
              v
    Change Virtual Network Attachment
              |
              v
    Execute Maintenance-On
              |
              v
    Temporary Maintenance Connectivity
              |
              v
    Execute Maintenance-Update
              |
              v
    Execute Maintenance-Off
              |
              v
    Restore Isolated Virtual Network
              |
              v
    Validate Security Configuration
              |
              v
    Normal Isolated Operation

The virtualization platform operations remain administrator-controlled.

The guest scripts do not independently modify or verify Hyper-V virtual switch assignments.

## Maintenance-On

The maintenance activation script is responsible for establishing temporary network connectivity.

Primary responsibilities include:

- Verify administrative execution privileges.
- Confirm that the guest firewall is active.
- Require explicit administrator confirmation.
- Activate the maintenance network profile.
- Discover the assigned IPv4 DNS server.
- Apply temporary DNS communication exceptions.
- Maintain designated private network restrictions.
- Permit selected maintenance-related communication.
- Display resulting firewall and routing configuration.
- Attempt cleanup following applicable errors or interruptions.

Temporary maintenance firewall rules are assigned identifiable comments to support subsequent removal.

Maintenance connectivity is not exclusively restricted to approved package repositories.

## Maintenance-Update

The system update script is responsible for performing authorized operating system and application updates.

Primary responsibilities include:

- Verify administrative execution privileges.
- Confirm that the guest firewall is active.
- Verify that the maintenance network profile is active.
- Confirm that a route to a designated external destination exists.
- Retrieve updated package repository metadata.
- Install eligible package upgrades.
- Refresh installed Snap applications.
- Identify system reboot requirements.
- Attempt cleanup following applicable update failures.

The update process includes general package upgrades rather than exclusively security-related updates.

Successful completion of the update script requires a subsequent isolation restoration procedure.

## Maintenance-Off

The isolation restoration script is responsible for removing temporary maintenance connectivity.

Primary responsibilities include:

- Verify administrative execution privileges.
- Inspect temporary maintenance firewall rules.
- Dynamically identify maintenance rule numbers.
- Remove identified temporary firewall exceptions.
- Verify that temporary rule labels are no longer present.
- Activate the isolated network profile.
- Inspect firewall and routing configuration.
- Evaluate external IPv4 route availability.
- Remind the administrator to restore the isolated virtual switch.

Firewall rule numbers are retrieved again following each deletion to reduce the risk of removing unintended rules due to rule renumbering.

Concurrent firewall modifications may interfere with this process.

## Shared Configuration

Deployment-specific settings should be maintained separately from reusable script logic.

The shared configuration template will provide configurable values for:

- Network interface identifiers.
- Normal network profile names.
- Maintenance network profile names.
- Virtual switch names.
- Restricted network ranges.
- Maintenance service port assignments.
- External route validation destinations.
- Installed script locations.

The actual operational configuration must remain outside public version control.

Because the scripts require administrative privileges, configuration files must be protected against unauthorized modification.

Configuration templates should be reviewed and populated before installation or execution.

## Temporary Firewall Rule Management

Temporary firewall rules utilize a consistent identification prefix.

    BRAINS-MAINT-

This prefix allows maintenance-related firewall rules to be identified without relying on fixed rule numbers.

The cleanup process retrieves the current firewall rules, identifies a matching temporary rule, removes it, and repeats the inspection.

Permanent firewall rules should not use the reserved maintenance rule prefix.

The firewall should not be modified concurrently while maintenance cleanup is in progress.

## Defensive Programming

The original maintenance scripts incorporate several defensive programming mechanisms.

| Mechanism | Purpose |
| --- | --- |
| Strict Bash Options | Improve detection of selected execution errors. |
| Root Privilege Checks | Prevent unsupported non-administrative execution. |
| Restricted PATH | Reduce exposure to unintended executable resolution. |
| Consistent Locale | Support predictable command output processing. |
| Administrator Confirmation | Require explicit approval before maintenance activation. |
| Precondition Validation | Verify required system conditions. |
| Signal Trapping | Attempt cleanup following applicable interruptions. |
| Dynamic Rule Identification | Reduce dependence on fixed firewall rule numbers. |
| Post-Execution Validation | Evaluate selected security conditions following cleanup. |

These mechanisms reduce selected operational risks but do not guarantee successful recovery under every failure condition.

## Error Handling and Rollback

The maintenance activation and update scripts incorporate rollback functions intended to invoke the isolation restoration script following applicable failures.

The rollback process attempts to:

1. Detect an execution failure or interruption.
2. Invoke the maintenance cleanup procedure.
3. Remove temporary firewall exceptions.
4. Restore the isolated guest network profile.
5. Evaluate external route availability.
6. Request manual virtual switch restoration.

Rollback refers to network and firewall configuration recovery.

It does not reverse installed software updates or restore previous package versions.

Automatic cleanup may fail under conditions including unexpected power loss, forced process termination, firewall failures, or network configuration errors.

## Administrative Security Requirements

Before initiating maintenance:

- Confirm access to the virtual machine console.
- Review the current firewall configuration.
- Confirm the intended network profiles exist.
- Stop application services that do not require maintenance connectivity.
- Review the proposed update scope.
- Establish an appropriate recovery procedure.
- Confirm that required configuration files are protected.
- Ensure that another maintenance operation is not already running.

Administrative console access is important because network profile changes may interrupt remote desktop connectivity.

Application service shutdown remains a procedural requirement in the original implementation rather than an independently enforced script precondition.

## Post-Maintenance Validation

Following maintenance, the administrator should verify:

| Validation Requirement | Expected Result |
| --- | --- |
| Temporary Firewall Rules | No maintenance-specific exceptions remain. |
| Guest Firewall | Active with intended restrictive policies. |
| Network Profile | Intended isolated profile is active. |
| Virtual Switch | Intended isolated virtual switch is attached. |
| IPv4 Routing | No unintended external routing path is available. |
| IPv6 Configuration | Intended IPv6 restrictions remain effective. |
| Administrative Access | Authorized remote administration remains functional. |
| Application Services | Required services operate within intended security boundaries. |

The original scripts automate selected checks while leaving additional configuration inspection and virtualization validation to the administrator.

A route lookup to a single destination does not establish comprehensive network isolation.

Additional validation requirements are documented in:

[Security Testing and Validation](../../../docs/security-testing.md)

## Script and Configuration Protection

Privileged scripts and their operational configuration should be owned by the appropriate administrative account and protected against unauthorized modification.

Recommended Linux permission settings include:

| Resource | Recommended Ownership | Permissions |
| --- | --- | --- |
| Installed Maintenance Scripts | root:root | 700 |
| Operational Configuration File | root:root | 600 |
| Dedicated Configuration Directory | root:root | 700 |

These recommendations assume a dedicated root-managed installation.

Effective administrative access and parent directory permissions should also be reviewed.

## Known Limitations

Recognized limitations of the original implementation include:

- Manual Hyper-V virtual switch transitions.
- Manual application service shutdown.
- Broad outbound maintenance communication permissions.
- Incomplete DNS address validation.
- Incomplete cleanup following failed preconditions.
- Potential cleanup termination following command failures.
- Absence of automatic maintenance expiration.
- Absence of concurrent execution locking.
- Incomplete automated post-maintenance validation.
- No package version rollback mechanism.
- Incomplete unexpected restart recovery testing.

The sanitized public templates require independent validation before operational use.

## Future Improvements

Potential engineering improvements include:

- Stronger configuration and input validation.
- Automated application service state verification.
- Restricted maintenance destination policies.
- Concurrent execution protection.
- Automatic maintenance expiration.
- More resilient cleanup procedures.
- Automated post-maintenance security checks.
- Structured maintenance logging.
- Controlled recovery testing.
- Automated regression testing.

Proposed improvements should undergo security review and functional validation before deployment.

## Related Documentation

| Document | Description |
| --- | --- |
| [System Architecture](../../../docs/architecture.md) | Infrastructure design and trust boundaries. |
| [Network Security](../../../docs/network-security.md) | Virtual network isolation and firewall configuration. |
| [Secure Maintenance](../../../docs/secure-maintenance.md) | Maintenance architecture and security considerations. |
| [Operating System Hardening](../../../docs/os-hardening.md) | Operating system security controls. |
| [Security Testing and Validation](../../../docs/security-testing.md) | Validation procedures and residual security risks. |

## Engineering Rationale

Controlled maintenance automation was developed to balance restrictive network security requirements with the operational need to maintain system software.

The separation of maintenance activation, software updates, and isolation restoration establishes distinct administrative responsibilities.

This architecture provides a foundation for repeatable maintenance operations while acknowledging the limitations associated with temporary connectivity and manual infrastructure transitions.
