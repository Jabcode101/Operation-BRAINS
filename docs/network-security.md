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
