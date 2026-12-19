# Secure Offline File Transfer Utilities

## Overview

The Operation BRAINS offline transfer utilities support the
controlled movement of authorized files from a Windows host
into an isolated Linux virtual machine without requiring
external network connectivity within the guest.

The utilities combine PowerShell, C#, Windows COM interfaces,
UDF filesystem image generation, and SHA-256 integrity
verification.

## Engineering Objectives

- Preserve guest network isolation during file transfers.
- Reduce reliance on temporary network connectivity.
- Support cryptographic file integrity verification.
- Prevent accidental overwriting of existing ISO images.
- Reduce memory consumption during image stream processing.
- Provide reusable utilities for future infrastructure deployments.
- Support deterministic security validation.

## Utility Inventory

| Utility | Language | Purpose |
|---|---|---|
| [New-TransferISO.ps1](New-TransferISO.ps1) | PowerShell | Creates UDF ISO images and reports image integrity information. |
| [Test-FileIntegrity.ps1](Test-FileIntegrity.ps1) | PowerShell | Verifies Windows-side file integrity. |
| [BrainsIsoWriter.cs](../../csharp/offline-transfer/BrainsIsoWriter.cs) | C# | Writes COM image streams to disk using buffered processing. |
| [verify-file-integrity.sh](../../bash/offline-transfer/verify-file-integrity.sh) | Bash | Verifies Linux-side file integrity. |

## Transfer Architecture

```text
Windows Host
    |
    +-- Authorized File Acquisition
    |
    +-- SHA-256 Verification
    |
    +-- PowerShell ISO Creation
    |       |
    |       +-- Windows IMAPI2FS
    |       +-- C# Stream Writer
    |
    +-- UDF ISO Image
    |
    +-- Hyper-V Virtual DVD
            |
============ Trust Boundary ============
            |
Isolated Linux Virtual Machine
    |
    +-- Read-Only Media Mount
    |
    +-- SHA-256 Verification
    |
    +-- Authorized File Handling
```

## Prerequisites

### Windows Host

- Windows with IMAPI2FS COM support.
- PowerShell with Add-Type and Get-FileHash support.
- Access to the accompanying C# source file.
- Sufficient storage for generated filesystem images.
- Authorized access to the source and destination directories.
- Hyper-V virtual media administration access.

### Linux Guest

- Bash.
- GNU Coreutils, including sha256sum.
- Read access to transferred files.
- Authorized virtual media mounting capability.

## Usage

The following examples use generic placeholders.
Replace them with approved deployment-specific values.

### Step 1: Verify Source File Integrity

Obtain the expected SHA-256 hash through a trusted source.

```powershell
.\Test-FileIntegrity.ps1 `
    -FilePath "<source-file>" `
    -ExpectedHash "<expected-sha256>"
```

Do not proceed if integrity verification fails.

### Step 2: Prepare the Transfer Directory

Create a dedicated staging directory containing only the
authorized files intended for transfer.

Review the directory for unnecessary files, sensitive
information, symbolic links, and reparse points.

Preserve trusted expected hashes independently of the
transfer media.

### Step 3: Generate the ISO Image

Start a fresh PowerShell session before running the
ISO creation utility.

```powershell
.\New-TransferISO.ps1 `
    -SourceDirectory "<source-directory>" `
    -OutputPath "<output-iso-path>" `
    -MediaBlocks <approved-block-count> `
    -VolumeName "BRAINS_TRANSFER"
```

Select an appropriate media block count based on the
required image capacity and filesystem overhead.

The utility reports:

- Output file location.
- Volume name.
- Image size in bytes.
- SHA-256 hash of the generated image.

Preserve the generated hash for subsequent verification.

### Step 4: Attach Virtual Media

Use Hyper-V to attach the generated ISO image to the
authorized virtual machine's virtual DVD drive.

External guest network connectivity is not required
for this operation.

### Step 5: Mount Virtual Media

Identify the attached virtual media within the Linux guest.

Where supported, mount the media using restrictive options:

- ro
- noexec
- nosuid
- nodev

These options provide additional protection but do not
establish the trustworthiness of transferred content.

### Step 6: Verify Transferred Files

Run the Linux integrity verification utility:

```bash
bash verify-file-integrity.sh \
    "<transferred-file>" \
    "<expected-sha256>"
```

Use the independently preserved expected hash.

A successful verification returns exit code 0.
A nonzero exit code must be treated as a verification
or execution failure.

### Step 7: Complete the Transfer

- Copy verified files to an authorized destination.
- Verify destination file integrity where appropriate.
- Perform additional security checks before installation.
- Unmount the virtual media.
- Detach the ISO image from the virtual machine.
- Retain or securely dispose of transfer artifacts according
  to applicable data handling requirements.

## Security Design Decisions

| Control | Security Objective |
|---|---|
| Offline virtual media | Preserve normal guest network isolation. |
| SHA-256 verification | Detect file integrity mismatches. |
| Buffered stream processing | Reduce stream-copying memory requirements. |
| Input validation | Reject invalid utility parameters. |
| Overwrite protection | Prevent accidental replacement of existing images. |
| Temporary file staging | Reduce incomplete final image creation. |
| Restrictive mount options | Reduce risks associated with mounted content. |
| Nonzero failure exit codes | Support deterministic workflow decisions. |
| Manual authorization | Maintain operator control over file transfers. |

## Security Limitations

These utilities do not independently provide:

- Malware detection.
- Publisher authenticity verification.
- Digital signature validation.
- File encryption.
- Automated transfer authorization.
- Comprehensive symbolic link or reparse point protection.
- Protection against a compromised Windows host.
- Protection against subsequent file modification.
- Guaranteed cleanup following abrupt process termination.

The generated ISO hash establishes an integrity reference
for the image. It does not establish the trustworthiness
of the files contained within it.

## Proposed Validation Tests

| Test ID | Test Scenario | Expected Result |
|---|---|---|
| ISO-001 | Generate an image from an authorized directory. | Image creation succeeds. |
| ISO-002 | Specify a nonexistent source directory. | Request is rejected. |
| ISO-003 | Specify an existing output file. | Existing file is preserved. |
| ISO-004 | Specify output inside the source directory. | Request is rejected. |
| ISO-005 | Interrupt image generation. | No incomplete final ISO is published. |
| ISO-006 | Generate an image with insufficient media capacity. | Failure is reported. |
| ISO-007 | Transfer and mount a generated image. | Authorized files are accessible. |
| HASH-001 | Verify an unchanged file. | Verification passes. |
| HASH-002 | Verify a modified file. | Verification fails. |
| HASH-003 | Supply an invalid expected hash. | Request is rejected. |
| HASH-004 | Verify a nonexistent file. | Failure is reported. |
| HASH-005 | Compare Windows and Linux hashes. | Identical file contents produce matching hashes. |

## Implementation and Validation Status

The original infrastructure demonstrated offline ISO
generation, virtual media attachment, and guest-side
file access.

The published utilities are sanitized and enhanced
adaptations of the original implementation.

The enhanced public versions require independent
compilation, execution, compatibility, and security testing.

The proposed validation tests have not yet been completed
against these public versions.

## Related Documentation

- [Secure Offline File Transfer](../../../docs/offline-file-transfer.md)
- [Network Security](../../../docs/network-security.md)
- [Security Testing and Validation](../../../docs/security-testing.md)
- [Scripts and Utilities](../../README.md)
