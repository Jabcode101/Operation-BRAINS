# Operation BRAINS

**Security-Focused, Self-Hosted AI Automation Infrastructure**

## Project Overview

Operation BRAINS is a personal engineering project focused on designing, implementing, and securing a locally hosted AI automation environment.

The project explores the integration of local large language models (LLMs) with workflow automation platforms while prioritizing network isolation, least-privilege access, data privacy, resource efficiency, and controlled system maintenance.

The infrastructure serves as an experimental platform for developing secure, reproducible AI-powered automation workflows without relying on external AI services.

Add project overview

## Engineering Objectives

- **Network Isolation:** Restrict unnecessary network connectivity and reduce the infrastructure's attack surface.
- **Local AI Inference:** Execute language models locally without relying on external AI inference services.
- **Least-Privilege Access:** Limit service accounts, permissions, and administrative access to necessary functions.
- **System Hardening:** Implement defensive security controls at the host, network, and operating system levels.
- **Data Privacy:** Maintain local control over AI inputs, outputs, and processing.
- **Controlled Maintenance:** Enable temporary external connectivity for authorized system maintenance.
- **Resource Efficiency:** Operate local AI models within available computing resources.
- **Workflow Automation:** Develop reproducible AI-powered workflows with structured inputs and outputs.

## System Architecture

Operation BRAINS utilizes a virtualized architecture that separates the AI processing environment from the host's primary operating environment.

A dedicated Ubuntu virtual machine operates within a Windows Hyper-V environment, connected through an isolated virtual network.

The architecture is organized into four primary layers:

| Layer | Purpose |
| --- | --- |
| Host | Virtualization, administration, and host-level security |
| Network | Network segmentation, traffic filtering, and controlled connectivity |
| Guest Operating System | Linux security hardening, service management, and access control |
| Application | Local AI inference and workflow automation |

### Logical Architecture — Normal Operating Mode

## Technology Stack

| Category | Technologies |
| --- | --- |
| Virtualization | Microsoft Hyper-V |
| Operating Systems | Windows, Ubuntu Linux |
| Network Security | UFW, Host-Based Firewall |
| System Hardening | AppArmor |
| Network & Service Management | NetworkManager, Systemd |
| Scripting & Programming | PowerShell, Bash, Python, C# |
| Cryptography & Secure Communication | OpenSSL, TLS |
| Local AI Inference | Ollama, Qwen3-4B (Q4_K_M) |
| Application Integration | REST APIs, JSON Schema |
| Containerization | Docker, Docker Compose |
| Workflow Automation | Self-Hosted n8n |

## Key Accomplishments

- Deployed a dedicated Ubuntu virtual machine using Microsoft Hyper-V.
- Established an isolated virtual network with restrictive connectivity policies.
- Implemented host-level and guest-level firewall controls.
- Configured secure remote administration using TLS-protected RDP.
- Established a dedicated, non-privileged service account.
- Implemented Linux security hardening using AppArmor and automated security updates.
- Developed Bash scripts for controlled transitions between isolated operation and maintenance modes.
- Validated network isolation, firewall restrictions, and routing behavior.
- Deployed a lightweight, quantized large language model using Ollama.
- Successfully validated local AI inference through an application integration.

## Current Project Status

**Current Milestone:** Secure AI Infrastructure and Initial Inference Integration — Completed

| Component | Status |
| --- | --- |
| Virtualization Environment | Completed |
| Network Isolation | Implemented & Tested |
| Firewall Configuration | Implemented & Tested |
| Secure Remote Administration | Implemented & Tested |
| Linux System Hardening | Implemented |
| Controlled Maintenance Procedures | Implemented & Tested |
| Local LLM Deployment | Implemented & Tested |
| Initial AI Application Integration | Validated |
| Advanced Workflow Automation | Planned |
| AI Performance Benchmarking | Planned |
| Expanded Security Testing | Planned |

## Technical Documentation

Detailed documentation is being developed to explain the infrastructure's design decisions, security configurations, implementation procedures, and validation methods.

| Documentation | Description |
| --- | --- |
| [System Architecture](docs/architecture.md) | Infrastructure design, virtualization, and network topology |
| [Network Security](docs/network-security.md) | Virtual network segmentation, firewall policies, secure remote administration, container networking, and security validation. |
| [Operating System Hardening](docs/os-hardening.md) | Least-privilege accounts, AppArmor, kernel security restrictions, patch management, service configuration, and hardening validation. |
| [Secure Maintenance Procedures](docs/secure-maintenance.md) | Controlled network connectivity, custom Bash automation, dynamic firewall management, software updates, rollback, and post-maintenance security validation. |
| [Secure Offline File Transfer](docs/offline-file-transfer.md) | Controlled file transfer, ISO generation, cryptographic integrity verification, and restrictive filesystem handling. |
| [Local AI Infrastructure](docs/local-ai-infrastructure.md) | Local model deployment, quantization, inference optimization, REST API integration, and AI security considerations. |
| [Container Security](docs/container-security.md) | Docker daemon hardening, container isolation, privilege restrictions, supply chain security, persistent storage, and resource management. |
| [Workflow Automation](docs/workflow-automation.md) | Workflow architecture, local AI integration, structured outputs, automation security, error handling, and integration validation. |
| [Security Testing and Validation](docs/security-testing.md) | Security testing methodology, infrastructure validation, security findings, residual risks, remediation priorities, and future testing procedures. |
| [Infrastructure Scripts and Utilities](scripts/README.md) | Custom maintenance automation, offline file transfer, and cryptographic integrity verification utilities. |
| [Infrastructure Configurations](configs/README.md) | Docker, n8n, and Ollama configurations, security controls, and deployment procedures. |
| [Infrastructure Deployment Guide](docs/deployment-guide.md) | End-to-end infrastructure deployment, security configuration, application integration, validation, and recovery procedures. |

## Repository Structure

The repository separates technical documentation,
infrastructure automation, and application configurations
to support maintainability and reproducible deployments.

- `docs/` — Architecture, security engineering, infrastructure
  design, and validation documentation.
- `scripts/` — Custom infrastructure automation and security
  utilities.
- `configs/` — Infrastructure and application configuration
  files with supporting deployment documentation.

### Implementation Status

This repository distinguishes between:

- Implemented infrastructure and security controls.
- Functionally validated components.
- Sanitized adaptations of original configurations.
- Enhanced automation utilities requiring further testing.
- Proposed security improvements and future capabilities.

The original infrastructure demonstrated successful local
AI inference and workflow automation integration.

Published configuration templates and enhanced utilities
require independent validation before deployment.

Operation BRAINS is an ongoing personal security engineering
project and is not represented as a fully audited or
production-ready infrastructure platform.

## Future Roadmap

The next development phases of Operation BRAINS will focus on expanding AI automation capabilities while maintaining a security-first infrastructure design.

- [ ] Develop reusable AI-powered automation workflows.
- [ ] Implement structured output validation using JSON schemas.
- [ ] Evaluate local model performance and resource utilization.
- [ ] Expand system monitoring and security logging.
- [ ] Implement additional AI-specific security controls.
- [ ] Conduct expanded security and isolation testing.
- [ ] Develop reproducible deployment and configuration procedures.
- [ ] Evaluate infrastructure scalability and hardware optimization.
