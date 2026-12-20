# Ollama Service Configuration

## Overview

Operation BRAINS uses Ollama as a locally hosted AI
inference service running directly within an isolated
Linux virtual machine.

The service is managed through systemd and incorporates
dedicated service identities, filesystem restrictions,
privilege limitations, service-level network restrictions,
and inference resource management.

## Configuration Inventory

| File | Purpose | Deployment Location |
|---|---|---|
| [ollama.service](ollama.service) | Hardened systemd service definition. | `/etc/systemd/system/ollama.service` |

## Engineering Objectives

- Support local AI inference without paid external APIs.
- Restrict unnecessary service privileges.
- Limit service access to the operating system filesystem.
- Restrict service-level IP communication.
- Reduce unnecessary external dependencies.
- Manage inference concurrency and model loading.
- Support controlled service recovery.
- Enable reproducible infrastructure deployments.

## Service Architecture

```text
Isolated Linux Virtual Machine
            |
            +-- systemd Service Manager
            |          |
            |          v
            |    Ollama Service
            |          |
            |          +-- Dedicated Service Identity
            |          +-- Filesystem Restrictions
            |          +-- Privilege Restrictions
            |          +-- IP Access Restrictions
            |          +-- Local Model Storage
            |
            +-- n8n Container
                       |
                       +-- Local Inference API
```

Ollama runs directly on the guest operating system rather
than inside the n8n container.

This separates inference responsibilities from workflow
orchestration while allowing communication through the
guest's loopback interface.

## Service Identity and Least Privilege

The service operates under a dedicated non-root identity.

| Directive | Purpose |
|---|---|
| User | Defines the service execution identity. |
| Group | Defines the service group identity. |
| NoNewPrivileges | Restricts privilege acquisition during execution. |
| CapabilityBoundingSet | Removes capabilities from the service bounding set. |
| UMask | Establishes restrictive default file creation permissions. |

These controls reduce unnecessary service privileges.

They do not independently eliminate every privilege
escalation or application vulnerability.

## Filesystem Protection

| Directive | Configuration | Purpose |
|---|---|---|
| PrivateTmp | true | Provides private temporary directories. |
| ProtectSystem | strict | Makes most of the filesystem read-only to the service. |
| ProtectHome | true | Restricts access to user home directories. |
| ReadWritePaths | Dedicated service data directory | Defines an exception to filesystem write restrictions. |
| UMask | 0077 | Restricts default permissions on newly created files and directories. |

The service requires authorized write access to its
dedicated data directory for model storage and
application state.

ReadWritePaths does not independently grant filesystem
permissions. Normal ownership and access controls
continue to apply.

## Service-Level Network Restrictions

The service configuration includes:

```ini
IPAddressDeny=any
IPAddressAllow=localhost
```

These directives establish an intended default-deny IP
access policy with an exception for loopback communication.

The service also binds its inference API to an approved
local loopback endpoint.

These controls complement:

- Hyper-V network isolation.
- Guest firewall restrictions.
- Operating system network configuration.
- Controlled maintenance procedures.

Service-level IP filtering depends on compatible systemd
and kernel functionality.

Runtime enforcement must be independently validated.

Loopback access does not replace application-level
authentication or authorization.

## Inference Resource Management

| Environment Variable | Value | Purpose |
|---|---|---|
| OLLAMA_NUM_PARALLEL | 1 | Limits parallel inference requests. |
| OLLAMA_MAX_LOADED_MODELS | 1 | Limits simultaneously loaded models. |
| OLLAMA_NO_CLOUD | 1 | Disables supported Ollama cloud features. |

These settings support resource-conscious local inference
within a constrained virtual machine.

They do not establish hard CPU or memory consumption
limits.

Additional resource controls and performance testing
may be required as workloads expand.

The context window is not explicitly configured in the
recovered systemd service definition and must be managed
and verified separately.

## Service Recovery

