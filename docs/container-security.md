# Container Security

## Overview

Operation BRAINS utilizes containerization to deploy and manage its workflow automation platform within a dedicated, security-focused Linux virtual environment.

Docker provides application packaging, dependency management, process isolation, resource management, and persistent storage capabilities.

The container infrastructure was designed to complement the established virtualization, network security, and operating system hardening controls.

Rather than relying exclusively on default container configurations, the implementation incorporates deliberate security restrictions intended to reduce unnecessary privileges, network exposure, and computational resource contention.

### Engineering Objectives

The container infrastructure was designed around the following objectives:

- Minimize unnecessary container privileges.
- Restrict application network exposure.
- Preserve established guest firewall policies.
- Reduce unnecessary Docker networking functionality.
- Prevent unnecessary privilege escalation.
- Establish reproducible container deployments.
- Maintain persistent application data.
- Restrict computational resource consumption.
- Support controlled application maintenance.
- Establish a foundation for future secure automation.

### Technologies Used

| Technology | Responsibility |
| --- | --- |
| Docker Engine | Container runtime and management. |
| Docker Compose | Declarative container configuration and deployment. |
| Linux Namespaces | Operating system-level resource isolation. |
| Control Groups | Computational resource management. |
| Linux Capabilities | Granular privilege management. |
| UFW | Guest operating system firewall enforcement. |
| AppArmor | Operating system mandatory access control. |
| n8n | Workflow automation platform. |
| Docker Volumes | Persistent application storage. |
| Ollama | Local language model inference runtime. |

### Security Architecture

The containerized workflow automation platform operates within the dedicated Ubuntu virtual machine.

The architecture combines multiple complementary security layers:

| Security Layer | Responsibility |
| --- | --- |
| Hypervisor | Virtual machine separation. |
| Virtual Networking | Infrastructure communication boundaries. |
| Guest Firewall | Network traffic restrictions. |
| Operating System Hardening | Reduction of operating system attack surface. |
| Docker Daemon Configuration | Container runtime and networking restrictions. |
| Container Configuration | Application privilege and resource restrictions. |
| Application Security | Workflow execution and data processing controls. |

The container security architecture follows defense-in-depth and least-privilege principles.

### Initial Implementation

The initial container deployment incorporates:

- Hardened Docker daemon configuration.
- Restricted Docker networking functionality.
- Non-root application execution.
- Linux capability restrictions.
- Privilege escalation restrictions.
- Container image digest pinning.
- CPU and memory resource limits.
- Loopback-bound application accessibility.
- Persistent application storage.
- Local integration with the Ollama inference runtime.

The application does not require privileged container execution or direct access to the Docker management socket.

### Security Trade-offs

The initial deployment utilizes host networking to enable communication between the containerized workflow automation platform and the locally hosted inference runtime.

Although this configuration simplifies local application integration, it reduces network namespace separation between the container and guest operating system.

Complementary security controls are therefore necessary to reduce the associated risks.

### Current Implementation Status

The initial container deployment successfully demonstrates local workflow execution and communication with the language model inference runtime.

## Docker Architecture and Container Isolation

Operation BRAINS utilizes Docker to provide a modular application execution environment for its workflow automation platform.

The container architecture relies on Linux kernel isolation mechanisms, resource management capabilities, and restricted application privileges.

### Docker Architecture

Docker utilizes a client-server architecture in which administrative tools communicate with the Docker daemon through its management API.

| Component | Responsibility |
| --- | --- |
| Docker CLI | Administrative command execution. |
| Docker Compose | Declarative application deployment. |
| Docker API | Communication with the Docker daemon. |
| Docker Daemon | Container, image, network, and volume management. |
| containerd | Container lifecycle management. |
| runc | Low-level container creation and execution. |
| Linux Kernel | Process isolation and resource management. |

Docker Compose enables application configuration to be defined declaratively, supporting consistent deployment and controlled configuration changes.

### Logical Container Architecture

    Windows Host
        |
        Hyper-V
        |
        Ubuntu Virtual Machine
            |
            Linux Kernel
                |
                Docker Engine
                    |
                    n8n Container
                        |
                        Persistent Application Storage

The containerized application operates within the dedicated virtual machine and shares the guest operating system's Linux kernel.

The virtualization and containerization layers provide complementary isolation mechanisms.

### Linux Namespace Isolation

Linux namespaces restrict the visibility of operating system resources available to processes.

Relevant namespace types include:

| Namespace | Isolation Responsibility |
| --- | --- |
| PID | Process identifiers and process visibility. |
| NET | Network interfaces, routing tables, and network resources. |
| MNT | Filesystem mount points. |
| UTS | Hostname and domain name information. |
| IPC | Interprocess communication resources. |
| USER | User and group identifier mappings. |
| CGROUP | Control group hierarchy visibility. |
| TIME | Certain system clock offsets. |

The effective namespace configuration depends on the container runtime and deployment settings.

The current n8n deployment utilizes host networking and therefore shares the guest operating system's network namespace.

Independent isolation of every available namespace has not been comprehensively validated.

### Control Groups

Linux control groups, commonly referred to as cgroups, provide mechanisms for managing and accounting for computational resource consumption.

Control groups can support restrictions involving:

- CPU utilization.
- Memory consumption.
- Storage input and output.
- Process creation.
- Resource accounting.

The current container deployment incorporates CPU and memory restrictions to reduce unnecessary resource contention within the virtual machine.

These restrictions complement the resource-conscious configuration of the local inference runtime.

### Container Management Interface

The Docker daemon provides a privileged management interface through which authorized applications and administrators can manage container infrastructure.

Unrestricted access to a rootful Docker daemon may provide extensive control over the underlying operating system.

Potential risks associated with unauthorized Docker management access include:

- Unauthorized container creation.
- Privileged container execution.
- Sensitive filesystem access.
- Container configuration modification.
- Application disruption.
- Operating system compromise.

The initial implementation restricts Docker socket access and does not mount the Docker management socket within the n8n container.

This configuration reduces unnecessary application access to container management functionality.

### Shared Kernel Security Considerations

Containers share the underlying operating system kernel rather than operating through independent guest kernels.

Consequently, container isolation does not provide the same security boundary as hardware-assisted virtualization.

Relevant security considerations include:

