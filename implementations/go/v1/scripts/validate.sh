#!/usr/bin/env bash

set -euo pipefail

# RickOps Go v1 implementation validator.
# Usage: bash validate.sh [GO_EXECUTABLE]

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
repo_dir="$(cd "$project_dir/../../.." && pwd)"

go_requested="${1:-go}"

if ! go_bin="$(command -v "$go_requested")"; then
    printf 'Error: Go executable not found: %s\n' "$go_requested" >&2
    exit 1
fi

cd "$project_dir"
export GOTOOLCHAIN=local

gofmt_bin="$(dirname -- "$go_bin")/gofmt"
if [[ ! -x "$gofmt_bin" ]]; then
    gofmt_bin="gofmt"
fi

echo "=== RickOps Go v1 validation ==="
echo

echo "=== Toolchain ==="
"$go_bin" version
echo "Executable: $go_bin"

echo
echo "=== Formatting check ==="
unformatted="$("$gofmt_bin" -l src)"
if [[ -n "$unformatted" ]]; then
    printf 'Formatting issues:\n%s\n' "$unformatted" >&2
    exit 1
fi
echo "Formatting check passed"

echo
echo "=== Vet ==="
"$go_bin" vet ./...
echo "Vet passed"

echo
echo "=== Build ==="
mkdir -p build
"$go_bin" build -o build/rickops ./src

echo
echo "=== Executable information ==="
file build/rickops
ls -la build/rickops

echo
bash "$repo_dir/validation/v1/validate.sh" "$project_dir/build/rickops"
