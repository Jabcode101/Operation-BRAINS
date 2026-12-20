# Docker Daemon Configuration

## Overview

Operation BRAINS uses a security-focused Docker daemon
configuration designed to support containerized applications
within an isolated Linux virtual machine.

The configuration prioritizes controlled network behavior,
restrictive privilege defaults, and local log management.

These settings are specific to the Operation BRAINS
architecture and are not intended as a universal Docker
hardening baseline.

## Configuration Inventory

| File | Purpose | Deployment Location |
|---|---|---|
| [daemon.json](daemon.json) | Docker daemon configuration. | `/etc/docker/daemon.json` |

## Engineering Objectives

- Preserve existing guest network isolation.
- Reduce unintended Docker-managed firewall changes.
- Prevent automatic enabling of IP forwarding.
- Disable the default Docker bridge network.
- Establish restrictive container privilege defaults.
- Reduce the risk of excessive container log accumulation.

## Configuration Reference

| Setting | Value | Purpose |
|---|---|---|
| iptables | false | Disables Docker-managed IPv4 firewall rules. |
| ip6tables | false | Disables Docker-managed IPv6 firewall rules. |
| ip-forward | false | Prevents Docker from automatically enabling IP forwarding. |
| ip-masq | false | Disables default bridge IP masquerading. |
| bridge | none | Disables creation of the default bridge network. |
| no-new-privileges | true | Establishes restrictive privilege defaults for containers. |
| log-driver | local | Enables local container logging with rotation and compression. |

## Architectural Dependencies

This configuration operates alongside the following controls:

- Hyper-V virtual machine isolation.
- Dedicated internal virtual networking.
- Restrictive UFW firewall policies.
- Operating system IP forwarding restrictions.
- AppArmor mandatory access control.
- Application-specific container security restrictions.
- Controlled maintenance procedures.

Docker daemon settings represent one layer of the overall
security architecture.

They do not independently enforce complete network isolation.

## Deployment Procedure

The following procedure is intended for an authorized test
deployment or controlled maintenance window.

Do not replace an existing production configuration without
reviewing its dependencies and operational requirements.

### Step 1: Inspect the Existing Configuration

```bash
sudo systemctl status docker --no-pager
sudo cat /etc/docker/daemon.json
docker network ls
```

If an existing configuration is present, review it for
additional settings that must be preserved.

### Step 2: Back Up the Existing Configuration

If the configuration file exists, create a backup:

```bash
sudo cp --no-clobber /etc/docker/daemon.json \
    /etc/docker/daemon.json.backup
```
> **Backup precaution:** If the backup file already exists,
> stop and verify that it represents the current configuration.
> Archive any previous backup before creating a new one.
> Confirm that the backup was successfully created before
> proceeding with configuration changes.
>
> If no previous configuration exists, document that state.
> Rollback procedures must account for the absence of an
> original configuration file.

Confirm that the backup exists and contains the intended
configuration before proceeding.

### Step 3: Validate the Proposed Configuration

From the directory containing the proposed configuration:

```bash
sudo dockerd --validate --config-file ./daemon.json
```

Do not proceed if configuration validation fails.

Configuration validation checks daemon configuration
compatibility but does not establish security effectiveness.

### Step 4: Install the Configuration

After reviewing the configuration and preserving any
required existing settings:

```bash
sudo install -o root -g root -m 0644 \
    daemon.json /etc/docker/daemon.json
```

This operation replaces the existing daemon configuration.

### Step 5: Restart Docker

Stop affected workloads through their approved shutdown
procedures before restarting Docker.

```bash
sudo systemctl restart docker
sudo systemctl status docker --no-pager
```

Restarting Docker may interrupt running containers.

### Step 6: Validate the Infrastructure

Complete the post-deployment validation checks before
returning workloads to normal operation.

## Post-Deployment Validation

### Docker Service Availability

```bash
sudo systemctl is-active docker
docker info
```

Confirm that Docker starts successfully.

### Docker Network Inspection

