# n8n Docker Compose Configuration

## Overview

Operation BRAINS uses n8n as a locally hosted workflow
automation and orchestration platform.

The application operates within a Docker container inside
an isolated Linux virtual machine and communicates with
the local Ollama inference service through HTTP APIs.

The deployment prioritizes restricted privileges, local
communication, resource management, data persistence,
and operator-controlled application availability.

## Configuration Inventory

| File | Purpose |
|---|---|
| [compose.yaml](compose.yaml) | Defines the container deployment and security controls. |
| [.env.example](.env.example) | Provides a template for deployment-specific environment variables. |

## Engineering Objectives

- Support local workflow automation.
- Enable communication with the local inference service.
- Restrict unnecessary container privileges.
- Limit application resource consumption.
- Preserve application data across container recreation.
- Reduce unnecessary external communication.
- Maintain operator control over application startup.
- Support reproducible infrastructure deployments.

## Application Configuration

| Setting | Configuration | Purpose |
|---|---|---|
| Container image | Digest-pinned | Supports image integrity and reproducibility. |
| Network mode | Host | Enables communication with guest-local services. |
| Listening interface | Loopback | Restricts intended application network exposure. |
| Restart policy | Disabled | Requires operator-controlled startup. |
| Execution privileges | Non-root | Reduces application privileges. |
| CPU limit | 2 CPU equivalents | Restricts CPU consumption. |
| Memory limit | 1 GiB | Restricts memory consumption. |
| Linux capabilities | All dropped | Removes unnecessary capabilities. |
| No-new-privileges | Enabled | Restricts privilege acquisition. |
| Persistent storage | Named volume | Preserves application state. |
| Settings file permissions | Enforced | Supports restrictive application file permissions. |

## Application Privacy Settings

| Environment Variable | Value | Purpose |
|---|---|---|
| N8N_DIAGNOSTICS_ENABLED | false | Disables diagnostic telemetry. |
| N8N_VERSION_NOTIFICATIONS_ENABLED | false | Disables version notifications. |
| N8N_TEMPLATES_ENABLED | false | Disables the workflow template feature. |
| N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS | true | Enforces restrictive settings file permissions. |

These settings reduce selected external dependencies
and unnecessary application communication.

They do not independently guarantee that every workflow
or application component operates without external access.

## Network Architecture

```text
Windows Host
      |
      | Authorized Remote Administration
      |
Isolated Linux Virtual Machine
      |
      +-- Local Browser
      |       |
      |       v
      +-- n8n Container
      |       |
      |       | Local HTTP API
      |       v
      +-- Ollama Inference Service
      |
      +-- Persistent Application Volume
```

The n8n container uses host networking within the Linux
guest, not the physical Windows host.

This allows n8n to communicate with Ollama through the
guest's local loopback interface.

Host networking reduces container-level network separation.
The architecture therefore relies on application binding,
guest firewall policies, and virtual machine isolation.

Loopback communication does not independently establish
application authentication or authorization.

## Prerequisites

- Authorized Linux virtual machine.
- Docker Engine.
- Docker Compose.
- Validated Docker daemon configuration.
- Restrictive guest firewall policies.
- Approved n8n container image.
- Local Ollama inference service.
- Sufficient CPU, memory, and storage resources.

## Deployment Procedure

The following procedure is intended for an authorized
test environment or future infrastructure deployment.

### Step 1: Prepare Configuration Files

Place the Compose configuration and environment template
within an authorized deployment directory.

Restrict write access to trusted administrators.

### Step 2: Configure Environment Variables

Create a private environment file without overwriting
an existing deployment configuration:

```bash
cp --no-clobber .env.example .env
chmod 600 .env
```

Populate the required variables:

| Variable | Required Value |
|---|---|
| N8N_IMAGE_DIGEST | Approved SHA-256 image digest without its algorithm prefix. |
| N8N_LISTEN_ADDRESS | Approved IPv4 loopback address. |
| N8N_PORT | Approved local application service port. |
| DEPLOYMENT_TIMEZONE | Appropriate IANA timezone. |

Do not commit the populated environment file to version
control.

Environment variable substitution checks for missing
values but does not independently validate their security.

Review every supplied value before deployment.

### Step 3: Validate Compose Configuration

```bash
docker compose --env-file .env config --quiet
```

> **Environment configuration precaution:** Execute Docker
> Compose commands from the deployment directory.
> Explicitly specifying the environment file improves
> configuration consistency. However, exported shell
> environment variables may take precedence over values
> defined in the environment file.
>
> Verify that no conflicting environment variables are
> present before deploying the container.

Do not proceed if configuration validation fails.

Configuration validation does not establish runtime
security effectiveness.

### Step 4: Verify Image Availability

```bash
docker image ls --digests
```

Confirm that the approved image is available locally
and matches the configured digest.

