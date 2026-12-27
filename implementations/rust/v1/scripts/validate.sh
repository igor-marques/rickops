#!/usr/bin/env bash

set -euo pipefail

# RickOps Rust v1 implementation validator.

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
repo_dir="$(cd "$project_dir/../../.." && pwd)"

cd "$project_dir"

echo "=== RickOps Rust v1 validation ==="
echo

echo "=== Formatting ==="
cargo fmt --check

echo
echo "=== Compilation check ==="
cargo check --offline --locked

echo
echo "=== Linting ==="
cargo clippy --offline --locked -- -D warnings

echo
echo "=== Build ==="
cargo build --offline --locked

echo
bash "$repo_dir/validation/v1/validate.sh" \
    "$project_dir/target/debug/rickops"
