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