```bash
docker network ls
```

Confirm that the default bridge network is absent.

The absence of the default bridge does not prevent
administrators from creating additional Docker networks.

### Firewall Inspection

```bash
sudo ufw status verbose
sudo ufw status numbered
```

Confirm that the intended firewall policies remain active.

Firewall configuration inspection does not replace
network connectivity testing.

### IP Forwarding Inspection

```bash
sysctl net.ipv4.ip_forward
sysctl net.ipv6.conf.all.forwarding
```

The intended Operation BRAINS configuration requires
IPv4 and IPv6 forwarding to remain disabled.

These operating system settings must be verified
independently of Docker's daemon configuration.

### Logging Configuration

```bash
docker info --format '{{.LoggingDriver}}'
```

Expected daemon default:

```text
local
```

Existing containers may retain their previous logging
configuration until recreated.

### Container Security Inspection

For an authorized test container:

```bash
docker inspect "<container-name>"
```

Review its effective configuration, including:

- Security options.
- Linux capabilities.
- Network mode.
- Privileged mode.
- Logging driver.
- Mounted resources.

Additional runtime inspection is required to confirm
effective privilege restrictions.

## Rollback Procedure

If Docker fails to start or validation identifies an
unexpected security or compatibility issue:

1. Stop affected workloads.
2. Inspect Docker service logs.
3. Restore the verified previous configuration.
4. Restart Docker.
5. Repeat infrastructure security validation.

Service logs can be inspected using:

```bash
sudo journalctl -u docker --no-pager -n 100
```

If a verified backup exists:

```bash
sudo cp /etc/docker/daemon.json.backup \
    /etc/docker/daemon.json

sudo systemctl restart docker
```

Do not resume normal operation until the intended
network and security controls have been restored.

## Security Limitations

- Disabling Docker-managed firewall rules transfers
  additional network security responsibilities to the
  infrastructure administrator.
- Disabling the default bridge does not prevent the
  creation of other container networks.
- Disabling automatic IP forwarding does not guarantee
  that forwarding is disabled at the operating system level.
- No-new-privileges does not prevent every form of
  privilege escalation or container escape.
- Local logging does not provide centralized monitoring,
  tamper-resistant audit storage, or long-term retention.
- Existing containers may require recreation to inherit
  updated daemon defaults.
- Docker containers continue to share the guest operating
  system kernel.

## Proposed Validation Tests

| Test ID | Test Scenario | Expected Result |
|---|---|---|
| DKR-001 | Validate daemon configuration syntax. | Configuration is accepted. |
| DKR-002 | Restart Docker with the configuration. | Docker starts successfully. |
| DKR-003 | Inspect available Docker networks. | Default bridge is absent. |
| DKR-004 | Inspect operating system forwarding. | IPv4 and IPv6 forwarding are disabled. |
| DKR-005 | Inspect UFW policies. | Intended firewall restrictions remain active. |
| DKR-006 | Test unauthorized network connectivity. | Unauthorized connectivity is blocked. |
| DKR-007 | Inspect test container privilege restrictions. | Intended restrictions are present. |
| DKR-008 | Inspect default logging configuration. | Local logging driver is selected. |
| DKR-009 | Test log rotation under controlled conditions. | Log growth remains bounded by configured rotation settings. |
| DKR-010 | Restore the previous configuration. | Docker and intended security controls are restored. |

## Implementation and Validation Status

The published daemon configuration reflects the original
Operation BRAINS implementation.

Docker availability, default bridge absence, operating
system forwarding restrictions, and UFW configuration
were inspected during the original deployment.

Comprehensive runtime security testing, log rotation
testing, and rollback testing remain outstanding.

The documented deployment procedure requires independent
validation in a fresh test environment.

## Related Documentation

- [Container Security](../../docs/container-security.md)
- [Network Security](../../docs/network-security.md)
- [Operating System Hardening](../../docs/os-hardening.md)
- [Security Testing and Validation](../../docs/security-testing.md)
