# Network Security

## Overview

Network security is a foundational component of Operation BRAINS. The infrastructure was designed to minimize network exposure, restrict unauthorized communication, and maintain local control over AI processing.

A defense-in-depth approach was implemented using virtual network segmentation, restrictive firewall policies, routing controls, and secure remote administration.

Rather than relying on a single security mechanism, multiple complementary controls were introduced at the host, hypervisor, and guest operating system levels.

The network security architecture supports two operating modes:

- **Normal Operating Mode:** Restricts external network connectivity while permitting authorized administrative access and local application communication.
- **Maintenance Mode:** Temporarily permits external connectivity for authorized software installation, updates, and dependency management.

This document describes the implemented network security controls, their engineering rationale, validation procedures, and known limitations.