- Linux kernel vulnerabilities.
- Container runtime vulnerabilities.
- Container escape risks.
- Excessive application privileges.
- Unsafe filesystem mounts.
- Unauthorized management interface access.
- Shared resource contention.

Deploying the container infrastructure within a dedicated virtual machine provides an additional infrastructure separation layer.

However, this architecture does not eliminate the possibility of container or virtual machine compromise.

### Security Design Decisions

| Design Decision | Engineering Rationale |
| --- | --- |
| Docker deployment within a dedicated VM | Establish additional infrastructure separation. |
| Declarative container configuration | Improve deployment consistency and maintainability. |
| Restricted Docker socket access | Reduce unauthorized management capabilities. |
| No Docker socket mounted within n8n | Prevent unnecessary direct access to the Docker management API. |
| CPU and memory restrictions | Reduce computational resource contention. |
| Host networking | Enable local inference API communication while accepting reduced network namespace isolation. |
| Complementary operating system controls | Reduce reliance on container isolation alone. |

### Validation Limitations

The initial deployment demonstrates successful container execution and local application integration.

Comprehensive namespace inspection, container escape testing, control group enforcement testing, and container runtime security auditing remain future engineering objectives.

## Docker Daemon Hardening

Operation BRAINS incorporates Docker daemon configuration restrictions intended to preserve the established network security architecture and minimize unnecessary container networking functionality.

The daemon configuration was modified to align with the infrastructure's restricted communication requirements.

### Default Docker Networking Behavior

Docker normally manages networking functionality to support container communication, network address translation, and published application ports.

Depending on the deployment configuration, Docker may automatically modify Linux packet-filtering rules and enable network forwarding capabilities.

These behaviors provide useful functionality for conventional container deployments but require additional consideration within restricted network environments.

### Firewall Integration Considerations

The guest operating system utilizes UFW to manage restrictive network security policies.

Docker-managed firewall rules can interact with existing operating system firewall configurations.

Under certain networking configurations, published container ports may traverse packet-filtering paths that are not governed by conventional UFW input filtering rules.

The daemon configuration was therefore restricted to reduce unnecessary Docker-managed networking behavior.

### Docker Daemon Configuration

The Docker daemon configuration incorporates the following networking restrictions.

| Configuration Parameter | Configured Value | Engineering Objective |
| --- | --- | --- |
| bridge | none | Disable the default Docker bridge network. |
| iptables | false | Disable Docker-managed IPv4 firewall rules. |
| ip6tables | false | Disable Docker-managed IPv6 firewall rules. |
| ip-forward | false | Prevent Docker from automatically enabling IP forwarding. |
| ip-masq | false | Disable Docker-managed IP masquerading. |

These settings reflect the requirements of the current application architecture.

They are not intended as universally applicable Docker security recommendations.

### Configuration Representation

The following sanitized configuration excerpt represents the implemented networking restrictions.

    {
      "bridge": "none",
      "iptables": false,
      "ip6tables": false,
      "ip-forward": false,
      "ip-masq": false
    }

Docker daemon configuration is managed through the standard Linux configuration location:

    /etc/docker/daemon.json

Configuration changes should be reviewed and validated before restarting the Docker service.

### Default Bridge Restrictions

Docker normally creates a default bridge network to facilitate container communication.

The default bridge was disabled because the initial application deployment does not require conventional bridge-based networking.

This decision reduces unnecessary networking functionality within the current architecture.

Disabling the default bridge does not independently prevent the creation of additional Docker networks.

### IP Forwarding Restrictions

IP forwarding enables an operating system to route network packets between interfaces.

The Docker daemon was configured not to automatically enable IP forwarding.

Operating system-level forwarding restrictions provide complementary protection.

Relevant kernel parameters include:

    net.ipv4.ip_forward

    net.ipv6.conf.all.forwarding

Disabling Docker-managed forwarding does not independently guarantee that operating system forwarding is disabled.

The effective kernel configuration must also be verified.

### IP Masquerading Restrictions

IP masquerading enables source network address translation for applicable container networking configurations.

The current deployment does not require Docker-managed IP masquerading.

Disabling this functionality reduces unnecessary automatic network address translation within the established architecture.

This configuration does not independently prevent outbound network communication.

### Docker Management Interface Security

The Docker management interface represents a privileged administrative boundary.

The initial implementation restricts access to the Docker management socket and does not expose that socket to the workflow automation container.

Administrative access should remain limited to authorized users and processes.

Comprehensive auditing of Docker daemon access permissions remains a future improvement.

### Configuration Validation

Initial validation included inspection of:

- Docker service availability.
- Default bridge network absence.
- Operating system forwarding configuration.
- Guest firewall status.
- Existing guest firewall rules.
- Docker socket permissions.
- Successful application execution following configuration changes.

Relevant administrative inspection commands include:

    systemctl status docker

    docker network ls

    sysctl net.ipv4.ip_forward

    sysctl net.ipv6.conf.all.forwarding

    sudo ufw status verbose

    ls -l /var/run/docker.sock

These commands support configuration inspection but do not independently establish comprehensive security assurance.

### Architectural Trade-offs

Disabling Docker-managed networking functionality introduces operational limitations.

Potential limitations include:

- Reduced compatibility with conventional bridge networking.
- Loss of automatic Docker-managed firewall protections.
- Increased administrative responsibility for network security.
- Additional configuration requirements for future container deployments.
- Potential application compatibility issues.

Future changes to the container networking architecture must account for these restrictions.

### Security Design Rationale

The daemon configuration prioritizes minimizing unnecessary networking functionality while preserving the requirements of the initial application deployment.

The implementation relies on complementary virtual networking restrictions, operating system firewall policies, kernel configuration, and application-level controls.

Comprehensive packet-filtering analysis, firewall regression testing, and alternative Docker networking evaluation remain future engineering objectives.
The implementation establishes a functional foundation for controlled AI-assisted automation.

Comprehensive container security auditing, adversarial testing, and production-level security validation remain future engineering objectives.

## Container Networking and Security Trade-offs

Operation BRAINS utilizes Docker host networking to enable communication between the containerized workflow automation platform and the locally hosted language model inference runtime.

The networking architecture was selected to accommodate local application integration while preserving the established virtual machine network restrictions.

