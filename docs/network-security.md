# Network Security

## Overview

Network security is a foundational component of Operation BRAINS. The infrastructure was designed to minimize network exposure, restrict unauthorized communication, and maintain local control over AI processing.

A defense-in-depth approach was implemented using virtual network segmentation, restrictive firewall policies, routing controls, and secure remote administration.

Rather than relying on a single security mechanism, multiple complementary controls were introduced at the host, hypervisor, and guest operating system levels.

The network security architecture supports two operating modes:

- **Normal Operating Mode:** Restricts external network connectivity while permitting authorized administrative access and local application communication.
- **Maintenance Mode:** Temporarily permits external connectivity for authorized software installation, updates, and dependency management.

This document describes the implemented network security controls, their engineering rationale, validation procedures, and known limitations.

## Network Segmentation

A dedicated Hyper-V internal virtual switch was created to establish a segmented network between the Windows host and Ubuntu virtual machine.

This configuration enables authorized host-to-guest communication without directly connecting the guest to the physical network.

### Virtual Switch Selection

Three Hyper-V virtual switch configurations were considered:

| Switch Type | Connectivity | Suitability |
| --- | --- | --- |
| External | Connects virtual machines to the physical network. | Not selected due to increased network exposure. |
| Internal | Enables communication between the host and connected virtual machines. | Selected to support isolated operation and host-based administration. |
| Private | Enables communication only between connected virtual machines. | Not selected because direct host-to-guest administration was required. |

### Implemented Configuration

- Dedicated internal virtual switch for the AI environment.
- Static IPv4 addressing between the host and guest.
- No direct connection to the physical network during normal operation.
- Restricted host-to-guest administrative communication.
- Separate network configuration for controlled maintenance.

### Security Rationale

The internal virtual switch reduces unnecessary network exposure while preserving administrative access from the Windows host.

However, an internal virtual switch does not independently guarantee network isolation. Host-based routing, network address translation, or configuration changes could introduce unintended connectivity.

Additional routing restrictions and firewall policies were therefore implemented to reinforce the intended network boundary.

## IPv4 and IPv6 Configuration

The guest network configuration was designed to support authorized host-to-guest communication while restricting unintended network access.

NetworkManager was used to manage separate network profiles for normal operation and controlled maintenance.

### Normal Operating Mode

| Configuration | Implemented Setting | Security Rationale |
| --- | --- | --- |
| IPv4 Addressing | Static private IPv4 address | Provides predictable addressing for administrative access. |
| Subnet | Dedicated private subnet | Establishes a separate logical network segment. |
| Default Gateway | Not configured | Prevents ordinary routing to destinations outside the local subnet. |
| IPv6 | Disabled on the isolated network profile | Reduces unintended connectivity through an additional network protocol. |
| IPv4 Forwarding | Disabled | Prevents the guest from acting as an IPv4 router. |
| IPv6 Forwarding | Disabled | Prevents the guest from acting as an IPv6 router. |
| Profile Activation | Automatic | Supports restoration of the intended isolated configuration during normal startup. |

### Maintenance Network Profile

A separate NetworkManager profile was configured to support authorized maintenance activities.

- Dynamic IPv4 configuration using DHCP.
- IPv6 disabled.
- Automatic profile activation disabled.
- Temporary activation through administrative maintenance scripts.
- Restoration of the isolated network profile following maintenance.

### Configuration Validation

The following network conditions were verified during the initial implementation:

- The isolated network profile was active.
- The routing table contained the dedicated local subnet.
- No default IPv4 route was present during normal operation.
- External IPv4 route availability checks returned negative results.
- IPv4 and IPv6 forwarding remained disabled following Docker deployment.

### Security Considerations

The absence of a default gateway is one component of the network isolation strategy rather than a complete security boundary.

Firewall restrictions, virtual network segmentation, and disabled forwarding provide complementary protections against unintended connectivity.

Changes to network profiles, routing tables, or container networking configurations require additional validation to ensure the intended security posture is maintained.

## Guest Firewall Policies

