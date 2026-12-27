#!/usr/bin/env bash

set -euo pipefail

# Self-tests for the RickOps v1 shared functional validator.

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
validator="$script_dir/validate.sh"

passed=0
failed=0

run_test() {
    local description="$1"
    local expected="$2"
    shift 2

    local actual=0
    local output

    output=$(bash "$validator" "$@" 2>&1) || actual=$?

    if [[ "$actual" -eq "$expected" ]]; then
        printf '[PASS] %s (exit %s)\n' "$description" "$actual"
        passed=$((passed + 1))
    else
        printf '[FAIL] %s (expected %s, received %s)\n' \
            "$description" "$expected" "$actual"
        printf '%s\n' "$output"
        failed=$((failed + 1))
    fi
}

echo "=== RickOps v1 validator self-tests ==="
echo

run_test "Correct output" 0 \
    printf 'Never gonna give you up\n'

run_test "Incorrect output" 1 \
    printf 'Hello, world!\n'

run_test "Missing newline" 1 \
    printf 'Never gonna give you up'

run_test "Additional newline" 1 \
    printf 'Never gonna give you up\n\n'

run_test "Unexpected stderr" 1 \
    bash -c 'printf "Never gonna give you up\n"; echo error >&2'

run_test "Non-zero exit status" 1 \
    bash -c 'printf "Never gonna give you up\n"; exit 1'

run_test "Execution timeout" 1 \
    sleep 11

run_test "Missing command argument" 2

echo
printf 'RESULT: %s passed, %s failed\n' "$passed" "$failed"

if (( failed > 0 )); then
    exit 1
fi

exit 0