| Directive | Configuration | Purpose |
|---|---|---|
| Restart | on-failure | Supports automatic recovery following service failures. |
| RestartSec | 5 | Introduces a delay before restart attempts. |

Automatic restart supports service availability but does
not guarantee successful recovery from persistent failures.

Service logs and failure conditions must be reviewed
before returning affected workloads to normal operation.

## Prerequisites

- Authorized Linux virtual machine.
- Compatible systemd and kernel functionality.
- Approved Ollama installation.
- Dedicated non-root service account and group.
- Authorized service data and model directories.
- Appropriate filesystem ownership and permissions.
- Approved local AI model files.
- Validated guest firewall and network configuration.

## Deployment Procedure

The following procedure is intended for an authorized
test deployment.

Do not replace an existing working service without
reviewing its configuration and dependencies.

### Step 1: Prepare the Service Configuration

Review the supplied service template.

Replace the endpoint placeholders with an approved
IPv4 loopback address and local service port.

Verify that the executable, service account, working
directory, and model storage directory exist.

Confirm that the dedicated service identity has only
the filesystem access required for normal operation.

### Step 2: Inspect the Existing Service

```bash
sudo systemctl cat ollama
sudo systemctl status ollama --no-pager
```

Review any existing service definition and overrides.

Preserve the previous configuration before making changes.

### Step 3: Back Up the Existing Service

If the existing custom service file is present:

```bash
sudo cp --no-clobber \
    /etc/systemd/system/ollama.service \
    /etc/systemd/system/ollama.service.backup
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

Verify the backup before continuing.

### Step 4: Validate the Proposed Service

From the directory containing the prepared service file:

```bash
sudo systemd-analyze verify ./ollama.service
```

Resolve configuration errors before deployment.

Successful syntax validation does not establish runtime
security effectiveness.

### Step 5: Install the Service

```bash
sudo install -o root -g root -m 0644 \
    ollama.service \
    /etc/systemd/system/ollama.service
```

This operation replaces the existing custom service file.

### Step 6: Reload systemd

```bash
sudo systemctl daemon-reload
```

### Step 7: Start the Service

After stopping dependent workflows and confirming that
the deployment is authorized:

```bash
sudo systemctl restart ollama
sudo systemctl status ollama --no-pager
```

Enable automatic startup only if required by the
approved operational policy.

```bash
sudo systemctl enable ollama
```

### Step 8: Validate Service Operation

Complete the post-deployment validation procedures
before returning dependent workflows to operation.

## Post-Deployment Validation

### Service Availability

```bash
systemctl is-active ollama
```

### Service Identity

```bash
systemctl show ollama -p User -p Group
```

Confirm that the intended non-root identity is configured.

### Service Security Configuration

```bash
systemctl show ollama \
    -p NoNewPrivileges \
    -p CapabilityBoundingSet \
    -p PrivateTmp \
    -p ProtectSystem \
    -p ProtectHome \
    -p ReadWritePaths \
    -p UMask
```

Review the effective systemd configuration.

Additional runtime testing is required to verify
the enforcement of these restrictions.

### Service Security Assessment

```bash
sudo systemd-analyze security ollama.service
```

This provides a configuration-based assessment of
available systemd security mechanisms.

Its exposure score is not a comprehensive vulnerability
assessment or proof of service security.

### Network Exposure

```bash
sudo ss -lntp
```

Confirm that Ollama listens only on the intended
loopback interface.

Review the configured service IP restrictions:

```bash
systemctl show ollama \
    -p IPAddressAllow \
    -p IPAddressDeny
