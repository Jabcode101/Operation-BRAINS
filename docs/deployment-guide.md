# Infrastructure Deployment Guide

## Overview

This document provides a structured deployment guide
for Operation BRAINS, a security-focused, self-hosted
AI infrastructure and automation platform.

The deployment combines virtualization, network
segmentation, operating system hardening, controlled
maintenance, offline file transfers, local AI inference,
and containerized workflow automation.

## Deployment Objectives

- Establish an isolated virtual computing environment.
- Implement restrictive network security policies.
- Apply operating system and application hardening.
- Enable authorized remote administration.
- Support controlled software maintenance.
- Enable offline software and model transfers.
- Deploy local AI inference capabilities.
- Establish containerized workflow automation.
- Validate infrastructure security and functionality.
- Support reproducible infrastructure deployments.

## Deployment Scope

The deployment includes the following components:

- Windows host operating system.
- Hyper-V virtualization platform.
- Ubuntu Linux virtual machine.
- Isolated and maintenance virtual networks.
- NetworkManager network profiles.
- UFW firewall policies.
- Secure remote administration.
- Custom maintenance automation utilities.
- Offline file transfer utilities.
- Ollama inference service.
- Quantized local language model.
- Docker Engine and Docker Compose.
- n8n workflow automation platform.
- Local REST API integration.

## Deployment Principles

The infrastructure follows several security engineering
principles:

- Least privilege.
- Defense in depth.
- Network segmentation.
- Secure configuration management.
- Controlled administrative access.
- Data minimization.
- Resource efficiency.
- Deterministic security validation.

## Deployment Sequence

Each infrastructure layer should be configured and
validated before introducing dependent components.

The deployment begins with virtualization and network
security, followed by operating system hardening,
administrative utilities, application services, and
workflow integration.

Security validation should occur throughout deployment
rather than exclusively after implementation.

## Implementation Status

This guide is based on the original Operation BRAINS
infrastructure deployment.

The original environment demonstrated successful
network isolation, controlled maintenance, offline
file transfers, local AI inference, and workflow
automation integration.

Published configurations and enhanced automation
utilities require independent validation.

## Deployment Prerequisites

### Host Requirements

- Windows operating system with Hyper-V support.
- Hardware virtualization enabled.
- Administrative access to the host.
- Sufficient CPU, memory, and storage resources.
- Host-based firewall protection.
- Authorized software acquisition capabilities.

### Virtual Machine Resource Allocation

The original deployment used the following resources:

| Resource | Allocation |
|---|---|
| Virtual CPUs | 4 |
| Available Guest Memory | Approximately 7.3 GiB |
| Guest Filesystem Capacity | Approximately 97 GB |
| Swap Space | 4 GiB |
| Inference Processing | CPU-based |

These values represent the original deployment
environment rather than universal minimum requirements.

Resource requirements may increase depending on model
size, context length, workflow complexity, and
concurrent application usage.

### Required Technologies

| Technology | Purpose |
|---|---|
| Hyper-V | Virtualization and network segmentation. |
| Ubuntu Linux | Guest operating system. |
| NetworkManager | Network profile management. |
| UFW | Guest firewall management. |
| AppArmor | Mandatory access control. |
| systemd | Service management and sandboxing. |
| OpenSSL | Certificate generation and management. |
| Bash | Linux infrastructure automation. |
| Python 3 | Configuration and network validation. |
| PowerShell | Windows administration and offline transfers. |
| C# | Buffered ISO image stream processing. |
| Ollama | Local AI inference. |
| Docker Engine | Container execution. |
| Docker Compose | Container deployment management. |
| n8n | Workflow automation and orchestration. |

Software should be acquired through authorized sources
and verified before installation.

## Hyper-V Configuration

### Phase 1: Prepare the Host

1. Confirm hardware virtualization support.
2. Enable the Hyper-V Windows feature.
3. Restart the host if required.
4. Confirm that Hyper-V Manager is available.
5. Review host firewall configuration.
6. Verify sufficient host resource availability.

### Phase 2: Configure Virtual Networks

Operation BRAINS uses two distinct virtual networking
environments.

| Virtual Switch | Type | Purpose |
|---|---|---|
| Dedicated Isolated Switch | Internal | Normal isolated operation and authorized host-to-guest administration. |
| Hyper-V Default Switch | System-managed | Temporary network connectivity during authorized maintenance. |

Create a dedicated internal virtual switch using
Hyper-V Virtual Switch Manager.

The Hyper-V Default Switch is managed automatically
by supported Windows client installations and does
not require creation of a second custom switch.

The dedicated internal switch must not be configured
with unauthorized network bridging, Internet Connection
Sharing, or NAT forwarding.

### Phase 3: Create the Virtual Machine