### Docker Networking Modes

Docker supports multiple networking architectures with different operational and security characteristics.

| Network Mode | Description |
| --- | --- |
| Bridge | Provides a separate virtual network for container communication. |
| Host | Shares the underlying host network namespace. |
| None | Removes external network connectivity from the container. |
| Macvlan | Enables containers to appear as separate network devices. |
| Overlay | Supports distributed container networking across multiple hosts. |
| IPvlan | Provides container connectivity through an underlying network interface. |

The appropriate networking mode depends on application requirements, infrastructure architecture, and security objectives.

### Host Networking Implementation

The initial n8n deployment utilizes Docker host networking.

The Docker host in this architecture is the dedicated Ubuntu virtual machine rather than the physical Windows host.

This configuration allows the containerized application to share the guest operating system's network namespace.

A representative Docker Compose configuration is:

    network_mode: host

Host networking does not require conventional Docker bridge networking or container port publishing.

### Local Application Communication

The workflow automation platform and inference runtime communicate through the guest operating system's loopback interface.

| Application | Listening Interface | Port |
| --- | --- | --- |
| Ollama | Loopback | Deployment-specific |
| n8n | Loopback | Deployment-specific |

The application integration utilizes local HTTP communication without requiring the inference runtime to listen on an external network interface.

### Logical Communication Architecture

    Ubuntu Virtual Machine
        |
        Shared Network Namespace
            |
            +-- n8n Workflow Automation
            |       Local Loopback Endpoint
            |
            +-- Ollama Inference API
                    Local Loopback Endpoint

The workflow automation platform submits inference requests directly to the local Ollama API.

### Loopback Interface Restrictions

Both application services are configured to listen on the IPv4 loopback interface.

Loopback binding reduces direct accessibility through external network interfaces.

However, loopback binding does not independently provide:

- Application authentication.
- Application authorization.
- Isolation between local processes.
- Protection against compromised local applications.
- Protection against unauthorized local API requests.

Local application communication must therefore remain subject to appropriate security considerations.

### Host Networking Security Risks

Host networking reduces network namespace separation between the container and guest operating system.

Potential security implications include:

- Increased visibility of guest network resources.
- Access to other locally accessible services.
- Reduced network-level separation between applications.
- Potential application port conflicts.
- Increased reliance on guest firewall policies.
- Reduced flexibility for independent container network restrictions.

Host networking does not automatically grant privileged container execution or unrestricted administrative access to the guest operating system.

Other container isolation and privilege restrictions remain relevant.

### Complementary Security Controls

The current networking architecture relies on multiple complementary security controls.

| Security Control | Responsibility |
| --- | --- |
| Hyper-V Internal Networking | Restrict virtual machine network connectivity. |
| Guest Firewall | Enforce operating system network policies. |
| Restricted Routing Configuration | Reduce external network accessibility. |
| Loopback Service Binding | Reduce direct external application exposure. |
| Non-Root Execution | Restrict application privileges. |
| Linux Capability Restrictions | Reduce privileged application operations. |
| No-New-Privileges | Restrict privilege acquisition during execution. |
| Restricted Docker Socket Access | Reduce unauthorized container management capabilities. |

These controls reduce specific risks but do not restore the network namespace isolation removed by host networking.

### Network Security During Maintenance

The virtual machine utilizes separate normal and maintenance operating modes.

During controlled maintenance operations, temporary network connectivity may be established for authorized software acquisition and updates.

Because the n8n container shares the guest network namespace, changes to guest network connectivity may also affect the container's potential network accessibility.

Application-specific outbound restrictions and container behavior during maintenance require additional validation.

### Initial Networking Validation

The initial implementation successfully demonstrated:

- Container execution using host networking.
- Local n8n service availability.
- Local Ollama API accessibility.
- Successful model discovery requests.
- Successful inference requests.
- Application integration without conventional Docker bridge networking.

Relevant administrative inspection commands include:

    docker network ls

    docker inspect <container-name>

    ss -lntp

    ip route

    sudo ufw status verbose

These commands support inspection of container networking, listening services, routing configuration, and guest firewall policies.

Comprehensive container-specific network security testing remains outstanding.

### Alternative Networking Architectures

Future infrastructure development may evaluate alternative networking configurations.

Potential approaches include:

- Dedicated application bridge networks.
- Explicit inter-service firewall policies.
- Restricted inference API proxies.
- Application-specific network namespaces.
- Authenticated local API communication.
- Independently controlled container egress.
- Segmented container communication architectures.

Alternative architectures should be evaluated against security requirements, operational complexity, and application compatibility.

### Engineering Rationale

Host networking was selected to simplify initial local application integration without requiring unnecessary external inference API exposure.

The implementation accepts reduced container network isolation as an explicit architectural trade-off.

Future networking improvements should prioritize stronger application separation, independently enforceable communication policies, and measurable security assurance.

## Linux Capabilities and Privilege Restrictions

Operation BRAINS incorporates container-level privilege restrictions to reduce unnecessary administrative capabilities within the workflow automation environment.

The implementation follows least-privilege principles by limiting application execution privileges to those required for the initial workload.

### Non-Root Container Execution

The n8n application operates as a non-root user within the container environment.

Non-root execution reduces unnecessary administrative privileges and limits certain privileged operating system operations.

Potential security benefits include:

- Reduced administrative access.
- Reduced unauthorized filesystem modification.
- Reduced access to privileged operating system functionality.
- Reduced impact of certain application vulnerabilities.
- Improved alignment with least-privilege principles.

Non-root execution does not independently prevent application compromise, unauthorized access to application data, or container escape vulnerabilities.

### Linux Capabilities

Linux capabilities divide traditional root privileges into more granular permissions.

Relevant Linux capabilities include:

| Capability | Responsibility |
| --- | --- |
| CAP_NET_ADMIN | Administrative network operations. |
| CAP_NET_RAW | Raw and packet socket operations. |
| CAP_SYS_ADMIN | Broad system administration functionality. |
| CAP_CHOWN | File ownership modification. |
| CAP_DAC_OVERRIDE | Bypassing certain discretionary access controls. |
| CAP_SYS_PTRACE | Privileged process inspection and tracing. |
| CAP_NET_BIND_SERVICE | Binding to privileged network ports. |