Acquire missing images through an authorized maintenance
or offline transfer procedure.

### Step 5: Start the Application

```bash
docker compose --env-file .env up -d --pull never
```

The pull restriction prevents Compose from automatically
retrieving a missing container image during startup.

### Step 6: Verify Application Availability

```bash
docker compose --env-file .env ps
docker compose --env-file .env logs --tail 50 n8n
```

Access the application from a browser running inside
the Linux guest using the approved local service endpoint.

Complete authorized application account configuration
before creating operational workflows.

## Security Validation

### Container Configuration

```bash
docker compose --env-file .env ps
docker compose --env-file .env exec n8n id
docker compose --env-file .env exec n8n cat /proc/1/status
```

Review the effective user identity, Linux capabilities,
and no-new-privileges status.

### Network Exposure

```bash
sudo ss -lntp
sudo ufw status verbose
```

Confirm that the application listens only on its intended
local interface.

Perform authorized negative connectivity tests to verify
that unintended network access is blocked.

### Resource Management

```bash
docker stats --no-stream
```

Inspect application resource consumption.

Controlled load testing is required to verify effective
resource limit enforcement.

### Local AI Integration

Use an authorized manually triggered workflow to:

1. Query the local inference service for available models.
2. Submit a generic inference request.
3. Retrieve the generated response.
4. Confirm that the workflow completes successfully.

Successful inference does not establish the security
or reliability of future autonomous workflows.

## Application Lifecycle Management

### Stop the Application

```bash
docker compose --env-file .env stop
```

### Start an Existing Container

```bash
docker compose --env-file .env start
```

### Inspect Application Logs

```bash
docker compose --env-file .env logs --tail 100 n8n
```

### Remove the Container

```bash
docker compose --env-file .env down
```

The named application volume is normally retained when
the container is removed through this procedure.

Do not use volume removal options unless permanent data
deletion has been explicitly authorized.

## Persistent Storage and Data Protection

The application uses a named Docker volume to preserve
workflow definitions, application settings, execution
history, and other application state.

Persistent storage does not replace backups.

Application data may contain sensitive information,
including credentials and encryption material.

Future backup and recovery procedures must account for:

- Application database contents.
- Credential encryption material.
- Workflow definitions.
- Application configuration.
- Backup access restrictions.
- Recovery testing.
- Data retention requirements.

## Security Limitations

- Host networking reduces container network isolation.
- Local HTTP communication is not encrypted at the
  application transport layer.
- Loopback binding does not replace authentication.
- Image digest pinning does not establish image safety
  or publisher authenticity.
- Non-root execution and privilege restrictions do not
  eliminate every container escape or application risk.
- Resource limits do not prevent every denial-of-service
  condition.
- Application privacy settings do not independently
  enforce network isolation.
- Persistent storage does not provide disaster recovery.
- Automated workflow authorization, output validation,
  and prompt injection defenses require further development.

## Proposed Validation Tests

| Test ID | Test Scenario | Expected Result |
|---|---|---|
| N8N-001 | Validate Compose configuration. | Configuration is accepted. |
| N8N-002 | Start with an approved local image. | Application starts successfully. |
| N8N-003 | Start with a missing image and pulling disabled. | Startup fails without downloading an image. |
| N8N-004 | Inspect application user identity. | Application operates without root privileges. |
| N8N-005 | Inspect effective Linux capabilities. | Intended capability restrictions are present. |
| N8N-006 | Inspect no-new-privileges status. | Restriction is enabled. |
| N8N-007 | Inspect application listening interface. | Application listens on the intended loopback interface. |
| N8N-008 | Attempt unauthorized network access. | Unauthorized access is blocked. |
| N8N-009 | Query the local inference service. | Available models are returned. |
| N8N-010 | Execute a local inference workflow. | Generated response is retrieved. |
| N8N-011 | Test resource limits under controlled load. | Intended resource restrictions are enforced. |
| N8N-012 | Recreate the application container. | Persistent application data remains available. |
| N8N-013 | Restart the guest operating system. | Application does not automatically start through its container restart policy. |
| N8N-014 | Perform application backup and recovery. | Authorized application state is restored. |

## Implementation and Validation Status

The original Operation BRAINS deployment demonstrated
successful n8n application access, local model discovery,
workflow execution, and AI-generated response retrieval.

The published Compose configuration is a sanitized
adaptation of the original deployment.

Environment variable substitution and the documented
deployment procedures require independent validation.

Comprehensive security testing, resource enforcement
testing, and backup recovery testing remain outstanding.

## Related Documentation

- [Docker Daemon Configuration](../docker/README.md)
- [Container Security](../../docs/container-security.md)
- [Workflow Automation](../../docs/workflow-automation.md)
- [Local AI Infrastructure](../../docs/local-ai-infrastructure.md)
- [Security Testing and Validation](../../docs/security-testing.md)