Uncomplicated Firewall (UFW) was implemented within the Ubuntu virtual machine to enforce restrictive network communication policies.

The firewall configuration follows a default-deny approach, requiring necessary network communication to be explicitly authorized.

### Baseline Firewall Configuration

| Policy | Implemented Configuration | Security Rationale |
| --- | --- | --- |
| Inbound Traffic | Default deny | Restricts unauthorized incoming connections. |
| Outbound Traffic | Default deny | Restricts unauthorized external communication. |
| Remote Administration | RDP permitted from the authorized host address | Limits remote administration to the designated management endpoint. |
| Private Network Access | Explicit outbound restrictions for private IPv4 address ranges | Reduces unintended access to other private network resources. |
| Firewall Logging | Enabled | Supports investigation of blocked network communication. |

### Application Network Exposure

Ollama and n8n are configured with localhost-only application interfaces.

External firewall exceptions are not required for communication between these applications because their integration occurs locally within the Ubuntu virtual machine.

This configuration reduces unnecessary application exposure while preserving local AI inference and workflow automation capabilities.

### Temporary Maintenance Rules

During authorized maintenance, temporary firewall rules permit the network communication required for software installation and system updates.

Custom maintenance scripts manage the creation and removal of these temporary permissions.

Following maintenance, the infrastructure returns to its restrictive baseline configuration.

### Firewall Validation

The following conditions were verified during the initial implementation:

- UFW was active with restrictive default policies.
- Authorized RDP communication remained functional.
- Temporary maintenance firewall rules were removed following maintenance.
- Existing UFW policies remained present after Docker deployment.

### Security Considerations

Firewall policies provide an additional layer of protection alongside virtual network segmentation and routing restrictions.

Firewall rule ordering, application binding configurations, and container networking behavior must be considered when evaluating the effectiveness of these controls.

Additional testing is required to independently validate all permitted and prohibited communication paths.

## Host-Based Firewall Controls

Host-based firewall controls were implemented on the Windows host to complement the network security mechanisms configured within the Ubuntu virtual machine.

The host firewall provides an additional layer of defense between the virtualized AI environment and the host operating system.

### Security Objectives

- Reduce unnecessary exposure of host-level services.
- Restrict unauthorized guest-to-host communication.
- Preserve authorized remote administration.
- Reinforce the intended virtual network boundary.
- Reduce reliance on guest-level security controls alone.

### Implemented Approach

Additional host-based firewall restrictions were configured to support the isolated virtual network.

These restrictions complement the guest firewall, virtual switch configuration, and routing policies rather than replacing them.

Authorized administrative communication remains available to support infrastructure management and troubleshooting.

### Defense-in-Depth Strategy

| Security Layer | Responsibility |
| --- | --- |
| Host-Based Firewall | Protects the Windows host against unauthorized network communication. |
| Hyper-V Virtual Switch | Provides logical network segmentation. |
| Guest Firewall | Restricts inbound and outbound guest network traffic. |
| Application Binding | Limits application interfaces to localhost. |

### Validation and Limitations

Authorized host-to-guest remote administration was successfully established following firewall configuration.

However, successful administrative connectivity does not independently demonstrate that all prohibited communication paths are blocked.

Further testing is required to validate the effectiveness of individual host-based firewall restrictions and identify potential unintended communication paths.

## Hyper-V Network Security Controls

Additional network security controls were configured at the Hyper-V virtualization layer to restrict unintended network behavior originating from the Ubuntu virtual machine.

These controls provide protections outside the guest operating system, reducing reliance on guest-level security configurations alone.

### Implemented Security Controls

| Security Control | Configuration | Security Rationale |
| --- | --- | --- |
| DHCP Guard | Enabled | Prevents the virtual machine from sending unauthorized DHCP server messages. |
| Router Guard | Enabled | Blocks unauthorized router advertisements and redirection messages originating from the virtual machine. |
| MAC Address Spoofing | Disabled | Restricts the virtual machine from transmitting traffic using unauthorized source MAC addresses. |
| Virtual Switch Assignment | Dedicated internal virtual switch | Maintains logical separation from the physical network during normal operation. |

