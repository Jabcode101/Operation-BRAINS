# Operation BRAINS
# SHA-256 File Integrity Verification
#
# Adapted from the original manual verification procedure.
# Public version requires independent validation.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$FilePath,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Fa-f0-9]{64}$')]
    [string]$ExpectedHash
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Validate the source file.

if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) {
    throw "The specified file does not exist."
}

# Calculate the SHA-256 hash.

$ActualHash = (
    Get-FileHash -LiteralPath $FilePath -Algorithm SHA256
).Hash

# Compare the calculated and expected hashes.

$Match = [string]::Equals(
    $ActualHash,
    $ExpectedHash,
    [System.StringComparison]::OrdinalIgnoreCase
)

# Report verification results.

[PSCustomObject]@{
    FileName     = Split-Path -Leaf $FilePath
    Algorithm    = "SHA256"
    ExpectedHash = $ExpectedHash
    ActualHash   = $ActualHash
    Verified     = $Match
}

# Reject files that fail integrity verification.

if (-not $Match) {
    throw "Integrity verification failed. Do not transfer or execute this file."
}

Write-Host "SHA-256 integrity verification passed."
