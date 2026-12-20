# Operating System Hardening

## Overview

Operation BRAINS implements multiple operating system
security controls to reduce the attack surface of its
Ubuntu Linux virtual machine.

The hardening strategy emphasizes least privilege,
mandatory access control, service sandboxing, restrictive
filesystem permissions, and controlled software maintenance.

These controls complement the underlying virtualization
and network security architecture.

## Engineering Objectives

- Reduce the operating system attack surface.
- Restrict unnecessary administrative privileges.
- Establish dedicated application execution identities.
- Limit unauthorized access to operating system resources.
- Reduce the potential impact of application compromise.
- Maintain controlled software update capabilities.
- Support reproducible security configurations.
- Establish a baseline for future security validation.

## User Accounts and Least Privilege

Dedicated execution identities separate administrative,
application, and future automation responsibilities.

A restricted automation account was established to
support future automation capabilities.

The account was configured without administrative
privileges and with interactive shell access disabled.

| Security Control | Purpose |
|---|---|
| Dedicated execution identities | Separate application and administrative responsibilities. |
| Restricted group memberships | Reduce unnecessary access to privileged resources. |
| Disabled interactive shell | Restrict interactive login capabilities. |
| Restricted administrative privileges | Reduce unauthorized privilege acquisition. |
| Filesystem ownership | Establish authorized resource access. |

The dedicated automation account is intended for future
automation capabilities.

Its creation does not establish that all currently
deployed applications execute under that identity.

## AppArmor and Mandatory Access Control

AppArmor provides Linux mandatory access control
through application-specific security profiles.

Unlike discretionary access control, which relies on
resource ownership and permissions, mandatory access
control applies centrally defined security policies.

The original deployment included 161 AppArmor profiles
operating in enforcement mode at the time of inspection.

### AppArmor Operating Modes

| Mode | Purpose |
|---|---|
| Enforce | Applies profile restrictions and denies prohibited operations. |
| Complain | Records policy violations without enforcing most profile restrictions. |
| Unconfined | Indicates that an applicable AppArmor confinement profile is not active. |

Inspect AppArmor status using:

```bash
sudo aa-status
```

The presence of enforced profiles does not establish
that every application is individually confined.

Application-specific confinement requires additional
inspection and runtime validation.

## Kernel Security Restrictions

The guest operating system retains restrictions on
unprivileged user namespace creation.

User namespaces provide process isolation capabilities
but may also introduce additional kernel attack surface.

Restricting their unnecessary use reduces selected
security risks associated with unprivileged access
to kernel functionality.

Where supported, inspect the relevant Ubuntu setting:

```bash
sysctl kernel.apparmor_restrict_unprivileged_userns
```

Kernel security settings must be evaluated alongside
application compatibility and operational requirements.

Restrictions should not be disabled solely to resolve
application compatibility issues without evaluating
the associated security implications.

## Software Updates and Patch Management

Operation BRAINS incorporates controlled software
maintenance procedures to address operating system
and application vulnerabilities.

The unattended-upgrades service was observed to be
enabled in the original deployment.

Normal network isolation prevents direct access to
external software repositories.

Consequently, software acquisition and updates require
authorized maintenance connectivity or offline transfer
procedures.

### Maintenance Security Principles

- Establish authorized maintenance periods.
- Stop dependent application services where appropriate.
- Temporarily permit required network connectivity.
- Acquire updates through approved sources.
- Review update results and restart requirements.
- Remove temporary firewall exceptions.
- Restore and validate normal network isolation.

An enabled update service does not establish that
all available security updates have been installed.

Patch status and update effectiveness require separate
verification.

## System Service Configuration

Operation BRAINS uses systemd to manage the local
Ollama inference service.

A custom service definition establishes execution
requirements, privilege restrictions, filesystem
protection, network access restrictions, and
service recovery behavior.

### Service Identity and Privilege Restrictions

| Directive | Security Purpose |
|---|---|
| User and Group | Executes the service under a dedicated non-root identity. |
| NoNewPrivileges=true | Restricts privilege acquisition during execution. |
| CapabilityBoundingSet= | Removes capabilities from the service bounding set. |
| UMask=0077 | Establishes restrictive default file creation permissions. |

These controls support application-level least privilege
and reduce unnecessary access to privileged operations.

### Filesystem Sandboxing

| Directive | Security Purpose |
|---|---|
| PrivateTmp=true | Provides private temporary directories. |
| ProtectSystem=strict | Makes most of the filesystem read-only to the service. |
| ProtectHome=true | Restricts access to user home directories. |
| ReadWritePaths | Defines an authorized exception to filesystem write restrictions. |

The dedicated service data directory remains available
for authorized model storage and application operations,
subject to normal filesystem permissions.

Filesystem sandboxing reduces unnecessary access to
operating system resources and limits the potential
impact of application compromise.

### Service-Level Network Restrictions

The Ollama service definition incorporates the
following systemd IP access restrictions:

```ini
IPAddressDeny=any
IPAddressAllow=localhost
```

These directives establish an intended default-deny
IP access policy with an exception for loopback
communication.

The inference API is also configured to listen on
the local loopback interface.

These restrictions complement the virtual network
isolation and guest firewall policies.

Service-level IP filtering is particularly relevant
during authorized maintenance periods when external
network connectivity may temporarily become available.