Container applications should retain only the capabilities required for their intended functionality.

### Capability Restrictions

The initial n8n deployment incorporates Linux capability restrictions to reduce unnecessary privileged operations.

A representative Docker Compose configuration is:

    cap_drop:
      - ALL

Capability dropping reduces the privileged operations available to container processes.

The initial workflow automation workload successfully operates without requiring additional administrative capabilities.

### Privilege Acquisition Restrictions

The container configuration incorporates the Linux no-new-privileges security restriction.

A representative Docker Compose configuration is:

    security_opt:
      - no-new-privileges:true

This restriction prevents processes from acquiring additional privileges through executable mechanisms such as setuid programs and file capabilities.

The restriction complements non-root execution and capability dropping.

It does not independently prevent every form of privilege escalation or remove privileges already possessed by a process.

### Privileged Container Restrictions

The n8n deployment does not require privileged container execution.

Privileged containers receive substantially expanded access to underlying operating system functionality and devices.

Avoiding privileged execution reduces unnecessary exposure to sensitive guest operating system resources.

### Docker Socket Restrictions

The Docker management socket is not mounted within the n8n container.

This prevents unnecessary direct access to the Docker management interface through a mounted socket.

Unrestricted access to a rootful Docker daemon could provide extensive administrative control over the guest operating system.

### Complementary Privilege Controls

| Security Control | Security Objective |
| --- | --- |
| Non-Root Execution | Reduce application execution privileges. |
| Capability Dropping | Remove unnecessary privileged operations. |
| No-New-Privileges | Restrict privilege acquisition through program execution. |
| Non-Privileged Container | Avoid expanded operating system and device access. |
| Docker Socket Restrictions | Reduce unauthorized container management capabilities. |
| Virtual Machine Separation | Establish an additional infrastructure security boundary. |

These controls provide complementary protections against different privilege-related risks.

### Configuration Validation

Relevant administrative inspection commands include:

    docker inspect <container-name>

    docker exec <container-name> id

    docker exec <container-name> cat /proc/1/status

Relevant process status fields include:

- Uid
- Gid
- CapInh
- CapPrm
- CapEff
- CapBnd
- CapAmb
- NoNewPrivs

These fields provide visibility into process identity, capability sets, and privilege acquisition restrictions.

Comprehensive inspection of effective process privileges remains an additional validation objective.

### Security Limitations

Container privilege restrictions do not independently prevent:

- Application-level vulnerabilities.
- Unauthorized access to application-owned data.
- Linux kernel vulnerabilities.
- Container runtime vulnerabilities.
- Unsafe application configurations.
- Container escape vulnerabilities.
- Resource exhaustion.
- Malicious workflow execution within permitted privileges.

Additional application security, operating system hardening, network restrictions, and security testing remain necessary.

### Future Improvements

- Audit effective container process capabilities.
- Validate process identity and group membership.
- Evaluate application-specific AppArmor confinement.
- Review effective seccomp restrictions.
- Audit filesystem access permissions.
- Evaluate read-only container filesystem configurations.
- Evaluate user namespace isolation.
- Conduct controlled privilege escalation resistance testing.

### Engineering Rationale

The container privilege configuration prioritizes minimizing unnecessary administrative capabilities while maintaining the functionality required for local workflow automation.

The successful integration between n8n and Ollama demonstrates that the initial application workload does not require privileged container execution.

Additional security testing is required to establish stronger assurance regarding the effectiveness of the implemented privilege restrictions.

## Container Image and Supply Chain Security

Operation BRAINS incorporates container image version control and integrity-focused deployment practices to reduce unexpected software changes and improve deployment reproducibility.

The initial implementation utilizes a digest-pinned container image rather than relying exclusively on mutable image tags.

### Container Image Architecture

Container images provide packaged application environments containing software, dependencies, libraries, and configuration information.

Docker utilizes these images to create container instances.

The security of a containerized application depends partly on the trustworthiness of its underlying image and associated software dependencies.

### Image Tags and Digests

Container images can be referenced using human-readable tags or cryptographic content digests.

| Reference Type | Characteristics |
| --- | --- |
| Mutable Tag | Human-readable reference that may point to different image content over time. |
| Version Tag | Version-specific reference that may still be reassigned. |
| Cryptographic Digest | Content-addressed reference identifying a specific image manifest or image index. |

Digest-based references improve deployment consistency by identifying specific image content.

### Image Digest Pinning

The initial n8n deployment utilizes SHA-256 digest pinning.

A representative Docker Compose configuration is:

    image: n8nio/n8n@sha256:<image-digest>

The digest placeholder represents the specific image reference selected during deployment.

Image digest pinning supports:

- Reproducible image selection.
- Controlled application version changes.
- Reduced unexpected image replacement.
- Improved configuration auditing.
- Consistent image identification.
- Controlled software maintenance.

Digest pinning does not independently establish publisher authenticity or guarantee that an image is free of vulnerabilities.

### Cryptographic Integrity

SHA-256 is a cryptographic hash function that produces a 256-bit digest.

Docker utilizes content digests to identify and verify image manifests and associated content.

Cryptographic integrity verification supports detection of unexpected content modifications.

However, integrity verification depends on obtaining the expected digest through an appropriately trusted mechanism.

A valid digest does not independently establish that the referenced software is safe.

### Software Supply Chain Risks

Containerized applications depend on multiple components throughout the software supply chain.

Potential risks include:

- Compromised software publishers.
- Malicious container images.
- Vulnerable application dependencies.
- Compromised build environments.
- Unauthorized image replacement.
- Outdated operating system packages.
- Compromised distribution infrastructure.
- Unverified software provenance.

Container image security requires consideration of both the image artifact and the processes through which it was produced and distributed.

### Controlled Image Updates

Digest pinning prevents a deployment from automatically selecting different image content through a mutable tag.

Future image updates should follow a controlled maintenance process.

A proposed update lifecycle includes:

1. Identify an appropriate application release.
2. Review release notes and security advisories.
3. Evaluate publisher authenticity.
4. Obtain the intended image digest.
5. Assess known software vulnerabilities.
6. Back up persistent application data.
7. Update the container configuration.
8. Deploy the selected image.
9. Validate application functionality.
10. Revalidate relevant security controls.
11. Document the configuration change.

