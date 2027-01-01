#!/usr/bin/env bash

set -euo pipefail

# RickOps Bash v1 implementation validator.
# Usage: bash validate.sh [BASH_EXECUTABLE]

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
repo_dir="$(cd "$project_dir/../../.." && pwd)"

bash_requested="${1:-bash}"

if ! bash_bin="$(command -v "$bash_requested")"; then
    printf 'Error: Bash executable not found: %s\n' "$bash_requested" >&2
    exit 1
fi

cd "$project_dir"

echo "=== RickOps Bash v1 validation ==="
echo

echo "=== Interpreter ==="
"$bash_bin" --version | head -n 2
echo "Executable: $bash_bin"
echo "/bin/sh -> $(readlink -f /bin/sh)"

echo
echo "=== Syntax check ==="
"$bash_bin" -n src/main.sh
echo "Syntax check passed"

echo
echo "=== Optional lint ==="
if command -v shellcheck >/dev/null 2>&1; then
    shellcheck src/main.sh scripts/validate.sh
else
    echo "shellcheck not installed; skipping"
fi

echo
runner="$(mktemp)"
trap 'rm -f "$runner"' EXIT
printf '#!/usr/bin/env bash\nexec %q %q "$@"\n' "$bash_bin" "$project_dir/src/main.sh" > "$runner"
chmod +x "$runner"

bash "$repo_dir/validation/v1/validate.sh" "$runner"