### Security Rationale

These controls reduce the ability of the guest operating system to perform unauthorized network infrastructure functions or impersonate other network devices.

Enforcing restrictions at the virtualization layer provides an additional defensive boundary that operates independently of the guest firewall.

This is particularly relevant when introducing AI-powered applications and future automation capabilities that may require additional system permissions.

### Validation and Limitations

The security controls were configured as part of the initial infrastructure hardening process.

Authorized host-to-guest communication remained functional following implementation.

However, dedicated adversarial testing of DHCP Guard, Router Guard, and MAC address spoofing restrictions has not yet been documented.

Further validation is required to evaluate these controls against simulated unauthorized network behavior.

## Secure Remote Administration

Remote Desktop Protocol (RDP) was configured to provide graphical administrative access to the Ubuntu virtual machine from the Windows host.

The remote administration configuration was designed to balance administrative convenience with restricted network exposure.

### Implemented Security Controls

| Security Control | Implemented Configuration | Security Rationale |
| --- | --- | --- |
| Remote Access | GNOME Remote Desktop using RDP | Provides graphical access for authorized administration. |
| Source Restriction | Connections restricted to the designated host address | Reduces exposure to unauthorized network endpoints. |
| Transport Encryption | TLS enabled | Protects remote desktop communication in transit. |
| TLS Certificate | Self-signed certificate generated using OpenSSL | Supports encrypted communication within the local environment. |
| Device Redirection | Unnecessary redirection features restricted | Reduces unintended resource sharing between the host and guest. |
| Administrative Access | Hyper-V console available | Provides an alternative management method if remote connectivity fails. |

### Certificate Configuration

A self-signed TLS certificate was generated using OpenSSL and configured for the remote desktop service.

Subject Alternative Names (SANs) were included to support endpoint identification using the configured hostname and IP address.

Although TLS provides encrypted communication, proper certificate trust and endpoint verification remain necessary to establish confidence in the identity of the remote system.

### Administrative Access Strategy

Remote desktop access is restricted through the guest firewall and dedicated virtual network configuration.

The Hyper-V console provides an alternative administrative access method for troubleshooting network configuration changes or recovering from remote desktop connectivity failures.

This approach allows restrictive network policies to be maintained without relying exclusively on network-based administration.

### Validation and Limitations

The following conditions were verified during implementation:

- Successful RDP connectivity from the Windows host.
- Installation and configuration of the TLS certificate.
- Continued remote administration under restrictive guest firewall policies.
- Availability of Hyper-V console access for troubleshooting.

Additional validation is required to assess certificate trust, endpoint identity verification, clipboard sharing, and device redirection restrictions.

Remote desktop access remains an authorized management channel and should not be considered a complete security boundary.

## Docker Network Security

Docker was introduced to support containerized workflow automation within the Ubuntu virtual machine.

Because Docker can modify firewall rules, enable packet forwarding, and establish additional network interfaces, its default networking behavior was reviewed before deploying containerized applications.

The objective was to preserve the existing network security posture while supporting local application integration.

### Docker Daemon Configuration

| Configuration | Implemented Setting | Security Rationale |
| --- | --- | --- |
| Default Bridge Network | Disabled | Prevents the automatic creation of an unnecessary container bridge. |
| Docker-Managed IPv4 Firewall Rules | Disabled | Reduces unintended modifications to existing firewall policies. |
| Docker-Managed IPv6 Firewall Rules | Disabled | Reduces unintended IPv6 firewall modifications. |
| IP Forwarding | Disabled | Prevents the guest from forwarding network traffic between interfaces. |
| IP Masquerading | Disabled | Prevents Docker-managed source address translation. |

### Container Networking Strategy

The n8n container was configured to use host networking within the Ubuntu virtual machine.

This configuration allows n8n to communicate directly with the locally hosted Ollama API without requiring additional container bridge networks or externally published application ports.

Both application interfaces are restricted to localhost.