This lifecycle represents a proposed maintenance procedure rather than a comprehensively tested update process.

### Image Inspection

Relevant administrative inspection commands include:

    docker image ls

    docker image inspect <image-reference>

    docker image ls --digests

    docker inspect <container-name>

These commands support inspection of locally available images, image identifiers, repository digests, and deployed container configurations.

Image inspection does not independently establish software authenticity or vulnerability status.

### Vulnerability Management

Container images may contain vulnerable operating system packages, application dependencies, and supporting libraries.

Future vulnerability management capabilities may include:

- Container image vulnerability scanning.
- Dependency inventory management.
- Software bill of materials generation.
- Security advisory monitoring.
- Vulnerability prioritization.
- Controlled image replacement.
- Remediation validation.

Comprehensive container image vulnerability scanning has not yet been completed.

### Software Provenance and Authenticity

Additional supply chain security improvements may include:

- Publisher signature verification.
- Container image signature verification.
- Software provenance assessment.
- Trusted registry policies.
- Software bill of materials verification.
- Build attestation evaluation.
- Approved image inventories.

These mechanisms would provide additional assurance beyond content integrity and digest pinning.

### Security Trade-offs

Digest pinning improves deployment reproducibility but introduces additional maintenance responsibilities.

Potential limitations include:

- Continued use of outdated image versions.
- Delayed adoption of security patches.
- Manual image reference updates.
- Additional compatibility testing requirements.
- Potential application data migration requirements.

A pinned image should not be considered permanently secure.

Regular vulnerability assessment and controlled maintenance remain necessary.

### Engineering Rationale

The initial implementation prioritizes controlled image selection and reproducible deployment configuration.

Digest pinning reduces unexpected image changes while supporting deliberate software maintenance decisions.

Comprehensive vulnerability scanning, image signature verification, software provenance assessment, and update lifecycle validation remain future engineering objectives.

## Persistent Storage and Data Protection

Operation BRAINS utilizes persistent container storage to maintain application data independently of the workflow automation container's lifecycle.

The storage architecture supports controlled application maintenance, container recreation, and future infrastructure expansion.

### Container Storage Architecture

Docker containers utilize writable filesystem layers to support application execution.

Data stored exclusively within a container's writable layer may be lost when the container is removed.

Persistent storage mechanisms allow application data to remain available independently of individual container instances.

### Docker Storage Mechanisms

| Storage Mechanism | Responsibility |
| --- | --- |
| Container Writable Layer | Container-specific writable filesystem storage. |
| Docker Volume | Persistent storage managed by Docker. |
| Bind Mount | Mapping of an underlying operating system file or directory. |
| tmpfs | Temporary memory-backed storage. |

The initial workflow automation deployment utilizes a persistent Docker volume.

### Persistent Volume Implementation

The n8n application utilizes persistent storage to retain application-related data.

Depending on application configuration, persistent data may include:

- Workflow definitions.
- Application configuration.
- Application database records.
- Execution history.
- Stored credentials.
- Encryption-related configuration.
- Application-generated data.

Persistent storage enables application data to remain available during ordinary container replacement, provided the associated volume is preserved and correctly reattached.

### Representative Storage Configuration

The following illustrative Docker Compose configuration demonstrates persistent volume attachment.

    services:
      n8n:
        volumes:
          - automation_data:/home/node/.n8n

    volumes:
      automation_data:

The volume identifier is generic and does not disclose internal infrastructure naming conventions.

### Logical Storage Architecture

    Ubuntu Virtual Machine
        |
        Docker Engine
            |
            +-- n8n Container
            |       |
            |       Read and Write Access
            |       |
            +-- Persistent Docker Volume

The persistent volume remains associated with the guest operating system's storage infrastructure rather than an individual container instance.

### Filesystem Access Restrictions

Container storage access should follow least-privilege principles.

The initial deployment utilizes non-root application execution and container privilege restrictions.

These controls reduce unnecessary administrative capabilities but do not independently establish comprehensive protection of application-owned data.

Relevant security considerations include:

- File ownership.
- Directory permissions.
- Application user permissions.
- Volume mount permissions.
- Unauthorized filesystem access.
- Unnecessary host directory exposure.

Comprehensive auditing of persistent storage permissions remains a future engineering objective.

### Sensitive Application Data

Workflow automation platforms may retain sensitive information within persistent application storage.

Potentially sensitive information includes:

- Application credentials.
- Authentication information.
- Workflow configuration.
- API request payloads.
- Generated model responses.
- Execution history.
- Internal infrastructure information.

Sensitive application data should be protected through appropriate access restrictions, encryption mechanisms, retention policies, and controlled administrative procedures.

Application credential encryption does not independently guarantee encryption of all persistent application data.

### Persistent Storage Security Risks

Persistent storage introduces additional security considerations.

Potential risks include:

- Unauthorized data access.
- Accidental data deletion.
- Application database corruption.
- Sensitive information retention.
- Compromised application credentials.
- Malicious workflow modification.
- Storage exhaustion.
- Unauthorized backup access.
- Underlying storage failure.

Persistent data should be treated as an important infrastructure asset requiring appropriate security and recovery controls.

### Container Lifecycle Considerations

| Container Operation | Expected Storage Behavior |
| --- | --- |
| Container Restart | Persistent volume retained. |
| Container Stop | Persistent volume retained. |
| Container Removal | Named volume normally retained. |
| Container Recreation | Existing volume can be reattached. |
| Explicit Volume Removal | Persistent application data may be lost. |
| Underlying Storage Failure | Persistent application data may be lost. |

Storage behavior depends on the administrative operation and deployment configuration.

Container recreation and data restoration should be independently validated before relying on them for operational recovery.

### Backup and Recovery Considerations

Persistent storage does not independently provide backup or disaster recovery capabilities.

Future backup and recovery procedures should address:

- Application database consistency.
- Workflow configuration backups.
- Credential and encryption key protection.
- Persistent volume backups.
- Backup encryption.
- Backup access restrictions.
- Backup retention policies.
- Recovery documentation.
- Restoration testing.

Backups containing sensitive application data should receive security protections appropriate to the information they contain.

### Storage Inspection

