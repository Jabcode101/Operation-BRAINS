# Operation BRAINS
# Offline Transfer ISO Creation
#
# Adapted from the original implementation.
# Public version requires independent validation.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDirectory,

    [Parameter(Mandatory = $true)]
    [string]$OutputPath,

    [Parameter(Mandatory = $true)]
    [ValidateRange(1, 2147483647)]
    [int]$MediaBlocks,

    [ValidatePattern('^[A-Z0-9_]{1,32}$')]
    [string]$VolumeName = "BRAINS_TRANSFER"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ============================================================
# Platform Verification
# ============================================================

if ($env:OS -ne "Windows_NT") {
    throw "This script requires Windows."
}

# ============================================================
# Source Directory Validation
# ============================================================

if (-not (Test-Path -LiteralPath $SourceDirectory -PathType Container)) {
    throw "Source directory does not exist."
}

$SourceDirectory = (
    Resolve-Path -LiteralPath $SourceDirectory
).ProviderPath

# ============================================================
# Output Path Validation
# ============================================================

$OutputPath = [System.IO.Path]::GetFullPath($OutputPath)
$OutputDirectory = Split-Path -Parent $OutputPath

if ([System.IO.Path]::GetExtension($OutputPath) -ne ".iso") {
    throw "Output file must use the ISO extension."
}

if (-not (Test-Path -LiteralPath $OutputDirectory -PathType Container)) {
    throw "Output directory does not exist."
}

if (Test-Path -LiteralPath $OutputPath) {
    throw "Output file already exists. Overwriting is not permitted."
}

$SourcePrefix = $SourceDirectory.TrimEnd('\') + '\'

if ($OutputPath.StartsWith(
    $SourcePrefix,
    [System.StringComparison]::OrdinalIgnoreCase
)) {
    throw "Output file must be outside the source directory."
}

# ============================================================
# C# Stream Writer Preparation
# ============================================================

$WriterPath = Join-Path $PSScriptRoot `
    "..\..\csharp\offline-transfer\BrainsIsoWriter.cs"

if (-not (Test-Path -LiteralPath $WriterPath -PathType Leaf)) {
    throw "Required C# stream writer could not be located."
}

if (-not ("BrainsIsoWriter" -as [type])) {
    Add-Type -Path $WriterPath
}
else {
    throw "Stream writer already loaded. Start a fresh PowerShell session."
}

# ============================================================
# Filesystem Image Creation
# ============================================================

$Image = $null
$Root = $null
$Result = $null
$ImageStream = $null
$Completed = $false

$TemporaryPath = Join-Path $OutputDirectory (
    [System.Guid]::NewGuid().ToString() + ".partial"
)

try {
    Write-Host "Initializing filesystem image..."

    $Image = New-Object -ComObject IMAPI2FS.MsftFileSystemImage

    # Configure media capacity.

    $Image.FreeMediaBlocks = $MediaBlocks

    # Select Universal Disk Format (UDF).

    $Image.FileSystemsToCreate = 4

    # Configure the volume label.

    $Image.VolumeName = $VolumeName

    # Add source directory contents.

    Write-Host "Adding source files..."

    $Root = $Image.Root
    $Root.AddTree($SourceDirectory, $false)

    # Generate the filesystem image.

    Write-Host "Generating filesystem image..."

    $Result = $Image.CreateResultImage()
    $ImageStream = $Result.ImageStream

    # Write the image to a temporary output file.

    Write-Host "Writing image stream..."

    [BrainsIsoWriter]::Save(
        $ImageStream,
        $TemporaryPath
    )

    # Verify the generated file size.

    $ExpectedSize = [long]$Result.TotalBlocks *
        [long]$Result.BlockSize

    $ActualSize = (
        Get-Item -LiteralPath $TemporaryPath
    ).Length

    if ($ActualSize -le 0 -or $ActualSize -ne $ExpectedSize) {
        throw "Generated image size does not match the expected size."
    }

    # Calculate the generated image hash.

    $ImageHash = Get-FileHash `
        -LiteralPath $TemporaryPath `
        -Algorithm SHA256

    # Move the completed image to its final destination.
    # File.Move rejects an existing destination.

    [System.IO.File]::Move(
        $TemporaryPath,
        $OutputPath
    )

    $Completed = $true

    Write-Host "ISO creation completed successfully."

    [PSCustomObject]@{
        OutputPath = $OutputPath
        VolumeName = $VolumeName
        SizeBytes  = $ActualSize
        Algorithm  = "SHA256"
        Hash       = $ImageHash.Hash
    }
}
catch {
    Write-Warning "ISO creation failed."
    throw
}
finally {
    # Release COM resources.

    foreach ($Resource in @(
        $ImageStream,
        $Result,
        $Root,
        $Image
    )) {
        if (
            $null -ne $Resource -and
            [System.Runtime.InteropServices.Marshal]::IsComObject($Resource)
        ) {
            try {
                [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject(
                    $Resource
                )
            }
            catch {
                Write-Warning "Unable to release a COM resource."
            }
        }
    }

    # Attempt to remove incomplete temporary output.

    if (
        -not $Completed -and
        (Test-Path -LiteralPath $TemporaryPath -PathType Leaf)
    ) {
        try {
            Remove-Item -LiteralPath $TemporaryPath -ErrorAction Stop
        }
        catch {
            Write-Warning "Unable to remove incomplete temporary output."
        }
    }
}