1. Create a dedicated Ubuntu virtual machine.
2. Allocate the approved virtual CPU resources.
3. Allocate sufficient guest memory.
4. Create a dedicated virtual hard disk.
5. Attach the approved Ubuntu installation media.
6. Connect the virtual network adapter to the
   appropriate network for the installation phase.
7. Install the guest operating system.
8. Remove installation media after completion.
9. Establish the isolated network configuration
   before deploying application services.

Any temporary installation connectivity must be
removed when no longer required.

### Phase 4: Configure Virtual Network Adapter Security

Review and configure the following security controls:

| Control | Intended Configuration |
|---|---|
| MAC Address Spoofing | Disabled |
| DHCP Guard | Enabled |
| Router Guard | Enabled |
| Normal Network Attachment | Dedicated internal switch |

These controls reduce selected virtual network risks
but do not independently prevent every unauthorized
network communication scenario.

### Phase 5: Review Integration Services

Review Hyper-V integration services and retain only
those required for authorized administration and
guest operation.

Evaluate unnecessary host-to-guest data exchange
mechanisms and disable them where appropriate.

Virtual machine console access must remain available
for authorized recovery and troubleshooting.

## Virtualization Validation

Before proceeding to guest network configuration,
confirm the following:

- Hyper-V is operational.
- The Ubuntu virtual machine starts successfully.
- Virtual resource allocations match the deployment plan.
- The dedicated internal switch exists.
- The maintenance switch is available.
- The virtual network adapter security settings are
  configured as intended.
- Authorized console access is available.
- Unnecessary virtual network connections are absent.

Configuration inspection must be supplemented by
functional and security testing during subsequent
deployment phases.

## Supporting Documentation

- [System Architecture](architecture.md)
- [Network Security](network-security.md)
- [Security Testing and Validation](security-testing.md)

This guide is intended for authorized laboratory
deployments and does not represent a fully audited
production deployment standard.

## Network Configuration

Operation BRAINS uses two distinct network profiles
to separate normal isolated operation from authorized
maintenance activities.

### Phase 1: Configure the Host Network Interface

1. Identify the virtual network adapter associated
   with the dedicated internal Hyper-V switch.
2. Assign an approved static IPv4 address.
3. Configure the appropriate subnet prefix.
4. Avoid configuring an unnecessary default gateway
   on the isolated virtual network adapter.
5. Review host firewall restrictions.
6. Confirm that unauthorized network forwarding,
   bridging, and Internet Connection Sharing are absent.

### Phase 2: Configure Guest Network Profiles

Use NetworkManager to establish two separate
network profiles.

| Setting | Isolated Profile | Maintenance Profile |
|---|---|---|
| IPv4 Configuration | Static | DHCP |
| Default Gateway | None | Dynamically assigned |
| DNS Configuration | No external DNS required | Dynamically assigned |
| IPv6 | Disabled | Disabled |
| Automatic Connection | Enabled | Disabled |
| Virtual Switch | Dedicated internal switch | Hyper-V Default Switch |
| Operational Purpose | Normal operation | Authorized maintenance |

The maintenance profile must not automatically
activate during normal isolated operation.

### Phase 3: Establish the Guest Firewall Baseline

Use UFW to establish restrictive default policies.

```bash
sudo ufw default deny incoming
sudo ufw default deny outgoing
```

Configure the following additional restrictions
before enabling the firewall:

- Permit inbound RDP communication only from the
  authorized host address.
- Restrict outbound communication to designated
  private IPv4 network ranges.
- Avoid unnecessary inbound service exceptions.
- Avoid permanent external connectivity exceptions.
- Enable firewall logging.

Ensure authorized virtual machine console access
is available before applying firewall changes.

Enable the firewall:

```bash
sudo ufw logging on
sudo ufw enable
```

Review the resulting configuration:

```bash
sudo ufw status verbose
sudo ufw status numbered
```

### Phase 4: Restrict Network Forwarding

Review the guest operating system forwarding settings:

```bash
sysctl net.ipv4.ip_forward
sysctl net.ipv6.conf.all.forwarding
```

Both forwarding settings should be disabled for
the intended infrastructure architecture.

Persist the approved configuration using the
operating system's sysctl configuration mechanisms.

### Phase 5: Establish Normal Isolated Operation

1. Connect the guest virtual network adapter to
   the dedicated internal Hyper-V switch.
2. Activate the isolated NetworkManager profile.
3. Verify the approved static IPv4 configuration.
4. Confirm that no external default gateway exists.
5. Confirm that the restrictive firewall is active.
6. Verify authorized host-to-guest communication.
7. Confirm that unintended external connectivity
   is unavailable.

### Phase 6: Validate Network Configuration

Inspect the active network profiles:

```bash
nmcli connection show --active
```

Inspect interface configuration:

```bash
ip -brief address
```

Inspect IPv4 and IPv6 routing:

```bash
ip -4 route
ip -6 route
```

Inspect listening network services:

```bash
sudo ss -lntup
```

