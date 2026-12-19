#!/bin/bash

# Operation BRAINS
# SHA-256 File Integrity Verification
#
# Adapted from the original manual verification procedure.
# Public version requires independent validation.

set -euo pipefail

export LC_ALL=C
export PATH="/usr/bin:/bin"

# ============================================================
# Argument Validation
# ============================================================

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <file-path> <expected-sha256>" >&2
    exit 2
fi

FILE_PATH="$1"
EXPECTED_HASH="$2"

# Validate the expected SHA-256 hash.

if [[ ! "$EXPECTED_HASH" =~ ^[A-Fa-f0-9]{64}$ ]]; then
    echo "ERROR: Invalid SHA-256 hash format." >&2
    exit 2
fi

# Validate the source file.

if [[ ! -f "$FILE_PATH" || ! -r "$FILE_PATH" ]]; then
    echo "ERROR: File does not exist or is not readable." >&2
    exit 2
fi

# ============================================================
# Dependency Verification
# ============================================================

if ! command -v sha256sum >/dev/null 2>&1; then
    echo "ERROR: sha256sum is not available." >&2
    exit 2
fi

# ============================================================
# SHA-256 Calculation
# ============================================================

HASH_OUTPUT=$(sha256sum < "$FILE_PATH")
ACTUAL_HASH="${HASH_OUTPUT%% *}"

# Normalize hexadecimal values to lowercase.

EXPECTED_HASH="${EXPECTED_HASH,,}"
ACTUAL_HASH="${ACTUAL_HASH,,}"

# ============================================================
# Integrity Verification
# ============================================================

printf 'File: %s\n' "$(basename -- "$FILE_PATH")"
printf 'Algorithm: SHA-256\n'
printf 'Expected hash: %s\n' "$EXPECTED_HASH"
printf 'Actual hash:   %s\n' "$ACTUAL_HASH"

if [[ "$ACTUAL_HASH" != "$EXPECTED_HASH" ]]; then
    echo "Result: FAILED"
    echo "ERROR: Do not install or execute this file." >&2
    exit 1
fi

echo "Result: PASSED"
exit 0
