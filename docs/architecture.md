# System Architecture

## Overview

Operation BRAINS is designed around a security-first, virtualized infrastructure that separates local AI processing workloads from the host's primary operating environment.

Microsoft Hyper-V provides the virtualization layer, hosting a dedicated Ubuntu virtual machine responsible for local AI inference and application services.

Rather than connecting the virtual machine directly to the physical network, an isolated virtual network was established to limit unnecessary connectivity, reduce network exposure, and maintain controlled administrative access.

The infrastructure was designed with two distinct operating modes:

- **Normal Operating Mode:** An isolated environment intended for local AI processing without external network connectivity.
- **Maintenance Mode:** A temporary connectivity configuration intended for authorized software installation, system updates, and dependency management.

This design balances security, maintainability, and functionality while allowing the infrastructure to evolve as additional AI capabilities are developed.

## Infrastructure Components

The infrastructure consists of several interconnected components, each serving a specific operational or security function.

| Component | Role | Design Rationale |
| --- | --- | --- |
| Windows Host | Physical computing environment | Utilizes existing hardware and provides centralized administration. |
| Microsoft Hyper-V | Virtualization platform | Separates AI workloads from the host operating environment. |
| Internal Virtual Switch | Virtual network segmentation | Enables host-to-guest communication without directly connecting the VM to the physical network. |
| Ubuntu Linux | Guest operating system | Provides a configurable environment for local AI services and security hardening. |
| UFW | Guest firewall | Enforces restrictive inbound and outbound network policies. |
| Host-Based Firewall | Host-level network security | Provides an additional layer of network protection and supports traffic filtering at the host level. |
| AppArmor | Mandatory access control | Restricts the behavior of applications covered by enforced security profiles. |
| NetworkManager | Network configuration management | Supports controlled transitions between isolated and maintenance network configurations. |
| Systemd | Service management | Supports controlled application execution and service-level security restrictions. |
| Ollama | Local AI inference engine | Enables local language model execution and API-based integration. |
| Docker & Docker Compose | Containerization | Provides reproducible application deployment and resource management. |
| n8n | Workflow automation platform | Integrates local AI inference with configurable automation workflows. |

Together, these components establish a layered infrastructure designed to support local AI processing, restricted network connectivity, controlled administration, and future automation capabilities.

## Virtual Machine Resource Allocation

The virtual machine was configured to support local AI inference and workflow automation while balancing resource availability with the operational requirements of the Windows host.

### Resource Configuration

| Resource | Configuration |
| --- | --- |
| Virtual CPUs | 4 vCPUs |
| Guest Memory | Approximately 7.3 GiB available at the time of testing |
| Filesystem Capacity | Approximately 97 GB |
| Swap Space | 4 GiB |
| AI Inference Method | CPU-based inference |
| Model | Qwen3-4B |
| Model Quantization | Q4_K_M |

### Resource Management Strategy

The initial deployment prioritizes resource efficiency by utilizing existing hardware and a lightweight, quantized language model.

CPU-based inference was selected to avoid introducing GPU passthrough requirements and additional hardware dependencies during the initial implementation.

Application-level resource limits and restricted inference concurrency were implemented to help manage resource consumption within the virtual machine.

### Design Trade-offs

While this configuration successfully supports initial local AI inference and workflow integration, CPU-based processing and limited memory introduce potential performance constraints.

Additional performance benchmarking and concurrent workload testing are required before determining the infrastructure's scalability.

## Network Topology

Operation BRAINS utilizes a segmented virtual network designed to minimize external exposure and prevent unintended network communication.

The virtual machine is connected to a Hyper-V internal virtual switch, allowing controlled communication between the Windows host and Ubuntu guest without directly connecting the guest to the physical network.

### Normal Operating Mode

During normal operation, the infrastructure utilizes the following network configuration:

- Dedicated Hyper-V internal virtual switch.
- Static IPv4 addressing.
- No default gateway.
- IPv6 disabled on the isolated network interface.
- Default-deny inbound and outbound guest firewall policies.
- Restricted host-to-guest RDP access.
- Disabled IPv4 and IPv6 forwarding.
- Localhost-only application interfaces.

Ollama and n8n communicate locally within the Ubuntu virtual machine, eliminating the need to expose their application interfaces to the host or external network.

### Maintenance Mode

A separate network configuration supports temporary external connectivity for authorized maintenance activities.

Custom maintenance scripts manage network profile transitions, temporary firewall permissions, software updates, and restoration of the isolated operating environment.

### Security Considerations

Network isolation is enforced through multiple complementary controls rather than relying solely on the virtual switch configuration.

Maintenance mode temporarily reduces network isolation and introduces additional exposure. This is an acknowledged security trade-off required to support software installation and system maintenance.

Detailed firewall configurations, maintenance procedures, and network validation results are documented separately as part of the project's technical documentation.

## Logical Architecture Diagram

### Normal Operating Mode

<img width="1459" height="982" alt="image" src="https://github.com/user-attachments/assets/6339ed85-6294-41c8-b406-aa0dc5068083" />


*Figure 1: Logical architecture of Operation BRAINS during normal operating mode.*

