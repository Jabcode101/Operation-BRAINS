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