Relevant administrative inspection commands include:

    docker volume ls

    docker volume inspect <volume-name>

    docker inspect <container-name>

    docker system df -v

    df -h

These commands support inspection of volume availability, container mount configuration, and storage utilization.

Configuration inspection does not independently establish data integrity, confidentiality, or recoverability.

### Future Improvements

- Audit persistent storage permissions.
- Establish application data classification.
- Review credential encryption configuration.
- Evaluate encryption at rest.
- Configure execution history retention.
- Implement automated backup procedures.
- Establish protected encryption key backups.
- Monitor storage utilization.
- Conduct container recreation testing.
- Conduct backup restoration testing.
- Establish disaster recovery procedures.

### Engineering Rationale

Persistent storage was selected to separate application data from replaceable container instances.

This architecture supports controlled application maintenance and continued workflow development without unnecessarily coupling application data to individual container lifecycles.

Comprehensive storage security auditing, backup automation, and recovery validation remain future engineering objectives.

## Container Resource Management

Operation BRAINS incorporates container resource restrictions to reduce computational resource contention and support infrastructure availability within a resource-constrained virtual environment.

The resource management architecture complements the local inference runtime's resource-conscious configuration.

### Infrastructure Resource Constraints

The containerized workflow automation platform shares computational resources with the guest operating system, container runtime, and local language model inference service.

| Resource | Current Allocation |
| --- | --- |
| Virtual CPUs | 4 |
| Guest Memory | Approximately 7.3 GiB |
| Swap Capacity | 4 GiB |
| Dedicated GPU Acceleration | None |
| Inference Architecture | CPU-based |

The available resources must support both application execution and language model inference.

### Resource Contention

Resource contention occurs when multiple applications compete for limited computational resources.

Potential consequences include:

- Increased inference latency.
- Reduced workflow execution performance.
- Operating system responsiveness degradation.
- Memory pressure.
- Excessive swap activity.
- Application instability.
- Service interruption.

Container resource restrictions reduce the potential impact of excessive application resource consumption.

### Linux Control Groups

Docker utilizes Linux control groups, commonly referred to as cgroups, to manage and account for container resource consumption.

Relevant resource management capabilities include:

| Resource | Management Capability |
| --- | --- |
| CPU | Processing time restrictions and scheduling controls. |
| Memory | Memory consumption restrictions and accounting. |
| PIDs | Process and thread creation restrictions. |
| Storage I/O | Storage access management. |

The initial n8n deployment incorporates CPU and memory restrictions.

Additional resource management capabilities remain subject to future evaluation.

### CPU Resource Restrictions

CPU restrictions limit the processing capacity available to the container.

These restrictions are intended to:

- Reduce excessive application CPU consumption.
- Reduce contention with the inference runtime.
- Preserve guest operating system responsiveness.
- Support more predictable resource consumption.

CPU limits do not independently guarantee dedicated processor allocation or minimum application performance.

### Memory Resource Restrictions

Memory restrictions establish limits on container memory consumption.

These restrictions are intended to reduce the potential impact of excessive application memory usage on other infrastructure services.

Memory-related considerations include:

- Application memory requirements.
- Concurrent workflow execution.
- Guest operating system memory requirements.
- Language model memory consumption.
- Swap configuration.
- Out-of-memory conditions.

Memory limits must balance infrastructure protection with application stability.

### Representative Resource Configuration

The following illustrative Docker Compose configuration demonstrates container resource restrictions.

    services:
      n8n:
        cpus: 1.0
        mem_limit: 1g

The values represent an example configuration rather than verified production resource allocations.

Actual resource limits should be selected according to measured application requirements and infrastructure capacity.

### Resource Exhaustion and Availability

Excessive computational resource consumption may negatively affect infrastructure availability.

Potential resource exhaustion scenarios include:

- Excessive workflow execution.
- Uncontrolled application loops.
- Large application data processing workloads.
- Excessive inference request submission.
- Application memory leaks.
- Excessive process creation.
- Storage exhaustion.

Container resource restrictions provide initial protection against certain resource exhaustion scenarios.

However, they do not independently prevent all denial-of-service conditions.

### Out-of-Memory Conditions

Linux incorporates memory management mechanisms that may terminate processes when memory requirements cannot be satisfied.

Container memory restrictions may cause application processes to be terminated when configured limits are reached and memory cannot be reclaimed.

Relevant operational considerations include:

- Application failure handling.
- Container restart behavior.
- Persistent data consistency.
- Workflow execution recovery.
- Memory utilization monitoring.
- Resource allocation adjustments.

Controlled out-of-memory behavior and application recovery testing remain future engineering objectives.

### Resource Monitoring

Relevant administrative monitoring commands include:

    docker stats --no-stream

    docker inspect <container-name>

    free -h

    vmstat 1

    top

    ollama ps

These utilities support inspection of container resource consumption, configured resource restrictions, guest memory availability, swap activity, and inference runtime behavior.

Comprehensive automated resource monitoring has not yet been implemented.

### Proposed Resource Validation

Future resource management testing should evaluate:

| Test Scenario | Evaluation Objective |
| --- | --- |
| Normal Workflow Execution | Establish baseline container resource consumption. |
| Repeated Workflow Execution | Evaluate sustained application resource usage. |
| Concurrent Workflow Execution | Evaluate resource contention. |
| Simultaneous Workflow and Inference Execution | Evaluate interaction between infrastructure services. |
| CPU Limit Testing | Validate CPU restriction behavior. |
| Memory Limit Testing | Validate memory restriction behavior. |
| Application Recovery Testing | Evaluate recovery following resource-related failures. |
| Extended Operation | Evaluate long-term infrastructure stability. |

These scenarios represent proposed validation activities rather than completed performance tests.

### Future Improvements

- Establish baseline container resource utilization.
- Validate effective cgroup resource restrictions.
- Evaluate process and thread limits.
- Evaluate storage I/O restrictions.
- Review container swap behavior.
- Establish workflow execution concurrency limits.
- Implement automated resource monitoring.
- Configure resource utilization alerts.
- Conduct controlled resource exhaustion testing.
- Validate application recovery behavior.
- Optimize resource allocations using measured workload requirements.

### Engineering Rationale

Container resource restrictions were implemented to reduce unnecessary computational resource contention within the dedicated virtual environment.

