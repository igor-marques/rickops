#!/usr/bin/env bash

set -euo pipefail

# RickOps C v1 implementation validator.
# Usage: bash validate.sh [C_COMPILER]

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
repo_dir="$(cd "$project_dir/../../.." && pwd)"

cc_requested="${1:-gcc}"

if ! cc_bin="$(command -v "$cc_requested")"; then
    printf 'Error: C compiler not found: %s\n' "$cc_requested" >&2
    exit 1
fi

cd "$project_dir"

echo "=== RickOps C v1 validation ==="
echo

echo "=== Compiler ==="
"$cc_bin" --version
echo "Executable: $cc_bin"

echo
echo "=== Build ==="

mkdir -p build

"$cc_bin" \
    -std=c17 \
    -Wall -Wextra -Wpedantic -Werror \
    -O0 -g \
    src/main.c \
    -o build/rickops

echo
echo "=== Executable information ==="
file build/rickops
stat -c '%s bytes  %n' build/rickops

echo
bash "$repo_dir/validation/v1/validate.sh" \
    "$project_dir/build/rickops"
