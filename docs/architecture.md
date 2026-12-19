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
