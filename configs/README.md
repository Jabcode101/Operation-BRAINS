# Infrastructure Configurations

## Overview

This directory contains the infrastructure and application
configuration files developed for Operation BRAINS.

These configurations support a security-focused, locally
hosted AI infrastructure designed around network isolation,
least privilege, controlled resource consumption, privacy,
and reproducible deployments.

## Engineering Objectives

- Establish secure infrastructure configuration defaults.
- Support consistent and reproducible deployments.
- Reduce unnecessary application privileges.
- Restrict unintended network exposure.
- Manage computational resource consumption.
- Separate deployment-specific values from public configurations.
- Support configuration auditing and future security testing.
- Reduce infrastructure configuration drift.

## Directory Structure

```text
configs/
├── README.md
├── docker/
│   ├── README.md
│   └── daemon.json
├── n8n/
│   ├── README.md
│   ├── compose.yaml
│   └── .env.example
└── ollama/
    ├── README.md
    └── ollama.service
```

## Configuration Inventory

| Component | Configuration | Documentation | Purpose |
|---|---|---|---|
| Docker | [daemon.json](docker/daemon.json) | [Deployment Guide](docker/README.md) | Container engine security defaults and network configuration. |
| n8n | [compose.yaml](n8n/compose.yaml) | [Deployment Guide](n8n/README.md) | Workflow automation deployment and container security. |
| n8n Environment | [.env.example](n8n/.env.example) | [Configuration Reference](n8n/README.md) | Deployment-specific configuration variables. |
| Ollama | [ollama.service](ollama/ollama.service) | [Deployment Guide](ollama/README.md) | Local inference service configuration and systemd hardening. |

## Configuration Architecture

```text
Isolated Linux Virtual Machine
             |
             +-- Operating System Security Controls
             |
             +-- Docker Engine
             |       |
             |       +-- daemon.json
             |       |
             |       +-- n8n Container
             |               |
             |               +-- compose.yaml
             |               +-- Private Environment Configuration
             |               +-- Persistent Application Storage
             |
             +-- systemd
                     |
                     +-- ollama.service
                     |
                     +-- Local AI Inference
                     +-- Dedicated Model Storage
```

## Security Control Mapping

| Security Objective | Docker | n8n | Ollama |
|---|---|---|---|
| Least privilege | Restrictive privilege defaults | Non-root execution | Dedicated service identity |
| Privilege acquisition restrictions | No-new-privileges default | No-new-privileges | NoNewPrivileges |
| Capability restrictions | Container-specific configuration | All capabilities dropped | Empty capability bounding set |
| Network restrictions | Controlled network management | Loopback binding | Loopback binding and service IP filtering |
| Filesystem protection | Container filesystem architecture | Persistent application volume and settings permissions | systemd filesystem restrictions |
| Resource management | Container resource control support | CPU and memory limits | Inference concurrency and model loading limits |
| Privacy | Local infrastructure operation | Selected telemetry and external features disabled | Cloud features disabled |
| Availability | Local log rotation | Operator-controlled startup | Restart on failure |

These controls complement the underlying virtual machine,
operating system, and firewall security architecture.

No individual configuration provides complete isolation
or comprehensive application security.

## Configuration Classification

| Configuration | Classification | Validation Status |
|---|---|---|
| Docker daemon | Original configuration | Selected original deployment checks completed. |
| n8n Compose | Sanitized adaptation | Original application integration demonstrated; public template requires testing. |
| n8n environment template | Proposed configuration improvement | Independent validation pending. |
| Ollama service | Sanitized adaptation | Original inference demonstrated; comprehensive sandbox enforcement testing pending. |

## Configuration Management Principles

### Secure by Default

Where practical, restrictive security settings are
established at the infrastructure or application level.

### Least Privilege

Applications receive only the privileges and resource
access required for their intended responsibilities.

### Defense in Depth

Multiple security mechanisms address different risks
across the infrastructure.

### Configuration Separation

Deployment-specific values are separated from public
configuration templates.

Sensitive information must not be committed to
version control.

### Controlled Changes

Configuration changes should be reviewed, validated,
documented, and authorized before deployment.

### Reproducibility

Version-controlled configurations support consistent
infrastructure deployments and future recovery efforts.

## Configuration Change Lifecycle

```text
Identify Required Change
          |
          v
Review Security Impact
          |
          v
Preserve Previous Configuration
          |
          v
Validate Proposed Configuration
          |
          v
Deploy in Authorized Environment
          |
          v
Perform Functional and Security Tests
          |
          v
Document Results
          |
          v
Accept Change or Perform Rollback
```

## Deployment Considerations

Before deploying any configuration:

- Review application and operating system compatibility.
- Replace all required deployment-specific placeholders.
- Verify approved software and container image integrity.
- Preserve existing configuration and application data.
- Review filesystem ownership and permissions.
- Confirm intended network restrictions.
- Validate configuration syntax.
- Perform functional and security testing.
- Document unexpected behavior and remediation activities.

Do not deploy public templates directly into an existing
working environment without reviewing their operational
and security implications.

## Privacy and Information Handling

Public configuration files exclude deployment-specific
network identifiers, personal information, credentials,
private keys, and proprietary application workflows.

Populated environment files and sensitive operational
configuration must remain outside the public repository.

Version control exclusions reduce accidental disclosure
but do not replace filesystem access controls, encryption,
or dedicated secrets management.

## Known Limitations

- Public configuration adaptations have not completed
  independent deployment testing.
- Configuration inspection does not establish runtime
  security effectiveness.
- Host networking reduces container-level network separation.
- Service sandboxing depends on operating system support.
- Configuration files do not independently establish
  software or model authenticity.
- Automated configuration drift detection is not implemented.
- Comprehensive backup and recovery testing remains pending.
- Application-level AI security controls require further
  development and validation.

## Future Improvements

- Automated configuration validation.
- Infrastructure security auditing.
- Configuration drift detection.
- Automated regression testing.
- Software supply chain verification.
- Dedicated secrets management.
- Backup and recovery automation.
- Centralized security monitoring.
- Additional service resource restrictions.

## Related Documentation

- [System Architecture](../docs/architecture.md)
- [Network Security](../docs/network-security.md)
- [Operating System Hardening](../docs/os-hardening.md)
- [Local AI Infrastructure](../docs/local-ai-infrastructure.md)
- [Container Security](../docs/container-security.md)
- [Workflow Automation](../docs/workflow-automation.md)
- [Security Testing and Validation](../docs/security-testing.md)
- [Scripts and Utilities](../scripts/README.md)