Review the firewall configuration:

```bash
sudo ufw status verbose
```

Perform authorized positive and negative connectivity
tests to evaluate the intended network restrictions.

## Network Security Acceptance Criteria

| Validation Requirement | Expected Result |
|---|---|
| Isolated profile | Active during normal operation. |
| Maintenance profile | Inactive during normal operation. |
| Guest IPv4 configuration | Approved static configuration. |
| External default gateway | Absent during normal operation. |
| Firewall default policies | Deny incoming and outgoing traffic. |
| Authorized remote administration | Available after RDP configuration. |
| Unauthorized inbound access | Blocked. |
| Unauthorized external connectivity | Blocked. |
| IPv4 and IPv6 forwarding | Disabled. |
| Unnecessary listening services | Absent or appropriately restricted. |

Unexpected results must be investigated before
proceeding with application deployment.

Network isolation must be evaluated across the
hypervisor, host operating system, guest operating
system, and application layers.

## Supporting Documentation

- [Network Security](network-security.md)
- [System Architecture](architecture.md)
- [Secure Maintenance](secure-maintenance.md)
- [Security Testing and Validation](security-testing.md)

## Operating System Hardening

Operating system hardening establishes a restrictive
security baseline before application services are deployed.

### Phase 1: User Accounts and Least Privilege

1. Establish an authorized administrative account.
2. Review existing user accounts and group memberships.
3. Create dedicated service identities where required.
4. Restrict unnecessary administrative privileges.
5. Disable interactive login for accounts that do not
   require shell access.
6. Review account ownership and filesystem permissions.

Dedicated automation accounts must not receive
administrative privileges without an established
operational requirement.

### Phase 2: Mandatory Access Control

Inspect the AppArmor configuration:

```bash
sudo aa-status
```

Confirm that AppArmor is enabled and applicable
security profiles are operating in enforcement mode.

The presence of enforced profiles does not establish
that every deployed application is confined.

Application-specific confinement must be evaluated
separately.

### Phase 3: Kernel Security Restrictions

Review the Ubuntu kernel security configuration,
including restrictions on unprivileged user namespaces.

Where supported, inspect the relevant setting:

```bash
sysctl kernel.apparmor_restrict_unprivileged_userns
```

Preserve approved security restrictions unless an
authorized application requirement justifies a change.

Evaluate compatibility and security implications before
modifying kernel-level protections.

### Phase 4: Software Update Configuration

Inspect the unattended-upgrades service:

```bash
systemctl is-enabled unattended-upgrades
systemctl status unattended-upgrades --no-pager
```

Configure security update mechanisms according to
the approved maintenance policy.

Normal network isolation prevents direct access to
external package repositories.

Software updates must therefore be coordinated through
authorized maintenance or offline acquisition procedures.

### Phase 5: Service and Filesystem Review

Inspect active services:

```bash
systemctl list-units --type=service --state=running
```

Inspect enabled service definitions:

```bash
systemctl list-unit-files --type=service --state=enabled
```

Review the operational requirements of each service.

Disable unnecessary services only after evaluating
their dependencies and potential operational impact.

Review ownership and permissions for:

- Administrative scripts.
- Infrastructure configuration files.
- Application data directories.
- Service executables.
- Sensitive authentication material.
- Private environment configuration files.

Apply restrictive permissions appropriate to each
resource and its authorized execution identity.

### Phase 6: Operating System Validation

| Validation Requirement | Expected Result |
|---|---|
| Administrative privileges | Restricted to authorized accounts. |
| Dedicated automation identities | Restricted privileges and login capabilities. |
| AppArmor | Enabled with applicable enforced profiles. |
| Kernel security restrictions | Configured according to the approved baseline. |
| Software update mechanisms | Available through controlled maintenance. |
| Unnecessary services | Disabled where operationally appropriate. |
| Sensitive file permissions | Restricted to authorized identities. |

Resolve unexpected findings before introducing
dependent application services.

## Secure Remote Administration

Operation BRAINS supports remote administration
through the dedicated internal virtual network.

Remote Desktop Protocol provides authorized graphical
access to the Linux guest without requiring external
network connectivity.

### Phase 1: Configure Remote Desktop

1. Confirm that the guest desktop environment supports
   the intended remote desktop implementation.
2. Enable the required remote desktop functionality.
3. Configure authorized authentication credentials.
4. Review the remote desktop listening configuration.
5. Restrict unnecessary remote access features.

The original deployment used GNOME Remote Desktop.

Remote desktop configuration procedures may vary
depending on the Ubuntu and GNOME versions.

### Phase 2: Configure Transport Security

Generate or acquire an approved TLS certificate
for the remote desktop service.

The original deployment used a locally generated
self-signed certificate.

Certificate configuration should account for:

- Appropriate certificate identity information.
- Subject Alternative Name configuration.
- Restrictive private key permissions.
- Certificate expiration.
- Authorized client trust verification.
- Secure certificate replacement procedures.