In this context, host networking refers to the Ubuntu virtual machine's network namespace rather than the physical Windows host.

### Engineering Trade-Offs

Host networking simplifies local application integration but reduces network isolation between the container and the Ubuntu guest operating system.

Consequently, this configuration should not be considered equivalent to an independently segmented container network.

Additional container hardening controls were implemented to reduce unnecessary privileges and limit resource consumption.

The virtual machine remains the primary isolation boundary between the AI automation environment and the Windows host.

### Configuration Validation

The following conditions were verified following Docker deployment:

- UFW remained active.
- Existing guest firewall rules remained present.
- IPv4 and IPv6 forwarding remained disabled.
- The default Docker bridge interface was absent.
- Docker socket permissions remained restricted.
- n8n successfully communicated with the local Ollama API.
- Application interfaces were configured for localhost-only access.

### Security Considerations

Disabling Docker-managed firewall rules places greater responsibility on the administrator to maintain appropriate network security policies.

Future container deployments must be reviewed to ensure they do not introduce unintended network exposure or weaken existing security controls.

Additional container-level network testing is required to independently validate prohibited communication paths and evaluate the limitations of host networking.

## Network Security Testing and Validation

Initial validation was performed throughout the infrastructure deployment process to confirm that security configurations remained consistent with the intended network architecture.

Validation focused on configuration integrity, authorized connectivity, routing restrictions, maintenance procedures, and local application communication.

### Validation Results

| Validation Objective | Validation Method | Result |
| --- | --- | --- |
| Virtual Network Segmentation | Review virtual switch assignment | Confirmed |
| Static IPv4 Configuration | Inspect guest network configuration | Confirmed |
| Default Gateway Restriction | Inspect IPv4 routing table | No default route present |
| External IPv4 Routing | Check external route availability | No external route available |
| Guest Firewall Status | Inspect UFW status and policies | Active |
| Authorized Remote Administration | Establish RDP connection from Windows host | Successful |
| Alternative Administrative Access | Access guest through Hyper-V console | Successful |
| Maintenance Connectivity | Activate maintenance profile and temporary firewall permissions | Successful |
| Maintenance Rule Cleanup | Inspect firewall rules following maintenance | Temporary rules removed |
| Network Isolation Restoration | Inspect routing configuration following maintenance | Confirmed |
| Docker Firewall Compatibility | Inspect UFW status and existing rules after deployment | Baseline rules remained present |
| IP Forwarding Restrictions | Inspect IPv4 and IPv6 forwarding settings | Disabled |
| Docker Bridge Configuration | Inspect available network interfaces | Default bridge absent |
| Local Application Integration | Execute API requests between n8n and Ollama | Successful |

### Validation Methodology

Validation was performed incrementally as new infrastructure components were introduced.

Existing security configurations were reviewed following significant changes, particularly after Docker installation and maintenance operations.

This approach helped identify potential configuration conflicts while preserving authorized administrative and application functionality.

### Outstanding Security Testing

The following areas require additional validation:

- Unauthorized guest-to-host connection attempts.
- Independent verification of host-based firewall restrictions.
- Adversarial testing of Hyper-V network security controls.
- Container-level outbound connectivity restrictions.
- Application accessibility from unauthorized network endpoints.
- RDP certificate trust and endpoint identity verification.
- Clipboard and device redirection restrictions.
- Maintenance script failure handling and rollback behavior.

### Validation Scope

The completed validation represents an initial infrastructure security assessment rather than a comprehensive penetration test or independent security audit.

Successful configuration checks and authorized connectivity tests establish a baseline for future security testing but do not guarantee the absence of vulnerabilities or unintended communication paths.

## Network Security Testing and Validation

Initial validation was performed throughout the infrastructure deployment process to confirm that security configurations remained consistent with the intended network architecture.

Validation focused on configuration integrity, authorized connectivity, routing restrictions, maintenance procedures, and local application communication.

### Validation Results