The configuration supports the coexistence of workflow automation and local language model inference using existing computational resources.

Comprehensive resource limit enforcement testing, performance benchmarking, and automated availability monitoring remain future engineering objectives.

## Security Testing and Validation

Initial container security validation was performed to establish functional application deployment and inspect relevant infrastructure security configurations.

The validation process distinguishes between configured security controls, observed runtime behavior, and independently tested security enforcement.

### Validation Objectives

Container security validation is intended to establish:

- Successful container runtime operation.
- Preservation of guest firewall policies.
- Restricted Docker networking functionality.
- Appropriate application network exposure.
- Restricted application privileges.
- Controlled resource consumption.
- Persistent application storage.
- Successful local application integration.
- Resistance to unauthorized operations.

The initial implementation addresses a subset of these objectives through configuration inspection and functional testing.

### Validation Methodology

| Validation Method | Responsibility |
| --- | --- |
| Configuration Inspection | Review intended security settings. |
| Runtime Inspection | Examine effective application and infrastructure behavior. |
| Positive Testing | Confirm authorized functionality. |
| Negative Testing | Evaluate prevention of unauthorized operations. |
| Adversarial Testing | Evaluate resistance to attempted security control bypass. |
| Regression Testing | Confirm security controls remain effective following changes. |

Comprehensive validation requires multiple complementary testing methods.

### Initial Validation Results

| Validation Objective | Observed Result |
| --- | --- |
| Docker Service Availability | Confirmed |
| Default Docker Bridge Absence | Confirmed |
| Operating System IP Forwarding Restrictions | Confirmed |
| Guest Firewall Availability | Confirmed |
| Existing Guest Firewall Rules | Confirmed |
| Docker Socket Permissions | Inspected |
| n8n Application Availability | Confirmed |
| Local Ollama API Accessibility | Confirmed |
| Model Discovery Request | Successful |
| Local Inference Request | Successful |
| Workflow Response Retrieval | Successful |

These results establish initial functional interoperability and preservation of selected infrastructure security configurations.

### Configured Security Controls

The initial container deployment incorporates the following configured controls:

- Non-root application execution.
- Linux capability dropping.
- No-new-privileges restrictions.
- Non-privileged container execution.
- Restricted Docker socket access.
- Container image digest pinning.
- Loopback application binding.
- CPU resource restrictions.
- Memory resource restrictions.
- Persistent volume attachment.

Additional runtime inspection and controlled enforcement testing are required to establish stronger assurance regarding these controls.

### Docker Daemon Validation

Relevant Docker daemon inspection commands include:

    systemctl status docker

    docker info

    docker network ls

    sysctl net.ipv4.ip_forward

    sysctl net.ipv6.conf.all.forwarding

    sudo ufw status verbose

These commands support inspection of Docker service availability, network configuration, forwarding restrictions, and guest firewall policies.

Comprehensive packet-filtering analysis remains a future validation objective.

### Container Privilege Validation

Relevant container privilege inspection commands include:

    docker inspect <container-name>

    docker exec <container-name> id

    docker exec <container-name> cat /proc/1/status

Relevant configuration and process attributes include:

- Container user identity.
- Privileged execution status.
- Configured capability restrictions.
- Effective process capabilities.
- No-new-privileges status.
- Security profile configuration.
- Filesystem mount configuration.

Inspection of configured privileges should be complemented by examination of effective runtime privileges.

### Network Security Validation

Relevant network inspection commands include:

    docker network ls

    ss -lntp

    ip route

    sudo ufw status verbose

Future container-specific network testing should evaluate:

- Application listening addresses.
- Unauthorized external application accessibility.
- Container outbound connectivity.
- Access to other guest operating system services.
- Network behavior during maintenance mode.
- Restoration of network restrictions following maintenance.
- Firewall behavior following Docker configuration changes.

Host networking reduces network namespace isolation and requires particular consideration during network security validation.

### Resource Restriction Validation

Relevant resource inspection commands include:

    docker stats --no-stream

    docker inspect <container-name>

    free -h

    vmstat 1

Future testing should evaluate effective CPU and memory restrictions, application behavior under resource pressure, and recovery following resource-related failures.

Resource exhaustion testing should be conducted under controlled conditions to minimize unnecessary infrastructure disruption.

### Persistent Storage Validation

Relevant storage inspection commands include:

    docker volume ls

    docker volume inspect <volume-name>

    docker inspect <container-name>

Future storage validation should evaluate:

- Volume attachment consistency.
- Application data persistence.
- Filesystem access permissions.
- Container recreation behavior.
- Backup integrity.
- Backup restoration.
- Application credential recovery.

Persistent volume configuration does not independently establish data recoverability.

### Proposed Security Test Matrix

| Test Scenario | Expected Outcome | Status |
| --- | --- | --- |
| Authorized Local n8n Access | Application accessible. | Passed |
| Local Ollama Model Discovery | Model information returned. | Passed |
| Local Inference Request | Model response generated. | Passed |
| Unauthorized External n8n Access | Direct access prevented. | Pending |
| Unauthorized Container Egress | Communication restricted. | Pending |
| Effective Capability Inspection | Unnecessary capabilities absent. | Pending |
| Privilege Acquisition Restriction | Additional privileges not acquired through restricted execution mechanisms. | Pending |
| Docker Socket Mount Inspection | Management socket absent from container mounts. | Pending |
| CPU Limit Enforcement | Processing capacity restricted. | Pending |
| Memory Limit Enforcement | Memory consumption constrained. | Pending |
| Container Recreation | Persistent application data retained. | Pending |
| Backup Restoration | Application data successfully recovered. | Pending |
| Maintenance Mode Network Testing | Container connectivity remains consistent with defined security requirements. | Pending |
| Container Image Vulnerability Assessment | Vulnerabilities identified and documented. | Pending |

Pending tests represent planned validation activities rather than completed security assessments.

### Security Regression Testing

Future infrastructure changes should be followed by appropriate security regression testing.

Relevant changes include:

- Docker Engine updates.
- Container image updates.
- Guest operating system updates.
- Firewall configuration changes.
- Container networking changes.
- Application privilege modifications.
- Persistent storage changes.
- Resource allocation adjustments.

Regression testing should confirm that existing application functionality and established security controls remain consistent with intended infrastructure requirements.