A self-signed certificate does not independently
establish trusted server identity.

The authorized client must verify the expected
certificate through a trusted mechanism.

### Phase 3: Restrict Network Access

Configure the guest firewall to permit remote desktop
communication only from the authorized host address.

Review the host-based firewall configuration to
support the intended administrative connection.

Do not expose the remote desktop service through
unauthorized external networks or public interfaces.

### Phase 4: Review Remote Session Capabilities

Evaluate the operational requirements for:

- Clipboard synchronization.
- Drive redirection.
- Printer redirection.
- Audio redirection.
- Peripheral device redirection.
- File sharing.

Disable unnecessary capabilities where supported.

Retained capabilities must be evaluated as potential
host-to-guest data transfer channels.

### Phase 5: Validate Remote Administration

Establish an authorized remote desktop session from
the Windows host.

Confirm that the session operates through the
dedicated internal virtual network.

Perform authorized negative access tests from
unapproved network locations.

Retain Hyper-V console access as an independent
administrative recovery mechanism.

## Remote Administration Acceptance Criteria

| Validation Requirement | Expected Result |
|---|---|
| Authorized host connection | Successful. |
| Unauthorized network access | Blocked. |
| Authentication | Required for remote access. |
| TLS configuration | Configured and independently verified. |
| Certificate trust | Verified by the authorized client. |
| Unnecessary device redirection | Disabled where supported. |
| Clipboard access | Restricted according to operational requirements. |
| Hyper-V console access | Available for recovery. |
| External remote desktop exposure | Absent. |

Configuration inspection and successful authentication
do not independently establish comprehensive remote
access security.

## Supporting Documentation

- [Operating System Hardening](os-hardening.md)
- [Network Security](network-security.md)
- [System Architecture](architecture.md)
- [Security Testing and Validation](security-testing.md)

## Maintenance Automation

Operation BRAINS uses an operator-controlled maintenance
process to temporarily enable network connectivity while
preserving a restrictive normal operating baseline.

### Phase 1: Prepare Maintenance Dependencies

Confirm the availability of the following technologies:

- Bash.
- Python 3.
- NetworkManager.
- UFW.
- APT.
- Snap, where applicable.
- Authorized Hyper-V administrative access.

Verify that both isolated and maintenance network
profiles are configured before installing the utilities.

### Phase 2: Prepare Maintenance Configuration

Review the maintenance configuration template:

- [Maintenance Configuration Template](../scripts/bash/maintenance/maintenance.conf.example)

Populate the deployment-specific values, including:

- Authorized network interface.
- Isolated and maintenance network profiles.
- Virtual switch identifiers.
- Restricted network ranges.
- Approved maintenance service ports.
- External route validation destination.

Store the populated configuration outside the public
repository with restrictive ownership and permissions.

### Phase 3: Install Maintenance Utilities

Review and validate the following scripts:

| Utility | Responsibility |
|---|---|
| maintenance-on.sh | Activates temporary maintenance connectivity. |
| maintenance-update.sh | Performs authorized software updates. |
| maintenance-off.sh | Removes temporary firewall rules and restores isolation. |

Follow the dedicated installation documentation:

- [Maintenance Installation Guide](../scripts/bash/maintenance/INSTALL.md)

The published scripts are enhanced adaptations of the
original utilities and require independent testing
before replacing an existing implementation.

### Phase 4: Perform Authorized Maintenance

The intended maintenance lifecycle consists of:

1. Stop dependent workflows and application services.
2. Confirm the restrictive firewall baseline.
3. Connect the virtual network adapter to the
   authorized maintenance switch.
4. Activate the maintenance network profile and
   temporary firewall exceptions.
5. Verify the intended maintenance connectivity.
6. Perform authorized software updates.
7. Remove temporary firewall exceptions.
8. Restore the isolated network profile.
9. Reconnect the dedicated internal virtual switch.
10. Validate network isolation.
11. Restart authorized application services.

Maintenance connectivity must remain temporary
and limited to the authorized operational requirement.

### Phase 5: Validate Isolation Restoration

Following maintenance, confirm that:

- Temporary firewall rules have been removed.
- The isolated network profile is active.
- The maintenance network profile is inactive.
- The dedicated internal switch is connected.
- The restrictive firewall baseline remains intact.
- No unauthorized external default route exists.
- External connectivity is unavailable.
- Authorized administrative access remains functional.

Application services should not resume normal operation
until isolation restoration has been verified.

### Maintenance Security Limitations

The maintenance utilities reduce repetitive administrative
tasks and support consistent network restoration.

They do not independently guarantee recovery from abrupt
process termination, host failure, or every unexpected
network configuration change.

Manual hypervisor coordination remains necessary.

Temporary web connectivity is not restricted exclusively
to approved software repositories.