| Validation Objective | Validation Method | Result |
| --- | --- | --- |
| Virtual Network Segmentation | Review virtual switch assignment | Confirmed |
| Static IPv4 Configuration | Inspect guest network configuration | Confirmed |
| Default Gateway Restriction | Inspect IPv4 routing table | No default route present |
| External IPv4 Routing | Check external route availability | No external route available |
| Guest Firewall Status | Inspect UFW status and policies | Active |
| Authorized Remote Administration | Establish RDP connection from Windows host | Successful |
| Alternative Administrative Access | Access guest through Hyper-V console | Successful |
| Maintenance Connectivity | Activate maintenance profile and temporary firewall permissions | Successful |
| Maintenance Rule Cleanup | Inspect firewall rules following maintenance | Temporary rules removed |
| Network Isolation Restoration | Inspect routing configuration following maintenance | Confirmed |
| Docker Firewall Compatibility | Inspect UFW status and existing rules after deployment | Baseline rules remained present |
| IP Forwarding Restrictions | Inspect IPv4 and IPv6 forwarding settings | Disabled |
| Docker Bridge Configuration | Inspect available network interfaces | Default bridge absent |
| Local Application Integration | Execute API requests between n8n and Ollama | Successful |

### Validation Methodology

Validation was performed incrementally as new infrastructure components were introduced.

Existing security configurations were reviewed following significant changes, particularly after Docker installation and maintenance operations.

This approach helped identify potential configuration conflicts while preserving authorized administrative and application functionality.

### Outstanding Security Testing

The following areas require additional validation:

- Unauthorized guest-to-host connection attempts.
- Independent verification of host-based firewall restrictions.
- Adversarial testing of Hyper-V network security controls.
- Container-level outbound connectivity restrictions.
- Application accessibility from unauthorized network endpoints.
- RDP certificate trust and endpoint identity verification.
- Clipboard and device redirection restrictions.
- Maintenance script failure handling and rollback behavior.

### Validation Scope

The completed validation represents an initial infrastructure security assessment rather than a comprehensive penetration test or independent security audit.

Successful configuration checks and authorized connectivity tests establish a baseline for future security testing but do not guarantee the absence of vulnerabilities or unintended communication paths.

## Known Limitations and Future Improvements

The current network security architecture establishes a restrictive baseline for locally hosted AI infrastructure.

However, several limitations and opportunities for improvement remain. These considerations will guide future infrastructure development and security validation.

### Known Limitations

| Limitation | Security Implication |
| --- | --- |
| Internal Virtual Switch | Logical segmentation does not provide physical isolation or guarantee the absence of unintended routing. |
| Host Networking | Reduces network isolation between the n8n container and the Ubuntu guest. |
| Maintenance Connectivity | Temporarily increases network exposure during authorized maintenance. |
| Self-Signed TLS Certificate | Requires explicit certificate trust and endpoint identity verification. |
| Administrative Access | Authorized remote desktop and console access remain trusted management channels. |
| Host Dependency | The infrastructure depends on the security and integrity of the Windows host and hypervisor. |
| Limited Security Testing | Initial validation does not establish comprehensive resistance to adversarial activity. |

### Future Security Improvements

- Develop a repeatable network security testing procedure.
- Independently validate host-based firewall restrictions.
- Perform adversarial testing of Hyper-V network security controls.
- Evaluate alternative container networking architectures.
- Restrict maintenance connectivity to approved destinations where practical.
- Improve maintenance script failure handling and rollback validation.
- Strengthen remote desktop certificate trust and verification.
- Review clipboard sharing and device redirection configurations.
- Evaluate centralized security logging and network monitoring.
- Establish configuration integrity checks following infrastructure changes.

### Continuous Security Improvement

Network security will remain an ongoing engineering responsibility as Operation BRAINS evolves.

New applications, automation workflows, and AI capabilities will require security reviews to identify changes in network exposure, privilege requirements, and trust boundaries.

Future improvements will prioritize maintaining local control, minimizing unnecessary connectivity, enforcing least privilege, and validating the effectiveness of implemented security controls.

The current implementation represents a security-focused experimental environment rather than a fully audited, production-ready infrastructure.