### Evidence Collection

Future security validation should retain appropriate supporting evidence.

Potential evidence includes:

- Sanitized configuration excerpts.
- Command output.
- Runtime inspection results.
- Security test results.
- Application logs.
- Resource utilization measurements.
- Test execution dates.
- Expected and observed outcomes.
- Remediation documentation.

Publicly shared evidence should exclude sensitive infrastructure identifiers, credentials, proprietary workflow information, and unnecessary personal information.

### Validation Limitations

The initial implementation demonstrates successful container deployment and local application integration.

Selected infrastructure security configurations have been inspected and confirmed.

Comprehensive container security auditing, adversarial testing, vulnerability assessment, privilege enforcement testing, resource exhaustion testing, and disaster recovery validation remain future engineering objectives.

The current validation results should not be interpreted as proof of complete container security or production readiness.

## Known Limitations and Future Improvements

The initial container infrastructure establishes a functional and security-focused environment for local workflow automation.

Although the implementation incorporates multiple container hardening controls, additional engineering work is required to improve security assurance, operational reliability, and infrastructure scalability.

### Network Isolation Limitations

The initial container deployment utilizes host networking to support local communication with the inference runtime.

This configuration introduces limitations involving:

- Reduced network namespace isolation.
- Shared guest network resources.
- Potential access to other locally accessible services.
- Limited independent container egress restrictions.
- Increased reliance on guest firewall policies.
- Potential connectivity changes during maintenance operations.

Future development should evaluate alternative networking architectures that provide stronger application separation while preserving required local communication.

### Docker Daemon Configuration Limitations

The Docker daemon configuration restricts automatic networking and firewall management functionality.

Although these restrictions align with the initial infrastructure requirements, they may introduce compatibility limitations for future container deployments.

Future improvements include:

- Comprehensive packet-filtering analysis.
- Docker firewall regression testing.
- Alternative container networking evaluation.
- Independent container egress controls.
- Docker management interface auditing.
- Automated configuration validation.

### Container Privilege Limitations

The initial deployment incorporates non-root execution, capability restrictions, and privilege acquisition restrictions.

These controls reduce unnecessary administrative capabilities but do not independently eliminate container escape or privilege escalation risks.

Future improvements include:

- Effective process capability auditing.
- Application-specific AppArmor confinement.
- Seccomp profile evaluation.
- User namespace isolation assessment.
- Read-only filesystem evaluation.
- Filesystem permission auditing.
- Controlled privilege escalation resistance testing.

### Container Image Security Limitations

The initial deployment utilizes cryptographic digest pinning to improve image selection consistency.

Digest pinning does not independently establish software authenticity, provenance, or vulnerability status.

Future improvements include:

- Automated container vulnerability scanning.
- Software bill of materials generation.
- Image signature verification.
- Software provenance assessment.
- Dependency vulnerability monitoring.
- Controlled image update procedures.
- Security patch validation.

### Persistent Storage Limitations

Persistent container storage supports application data retention independently of individual container instances.

However, persistent storage does not independently provide comprehensive confidentiality, integrity, or recovery protections.

Future improvements include:

- Persistent storage permission auditing.
- Encryption configuration assessment.
- Credential and encryption key protection.
- Automated backup procedures.
- Backup integrity verification.
- Container recreation testing.
- Backup restoration testing.
- Disaster recovery documentation.

### Resource Management Limitations

The initial container deployment incorporates CPU and memory restrictions.

Comprehensive resource limit enforcement testing and workload-specific optimization have not yet been completed.

Future improvements include:

- Effective cgroup restriction validation.
- Process and thread limit evaluation.
- Storage I/O restriction evaluation.
- Automated resource monitoring.
- Resource utilization alerting.
- Workflow concurrency restrictions.
- Controlled resource exhaustion testing.
- Application failure and recovery testing.

### Monitoring and Incident Response

The current container infrastructure supports manual administrative inspection.

Additional monitoring capabilities would improve visibility into application behavior, security events, and operational health.

Future improvements include:

- Container lifecycle monitoring.
- Application health monitoring.
- Security-conscious log collection.
- Unauthorized configuration change detection.
- Resource consumption alerting.
- Vulnerability monitoring.
- Incident investigation procedures.
- Container incident response documentation.

### Residual Risk

The implemented container security controls reduce specific infrastructure and application risks.

However, residual risks remain in areas including:

- Shared kernel vulnerabilities.
- Container runtime vulnerabilities.
- Application-level compromise.
- Unauthorized local service access.
- Software supply chain compromise.
- Persistent data corruption.
- Resource exhaustion.
- Administrative configuration errors.

Residual risks should be periodically reassessed as infrastructure capabilities and application requirements evolve.

### Proposed Improvement Priorities

| Improvement | Priority |
| --- | --- |
| Container privilege enforcement validation | High |
| Container-specific network security testing | High |
| Maintenance mode connectivity testing | High |
| Container image vulnerability assessment | High |
| Persistent data backup and restoration | High |
| Credential and encryption key protection | High |
| Application-specific security confinement | Medium |
| Automated resource monitoring | Medium |
| Alternative container networking evaluation | Medium |
| Software bill of materials generation | Medium |
| Automated security regression testing | Medium |
| Multi-container infrastructure expansion | Low |
| Distributed container orchestration | Low |

These priorities represent proposed engineering objectives rather than the results of a formal risk assessment.

### Conclusion

The container infrastructure demonstrates the successful deployment of a restricted workflow automation platform within a dedicated Linux virtual environment.

The implementation combines:

- Virtual machine separation.
- Restricted Docker daemon functionality.
- Controlled local application communication.
- Non-root container execution.
- Linux capability restrictions.
- Privilege acquisition restrictions.
- Container image digest pinning.
- Persistent application storage.
- Computational resource restrictions.

Successful integration between the containerized workflow automation platform and the local inference runtime establishes a functional foundation for AI-assisted automation.

The implementation demonstrates deliberate security engineering decisions rather than exclusive reliance on default container configurations.

Comprehensive container security auditing, adversarial testing, vulnerability assessment, and operational recovery validation remain future engineering objectives.

Continued development will prioritize measurable security improvements, controlled application expansion, operational reliability, and evidence-based infrastructure decisions.