## Secure Offline File Transfer

Offline file transfer allows authorized software, model
files, and infrastructure resources to enter the isolated
virtual machine without enabling direct external guest
network connectivity.

### Phase 1: Acquire Authorized Files

Acquire required files through the Windows host using
approved software distribution sources.

Review the following information where available:

- Publisher identity.
- Software version.
- Digital signatures.
- Published cryptographic hashes.
- Software dependencies.
- Known security vulnerabilities.
- Applicable licensing requirements.

Only authorized files should enter the transfer process.

### Phase 2: Verify File Integrity

Use SHA-256 to compare acquired files against independently
trusted reference hashes where available.

The Windows-side verification utility is available here:

- [PowerShell File Integrity Utility](../scripts/powershell/offline-transfer/Test-FileIntegrity.ps1)

A matching hash establishes consistency with the expected
file contents but does not independently establish
publisher authenticity or file safety.

### Phase 3: Prepare the Transfer Image

Place approved files within a dedicated staging directory.

Review the directory contents before generating the
transfer image.

The ISO generation utility uses PowerShell, Windows
IMAPI2FS, and a C# stream processing helper.

- [ISO Generation Utility](../scripts/powershell/offline-transfer/New-TransferISO.ps1)
- [C# Stream Writer](../scripts/csharp/offline-transfer/BrainsIsoWriter.cs)

Generate the transfer image and record its SHA-256 hash.

### Phase 4: Attach Virtual Transfer Media

1. Open the virtual machine settings in Hyper-V.
2. Identify the authorized virtual DVD drive.
3. Attach the generated ISO image.
4. Confirm that the guest operating system recognizes
   the virtual media.

The transfer process does not require external guest
network connectivity.

### Phase 5: Verify Guest-Side Files

Mount the transfer media using restrictive mount options
where supported.

Recommended restrictions include:

- Read-only access.
- Prevention of direct executable launch.
- Disabled set-user-ID and set-group-ID behavior.
- Disabled device file interpretation.

Verify transferred files against their approved reference
hashes using the Linux integrity verification utility:

- [Bash File Integrity Utility](../scripts/bash/offline-transfer/verify-file-integrity.sh)

Reject files that fail integrity verification.

Restrictive mount options do not independently prevent
every form of malicious file execution or interpretation.

### Phase 6: Complete the Transfer

1. Copy approved files to their authorized destination.
2. Verify file integrity after copying.
3. Apply appropriate ownership and permissions.
4. Unmount the transfer media.
5. Detach the ISO image from the virtual machine.
6. Retain or remove temporary transfer artifacts
   according to the approved retention policy.

## Maintenance and Transfer Acceptance Criteria

| Validation Requirement | Expected Result |
|---|---|
| Maintenance configuration | Restricted and deployment-specific. |
| Maintenance activation | Available only through authorized procedures. |
| Software updates | Completed through controlled maintenance. |
| Temporary firewall rules | Removed after maintenance. |
| Network isolation | Restored and verified. |
| File acquisition | Performed through authorized sources. |
| File integrity | Verified against trusted reference hashes where available. |
| Transfer media | Attached only when required. |
| Guest-side verification | Completed before authorized file use. |
| External guest connectivity during transfer | Not required. |

Unexpected validation results must be investigated
before proceeding with dependent application deployments.

## Supporting Documentation

- [Secure Maintenance](secure-maintenance.md)
- [Secure Offline File Transfer](offline-file-transfer.md)
- [Maintenance Automation Utilities](../scripts/bash/maintenance/README.md)
- [Offline Transfer Utilities](../scripts/powershell/offline-transfer/README.md)
- [Security Testing and Validation](security-testing.md)

## Ollama Deployment

Ollama provides local AI inference capabilities without
requiring paid external inference APIs.

### Phase 1: Acquire Application Components

Acquire the approved Ollama application and required
model files through authorized distribution sources.

Transfer the required components into the isolated
virtual machine using the documented offline file
transfer procedure.

Verify file integrity before installation.

### Phase 2: Prepare the Service Environment

1. Establish a dedicated non-root service identity.
2. Create the authorized application directories.
3. Install the approved Ollama executable.
4. Configure dedicated model storage.
5. Apply appropriate ownership and permissions.
6. Restrict unauthorized access to application data.

### Phase 3: Configure the systemd Service

Review and prepare the hardened service configuration:

- [Ollama Service Configuration](../configs/ollama/ollama.service)

The service configuration incorporates:

- Dedicated non-root execution.
- Privilege acquisition restrictions.
- Linux capability restrictions.
- Filesystem sandboxing.
- Restrictive default file permissions.
- Service-level IP access restrictions.
- Loopback API binding.
- Inference concurrency restrictions.
- Controlled service recovery.

Replace deployment-specific placeholders before
installing the service definition.

Follow the detailed deployment procedure:

- [Ollama Configuration Guide](../configs/ollama/README.md)

### Phase 4: Prepare the Local Language Model

The original deployment used the following model:

| Attribute | Configuration |
|---|---|
| Model | Qwen3-4B |
| Parameters | Approximately 4 billion |
| Model Format | GGUF |
| Quantization | Q4_K_M |
| Inference Processing | CPU-based |
| Maximum Loaded Models | 1 |
| Parallel Inference Requests | 1 |

Import the approved model into Ollama using the
appropriate local model registration procedure.

Review context window requirements and configure
inference parameters according to available resources.

### Phase 5: Validate Local Inference

Inspect service availability:

```bash
systemctl is-active ollama
```

Inspect registered models:

```bash
ollama list
```

Review active model information during inference:

```bash
ollama ps
```

Perform an authorized local inference request.

Confirm that:

- The intended model is available.
- Inference completes successfully.
- The API listens on the approved loopback interface.
- The service operates under its intended identity.
- No external inference API is required.
- Resource consumption remains operationally acceptable.

Comprehensive sandbox enforcement and performance
testing remain separate validation activities.

## Docker Deployment

Docker provides the container execution environment
for the workflow automation platform.

### Phase 1: Acquire Docker Components

Acquire approved versions of Docker Engine,
Docker Compose, and their required dependencies.

Install the components through authorized maintenance
or offline software acquisition procedures.

Review installation compatibility with the guest
operating system.

### Phase 2: Configure Docker Daemon Security

Review the hardened Docker daemon configuration:

- [Docker Daemon Configuration](../configs/docker/daemon.json)

The configuration incorporates the following settings:

| Setting | Intended Configuration |
|---|---|
| Docker-managed IPv4 firewall rules | Disabled |
| Docker-managed IPv6 firewall rules | Disabled |
| IP forwarding | Disabled |
| IP masquerading | Disabled |
| Default bridge | Disabled |
| No-new-privileges | Enabled |
| Logging driver | Local |

These settings support the specific Operation BRAINS
network architecture.

Disabling Docker-managed firewall rules requires
careful coordination with the guest firewall and
container networking configuration.

These settings are not universal Docker hardening
recommendations.

Follow the detailed deployment procedure:

- [Docker Configuration Guide](../configs/docker/README.md)

### Phase 3: Review Administrative Access

Inspect Docker socket ownership and permissions.

Restrict Docker administrative access to authorized
identities.

Access to the rootful Docker daemon can provide
extensive control over the guest operating system.

Do not expose the Docker management interface
through unauthorized network endpoints.

### Phase 4: Validate Docker Configuration

Inspect Docker service availability:

```bash
systemctl is-active docker
```

Inspect the container engine configuration:

```bash
sudo docker info
```

Inspect available container networks:

```bash
sudo docker network ls
```

Review guest firewall policies:

```bash
sudo ufw status verbose
```

Confirm that the intended Docker configuration
does not introduce unauthorized network exposure
or invalidate the guest firewall baseline.

## n8n Deployment

n8n provides the workflow orchestration layer for
local automation and AI integration.

### Phase 1: Acquire the Container Image

Acquire the approved n8n container image through
an authorized software acquisition process.

Verify the intended image digest and transfer the
image into the isolated environment where required.

Image digest pinning supports reproducibility and
content integrity but does not independently establish
publisher authenticity or image safety.

### Phase 2: Prepare Deployment Configuration

Review the following configuration files:

- [n8n Compose Configuration](../configs/n8n/compose.yaml)
- [Environment Configuration Template](../configs/n8n/.env.example)

Populate the required deployment-specific values
within a private environment configuration file.

Restrict access to the populated configuration
and exclude it from public version control.

### Phase 3: Review Container Security Controls

| Security Control | Intended Configuration |
|---|---|
| Container image | Digest-pinned |
| Network mode | Host |
| Application binding | Loopback |
| Execution identity | Non-root |
| Linux capabilities | All dropped |
| No-new-privileges | Enabled |
| CPU limit | 2 CPU equivalents |
| Memory limit | 1 GiB |
| Restart policy | Disabled |
| Persistent storage | Named Docker volume |
| Selected application telemetry | Disabled |

Host networking allows n8n to communicate with
Ollama through the Linux guest's loopback interface.

This design reduces container-level network separation
and relies on complementary application, operating
system, and virtualization security controls.

### Phase 4: Deploy the Container

Follow the detailed deployment procedure:

- [n8n Configuration Guide](../configs/n8n/README.md)

Validate the prepared Compose configuration:

```bash
sudo docker compose --env-file .env config --quiet
```

Confirm that the approved image is available locally.

Start the application without permitting automatic
image downloads:

```bash
sudo docker compose --env-file .env up -d --pull never
```

### Phase 5: Validate Application Availability

Inspect container status:

```bash
sudo docker compose --env-file .env ps
```

Inspect application logs:

```bash
sudo docker compose --env-file .env logs --tail 50 n8n
```

Access the approved local application endpoint
through a browser running inside the Linux guest.

Complete authorized application account configuration
before creating operational workflows.

### Phase 6: Review Persistent Storage

Confirm that the intended application volume
is available and appropriately configured.

Review requirements for:

- Workflow definitions.
- Application settings.
- Execution history.
- Stored credentials.
- Credential encryption material.
- Backup and recovery.
- Data retention.

Persistent container storage does not replace
independent backup and recovery procedures.

## Application Deployment Acceptance Criteria

| Validation Requirement | Expected Result |
|---|---|
| Ollama service | Operational. |
| Local language model | Available for inference. |
| Ollama network binding | Restricted to loopback. |
| Ollama service privileges | Restricted according to the service configuration. |
| Docker Engine | Operational when intentionally started. |
| Docker network configuration | Consistent with the approved architecture. |
| Guest firewall | Active with the intended restrictive policies. |
| n8n container | Operational when intentionally started. |
| n8n network binding | Restricted to loopback. |
| Container privileges | Restricted according to the Compose configuration. |
| Container resource limits | Configured according to the deployment plan. |
| Persistent application storage | Available. |
| Unauthorized external connectivity | Blocked during normal operation. |

Configuration inspection must be supplemented by
runtime security and functional testing.

Resolve unexpected findings before proceeding
with application integration.

## Supporting Documentation

- [Local AI Infrastructure](local-ai-infrastructure.md)
- [Container Security](container-security.md)
- [Infrastructure Configurations](../configs/README.md)
- [Ollama Configuration Guide](../configs/ollama/README.md)
- [Docker Configuration Guide](../configs/docker/README.md)
- [n8n Configuration Guide](../configs/n8n/README.md)
- [Security Testing and Validation](security-testing.md)

## Application Integration

The final application integration phase establishes
communication between the workflow automation platform
and the local AI inference service.

### Phase 1: Verify Application Dependencies

Confirm that:

- The isolated network profile is active.
- The restrictive guest firewall is operational.
- Ollama is running.
- The approved language model is available.
- Docker Engine is operational.
- The n8n container is running.
- Both application endpoints are restricted to loopback.

### Phase 2: Validate Local API Communication

The Ollama inference service provides local REST API
endpoints for model discovery and inference.

| Method | API Path | Purpose |
|---|---|---|
| GET | /api/tags | Retrieve available models. |
| POST | /api/generate | Submit an inference request. |

Configure the workflow automation platform to communicate
with the approved local inference endpoint.

No external inference API or paid API credentials
are required for this integration.

### Phase 3: Create a Validation Workflow

Create a generic, manually triggered validation workflow.

```text
Manual Trigger
      |
      v
HTTP Request
      |
      v
Local Ollama Inference
      |
      v
JSON Response
      |
      v
Operator Review
```

Submit a generic inference request and inspect
the returned response.

Confirm that the workflow executes successfully
without requiring external network connectivity.

### Phase 4: Establish Automation Security Requirements

Before expanding automation capabilities, evaluate:

- Input validation.
- Structured output validation.
- Prompt injection risks.
- Sensitive information handling.
- Workflow execution permissions.
- Credential management.
- Resource consumption.
- Error handling and execution timeouts.
- Human approval requirements.
- Security event logging.

AI-generated output must not independently authorize
privileged infrastructure operations.

Deterministic validation and independent authorization
mechanisms should govern security-sensitive actions.

## Post-Deployment Validation

Post-deployment validation evaluates whether the
infrastructure operates according to its intended
functional and security requirements.

### Infrastructure Validation

| Component | Acceptance Criteria |
|---|---|
| Hyper-V | Intended virtual machine and network configuration. |
| Guest operating system | Operational with approved security baseline. |
| NetworkManager | Correct isolated network profile active. |
| UFW | Restrictive firewall policies active. |
| Network forwarding | Disabled according to the architecture. |
| Remote administration | Authorized host access available. |
| AppArmor | Applicable security profiles enforced. |
| Maintenance utilities | Controlled activation and isolation restoration. |
| Offline transfer | Authorized transfer and integrity verification. |

### Application Validation

| Component | Acceptance Criteria |
|---|---|
| Ollama | Local inference operational. |
| Model | Approved model available. |
| Service identity | Dedicated non-root execution. |
| Service sandboxing | Intended restrictions effectively enforced. |
| Docker | Approved daemon configuration active. |
| n8n | Local application access available. |
| Container privileges | Intended privilege restrictions enforced. |
| Resource management | Configured limits effectively enforced. |
| Persistent storage | Application state retained. |
| API integration | Successful local inference workflow. |

### Negative Security Testing

Authorized negative testing should evaluate:

- Unauthorized inbound network access.
- Unauthorized external connectivity.
- Unintended application network exposure.
- Unauthorized filesystem access.
- Unnecessary privilege acquisition.
- Invalid configuration handling.
- Failed maintenance restoration.
- File integrity verification failures.
- Invalid workflow inputs.
- Unexpected AI-generated outputs.
- Resource exhaustion conditions.

Perform potentially disruptive tests within a dedicated
test environment rather than an operational deployment.

### Validation Evidence

Record the following information for each test:

- Test identifier.
- Security or functional objective.
- Test prerequisites.
- Expected result.
- Observed result.
- Validation status.
- Supporting evidence.
- Identified limitations.
- Required remediation.

Sensitive operational information must be removed
from evidence before public disclosure.

### Deployment Acceptance

The infrastructure should not be considered fully
validated solely because its applications start
successfully.

Functional operation, security control enforcement,
failure handling, and recovery capabilities must
be evaluated independently.

Refer to the dedicated security testing documentation
for detailed validation requirements:

- [Security Testing and Validation](security-testing.md)

## Recovery and Rollback

Recovery procedures support restoration of the
infrastructure following configuration failures,
application failures, or unexpected operational changes.

### Configuration Recovery

Before modifying infrastructure configuration:

1. Identify affected components and dependencies.
2. Preserve the verified existing configuration.
3. Record the intended changes.
4. Establish rollback requirements.
5. Stop dependent workloads where necessary.
6. Validate the proposed configuration.
7. Apply the authorized changes.
8. Perform post-change validation.

If validation fails, restore the verified previous
configuration where appropriate.

### Network Isolation Recovery

If the intended network isolation cannot be confirmed:

1. Stop dependent workflows and application services.
2. Disconnect unauthorized network attachments.
3. Inspect the active virtual network configuration.
4. Inspect NetworkManager profiles.
5. Remove unauthorized temporary firewall exceptions.
6. Restore the restrictive firewall baseline.
7. Restore the isolated network profile.
8. Reconnect the approved internal virtual switch.
9. Repeat network security validation.

Do not resume normal application operation until
the intended isolation has been verified.

### Application Recovery

| Component | Recovery Consideration |
|---|---|
| Ollama | Restore approved service configuration and model availability. |
| Docker | Restore the verified daemon configuration. |
| n8n | Restore compatible Compose configuration and application state. |
| Persistent storage | Recover from an authorized and verified backup. |
| Credentials | Restore required encryption material securely. |
| Workflow definitions | Restore approved workflow versions. |
| Maintenance utilities | Restore verified script and configuration versions. |

Configuration rollback does not necessarily reverse
application database migrations, software updates,
or changes to persistent data.

Application version and data compatibility must
be evaluated before recovery.

### Virtual Machine Recovery

Virtual machine recovery planning should account for:

- Virtual hard disk backups.
- Infrastructure configuration backups.
- Application data backups.
- Model storage.
- Authentication and encryption material.
- Recovery media.
- Hyper-V configuration.
- Post-recovery security validation.

Virtual machine checkpoints may support temporary
rollback activities but do not replace independent
backups.

### Post-Recovery Validation

Following recovery, repeat applicable infrastructure,
network, application, and security validation procedures.

Confirm that restored components do not introduce
outdated security configurations, unauthorized
network connectivity, or incompatible application state.

Document recovery results and outstanding findings.

## Deployment Limitations

The original Operation BRAINS environment demonstrated
successful isolated operation, controlled maintenance,
offline file transfers, local inference, and workflow
automation integration.

The complete deployment guide has not been independently
executed from beginning to end in a fresh environment.

Additional validation remains necessary for:

- Public configuration templates.
- Enhanced infrastructure utilities.
- Runtime security control enforcement.
- Negative connectivity testing.
- Service sandboxing.
- Resource limit enforcement.
- Failure handling and rollback.
- Backup and recovery.
- Software supply chain security.
- Application-level AI security.

The infrastructure is intended for authorized laboratory
use and continued security engineering development.

## Future Deployment Improvements

- Automated infrastructure provisioning.
- Configuration drift detection.
- Automated security regression testing.
- Infrastructure monitoring and alerting.
- Dedicated secrets management.
- Software and model supply chain verification.
- Automated backup and recovery.
- Enhanced application isolation.
- Deterministic AI output validation.
- Controlled workflow authorization.

## Related Documentation

- [System Architecture](architecture.md)
- [Network Security](network-security.md)
- [Operating System Hardening](os-hardening.md)
- [Secure Maintenance](secure-maintenance.md)
- [Secure Offline File Transfer](offline-file-transfer.md)
- [Local AI Infrastructure](local-ai-infrastructure.md)
- [Container Security](container-security.md)
- [Workflow Automation](workflow-automation.md)
- [Security Testing and Validation](security-testing.md)
- [Infrastructure Scripts and Utilities](../scripts/README.md)
- [Infrastructure Configurations](../configs/README.md)