```

Perform authorized runtime tests to confirm that
unintended IP communication is blocked.

### Local API Validation

Use the approved local inference endpoint to:

1. Query available models through `/api/tags`.
2. Submit a generic inference request through `/api/generate`.
3. Confirm that a generated response is returned.
4. Verify integration with the authorized automation platform.

### Resource Monitoring

```bash
free -h
vmstat 1 5
systemctl status ollama --no-pager
```

Observe service behavior during controlled inference
workloads.

Comprehensive resource enforcement and performance
testing remain separate validation activities.

## Service Lifecycle Management

### Start the Service

```bash
sudo systemctl start ollama
```

### Stop the Service

```bash
sudo systemctl stop ollama
```

### Inspect Service Logs

```bash
sudo journalctl -u ollama --no-pager -n 100
```

### Restart the Service

```bash
sudo systemctl restart ollama
```

Stop dependent workflows before performing maintenance
that could interrupt inference availability.

## Rollback Procedure

If deployment introduces an unexpected failure:

1. Stop dependent workflows.
2. Stop the Ollama service.
3. Inspect service logs.
4. Restore the verified previous service configuration.
5. Reload systemd.
6. Restart the service.
7. Repeat security and functional validation.

If a verified backup exists:

```bash
sudo cp /etc/systemd/system/ollama.service.backup \
    /etc/systemd/system/ollama.service

sudo systemctl daemon-reload
sudo systemctl restart ollama
```

Do not resume dependent workflows until the intended
security controls and service functionality are restored.

## Security Limitations

- systemd sandboxing does not provide complete
  application isolation.
- Service-level IP restrictions depend on compatible
  operating system and kernel functionality.
- Loopback binding does not establish API authentication.
- Local HTTP communication is not encrypted at the
  application transport layer.
- Restrictive file creation permissions do not
  automatically correct existing file permissions.
- Inference concurrency settings do not establish
  hard CPU or memory limits.
- Local inference does not eliminate prompt injection,
  sensitive information disclosure, or unsafe output risks.
- Dedicated model storage does not replace backups.
- Model integrity and publisher authenticity require
  separate verification procedures.

## Proposed Validation Tests

| Test ID | Test Scenario | Expected Result |
|---|---|---|
| OLL-001 | Validate service configuration. | Configuration is accepted. |
| OLL-002 | Start the service. | Service starts successfully. |
| OLL-003 | Inspect service identity. | Service operates without root privileges. |
| OLL-004 | Inspect privilege restrictions. | Intended restrictions are present. |
| OLL-005 | Test unauthorized filesystem writes. | Restricted writes are denied. |
| OLL-006 | Test access to protected home directories. | Unauthorized access is denied. |
| OLL-007 | Inspect listening interface. | API listens only on the intended loopback interface. |
| OLL-008 | Test unauthorized external IP communication. | Service-level IP restrictions block communication. |
| OLL-009 | Query available models. | Available models are returned. |
| OLL-010 | Execute a local inference request. | Generated response is returned. |
| OLL-011 | Test concurrent inference requests. | Intended concurrency restrictions are observed. |
| OLL-012 | Inspect loaded model behavior. | Intended model loading restrictions are observed. |
| OLL-013 | Test service failure recovery. | Service follows its configured restart policy. |
| OLL-014 | Restore the previous configuration. | Intended service operation and security controls are restored. |

## Implementation and Validation Status

The original Operation BRAINS deployment demonstrated
successful local model loading, inference, API communication,
and integration with n8n.

The recovered systemd service definition confirms that
additional service hardening directives were configured.

The published service file is a sanitized adaptation
of that configuration.

Comprehensive runtime sandboxing tests, service-level
network enforcement tests, resource testing, and
rollback testing remain outstanding.

The documented deployment procedure requires independent
validation in a fresh test environment.

## Related Documentation

- [Local AI Infrastructure](../../docs/local-ai-infrastructure.md)
- [Operating System Hardening](../../docs/os-hardening.md)
- [Network Security](../../docs/network-security.md)
- [Workflow Automation](../../docs/workflow-automation.md)
- [Security Testing and Validation](../../docs/security-testing.md)
- [n8n Configuration](../n8n/README.md)
