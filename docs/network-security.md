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
