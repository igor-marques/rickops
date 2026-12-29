#!/usr/bin/env bash

set -euo pipefail

# RickOps Python v1 implementation validator.
# Usage: bash validate.sh [PYTHON_INTERPRETER]

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
repo_dir="$(cd "$project_dir/../../.." && pwd)"

python_bin="${1:-python3}"
python_bin="$(command -v "$python_bin")"

cd "$project_dir"

echo "=== RickOps Python v1 validation ==="
echo

echo "=== Interpreter ==="
"$python_bin" --version
echo "Executable: $python_bin"

echo
echo "=== Syntax compilation check ==="
"$python_bin" -I -c '
import sys
from pathlib import Path

source = Path(sys.argv[1])
compile(source.read_bytes(), str(source), "exec")
print("Syntax compilation passed")
' "$project_dir/src/main.py"

echo
bash "$repo_dir/validation/v1/validate.sh" \
    "$python_bin" -I "$project_dir/src/main.py"