The diagram illustrates the virtualized infrastructure, layered security controls, restricted administrative access, local AI inference, workflow automation, and persistent application storage.

Communication between n8n and Ollama occurs through localhost within the Ubuntu virtual machine. External network connectivity from the guest is restricted during normal operation.

The diagram represents logical communication paths and infrastructure boundaries rather than individual packet-processing stages.

## Trust Boundaries

Operation BRAINS establishes multiple logical trust boundaries to limit unnecessary access, restrict communication between components, and reduce the potential impact of a security compromise.

### Defined Trust Boundaries

| Trust Boundary | Security Controls | Security Objective |
| --- | --- | --- |
| External Network and Guest Environment | Internal virtual switch, routing restrictions, firewall policies | Prevent unintended external connectivity during normal operation. |
| Windows Host and Ubuntu VM | Virtualization, host-based firewall, restricted RDP access | Limit communication between the host and guest environments. |
| Administrative and Service Accounts | Least-privilege permissions, restricted login shells, file permissions | Prevent unnecessary administrative access and privilege escalation. |
| Operating System and Applications | AppArmor, systemd restrictions, dedicated service accounts | Limit application access to operating system resources. |
| Container and Guest Operating System | Non-root execution, restricted Linux capabilities, no-new-privileges configuration | Reduce container privileges and potential impact on the guest operating system. |

### Application Communication

Communication between n8n and Ollama occurs through localhost within the Ubuntu virtual machine.

Both application interfaces are configured for local access, reducing unnecessary network exposure.

Docker host networking was selected to simplify local API communication between n8n and Ollama. However, this configuration removes separate container-level network isolation and represents an acknowledged security trade-off.

### Trust Assumptions

The architecture operates under the following trust assumptions:

- The Windows host and hypervisor are trusted infrastructure components.
- Administrative access is limited to authorized users.
- Local applications are not inherently trusted simply because they operate within an isolated environment.


- AI-generated outputs require validation before being used in sensitive or consequential workflows.
- Maintenance mode temporarily changes the network trust boundary and requires additional oversight.

These boundaries reduce exposure but do not eliminate the possibility of compromise. Additional security testing is required to validate their effectiveness against more advanced threat scenarios.

## Engineering Design Decisions

The architecture of Operation BRAINS reflects a series of engineering decisions intended to balance security, functionality, maintainability, and resource efficiency.

| Design Decision | Rationale | Trade-off |
| --- | --- | --- |
| Dedicated Virtual Machine | Separate AI workloads from the host operating environment. | Additional computing resource consumption. |
| Internal Virtual Network | Reduce external network exposure and restrict communication. | Limited access to external services. |
| Default-Deny Firewall Policies | Explicitly authorize required network communication. | Additional configuration and troubleshooting requirements. |
| Controlled Maintenance Mode | Support software installation and updates without permanent external connectivity. | Temporarily reduced network isolation. |
| Local AI Inference | Maintain local control over data processing and reduce dependency on external AI services. | Limited model selection and performance based on available hardware. |
| Quantized Language Model | Reduce memory requirements and support inference on existing hardware. | Potential reduction in model accuracy and output quality. |
| Containerized Automation Platform | Support reproducible deployment and application resource management. | Additional container security and maintenance requirements. |
| Docker Host Networking | Simplify communication between n8n and the local Ollama API. | Reduced container-level network isolation. |
| Persistent Application Storage | Preserve application data across container recreation. | Requires additional data protection and backup considerations. |
| Least-Privilege Access | Restrict unnecessary user and application permissions. | Increased permission management complexity. |

### Design Philosophy

The initial implementation prioritizes a functional and security-conscious infrastructure foundation over maximum performance or advanced automation capabilities.

Additional functionality will be introduced incrementally, with consideration for its impact on existing security controls, resource consumption, and operational reliability.

## Architectural Limitations

Although the initial infrastructure is operational, several architectural limitations and areas requiring further validation remain.

| Limitation | Potential Impact | Future Consideration |
| --- | --- | --- |
| CPU-Based AI Inference | Increased response latency and limited processing capacity. | Evaluate GPU-accelerated inference. |
| Limited Virtual Machine Resources | Potential resource contention during concurrent workloads. | Conduct resource utilization and scalability testing. |
| Docker Host Networking | Reduced network separation between containerized and guest-level services. | Evaluate alternative container networking configurations. |
| Temporary Maintenance Connectivity | Increased network exposure during maintenance activities. | Implement more granular outbound access restrictions. |
| Single-Host Architecture | Hardware or host failure may interrupt all application services. | Develop backup and recovery procedures. |
| Limited Security Validation | Potential unidentified configuration weaknesses. | Conduct expanded security testing and configuration reviews. |
| AI Output Reliability | Generated responses may contain inaccurate or unsupported information. | Implement deterministic validation and human approval mechanisms. |

### Security Assurance

The current infrastructure represents an initial, functional engineering implementation rather than a fully audited or production-ready environment.

Existing security controls reduce exposure and restrict unnecessary access. However, their effectiveness requires continued testing, monitoring, and evaluation as additional capabilities are introduced.

Future architectural changes will be evaluated against the project's core security, privacy, maintainability, and resource efficiency objectives.