Effective enforcement depends on compatible systemd
and kernel functionality.

### Application Privacy and Resource Management

The service configuration incorporates the following
application environment settings:

| Environment Variable | Value | Purpose |
|---|---|---|
| OLLAMA_NO_CLOUD | 1 | Disables supported cloud features. |
| OLLAMA_NUM_PARALLEL | 1 | Restricts parallel inference requests. |
| OLLAMA_MAX_LOADED_MODELS | 1 | Restricts simultaneously loaded models. |

These settings support local inference, privacy,
and resource-conscious application operation.

They do not establish hard CPU or memory limits
or replace operating system network restrictions.

### Service Recovery

The Ollama service is configured to restart following
qualifying failure conditions.

Automatic restart supports service availability
but does not guarantee recovery from persistent
application or configuration failures.

### Service Configuration Assessment

Inspect the effective service configuration using:

```bash
systemctl show ollama \
    -p User \
    -p Group \
    -p NoNewPrivileges \
    -p CapabilityBoundingSet \
    -p PrivateTmp \
    -p ProtectSystem \
    -p ProtectHome \
    -p ReadWritePaths \
    -p UMask \
    -p IPAddressAllow \
    -p IPAddressDeny
```

Perform a configuration-based security assessment:

```bash
sudo systemd-analyze security ollama.service
```

Configuration assessment does not replace runtime
security testing or vulnerability assessment.

The sanitized service configuration and deployment
documentation are available below:

- [Ollama Service Configuration](../configs/ollama/ollama.service)
- [Ollama Configuration Guide](../configs/ollama/README.md)

## File and Directory Permissions

Restrictive filesystem permissions support protection
of infrastructure configurations, administrative
utilities, application data, and authentication material.

| Resource | Security Requirement |
|---|---|
| Administrative scripts | Restricted ownership and execution permissions. |
| Maintenance configuration | Restricted administrative access. |
| Service definitions | Restricted modification permissions. |
| Application data | Access limited to authorized identities. |
| Private environment files | Restricted read and write permissions. |
| Authentication material | Protected from unauthorized disclosure. |
| Docker socket | Restricted administrative access. |

The original maintenance scripts were observed to
have root ownership and restrictive execution
permissions.

Docker socket access is restricted, and the n8n
container configuration does not mount the socket.

A comprehensive filesystem permission audit has
not yet been completed.

## Defense in Depth

Operating system hardening forms one layer of the
broader infrastructure security architecture.

```text
Virtualization Isolation
          |
Network Segmentation
          |
Guest Firewall
          |
Operating System Security
          |
          +-- Account Restrictions
          +-- Filesystem Permissions
          +-- AppArmor
          +-- Kernel Restrictions
          |
Application Security
          |
          +-- systemd Sandboxing
          +-- Capability Restrictions
          +-- Service-Level IP Filtering
          +-- Container Security
```

Each mechanism addresses different security risks.

The combined architecture is intended to reduce
the potential impact of individual control failures
or application compromise.

## Hardening Testing and Validation

| Test Objective | Validation Status |
|---|---|
| Restricted automation account privileges | Verified through configuration inspection. |
| Disabled interactive login | Verified through configuration inspection. |
| AppArmor enforcement | Observed during inspection. |
| Unprivileged user namespace restrictions | Observed during inspection. |
| Unattended-upgrades configuration | Observed as enabled. |
| Ollama service hardening directives | Recovered from the original service definition. |
| Local inference functionality | Functionally demonstrated. |
| Effective service privilege restrictions | Runtime testing pending. |
| Filesystem sandbox enforcement | Runtime testing pending. |
| Service-level IP filtering | Runtime testing pending. |
| Application-specific AppArmor confinement | Further validation required. |
| Comprehensive filesystem permission audit | Pending. |
| Service failure recovery | Pending. |

Configuration inspection establishes which security
controls are defined but does not independently
establish their operating effectiveness.

Potentially disruptive validation activities should
be performed within an authorized test environment.

## Known Limitations

- Operating system hardening does not eliminate all
  software vulnerabilities.
- AppArmor enforcement is application-profile dependent.
- Service sandboxing does not provide complete isolation.
- Service-level IP filtering requires compatible kernel
  and systemd functionality.
- Restrictive default file permissions do not automatically
  correct existing file permissions.
- Enabled update mechanisms do not guarantee current
  patch status.
- Comprehensive privilege and filesystem auditing
  remains outstanding.
- Runtime enforcement of the recovered service hardening
  directives requires further testing.
- Automated configuration drift detection is not implemented.

## Future Improvements

- Application-specific AppArmor profile development.
- Automated operating system security auditing.
- Filesystem permission auditing.
- Service sandbox enforcement testing.
- Additional service resource restrictions.
- Automated patch status reporting.
- Configuration drift detection.
- Centralized security event monitoring.
- Automated security regression testing.
- Enhanced backup and recovery procedures.

## Related Documentation

- [System Architecture](architecture.md)
- [Network Security](network-security.md)
- [Secure Maintenance](secure-maintenance.md)
- [Local AI Infrastructure](local-ai-infrastructure.md)
- [Container Security](container-security.md)
- [Security Testing and Validation](security-testing.md)
- [Infrastructure Deployment Guide](deployment-guide.md)
- [Infrastructure Configurations](../configs/README.md)
