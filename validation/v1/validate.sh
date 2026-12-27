
#!/usr/bin/env bash

set -euo pipefail

# RickOps v1 shared functional validator.
# Usage: bash validate.sh COMMAND [ARGUMENTS...]

if (( $# == 0 )); then
    echo "Usage: $0 COMMAND [ARGUMENTS...]" >&2
    exit 2
fi

test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT

mkdir "$test_dir/workdir"

printf 'Never gonna give you up\n' > "$test_dir/expected.txt"

failures=0

pass() {
    printf '[PASS] %s\n' "$1"
}

fail() {
    printf '[FAIL] %s\n' "$1"
    failures=$((failures + 1))
}

echo "=== RickOps v1 functional validation ==="
echo

# Execute from an empty working directory with no standard input.
if (
    cd "$test_dir/workdir"
    timeout 10s "$@" < /dev/null
) > "$test_dir/stdout.txt" 2> "$test_dir/stderr.txt"; then
    exit_code=0
else
    exit_code=$?
fi

# V1-07: Successful termination.
if (( exit_code == 0 )); then
    pass "Exit status is 0"
else
    fail "Exit status is $exit_code (expected 0)"
fi

# V1-01, V1-02 and V1-08: Exact standard output.
if cmp -s "$test_dir/expected.txt" "$test_dir/stdout.txt"; then
    pass "Standard output matches exactly, including newline"
else
    fail "Standard output differs from expected output"
    diff -u "$test_dir/expected.txt" "$test_dir/stdout.txt" || true
fi

# V1-08: No standard error output.
if [[ ! -s "$test_dir/stderr.txt" ]]; then
    pass "Standard error is empty"
else
    fail "Standard error is not empty"
    cat "$test_dir/stderr.txt"
fi

# V1-04 and partial verification of V1-05.
if (( failures == 0 )); then
    pass "Execution succeeds without stdin or working-directory files"
fi

echo
echo "[REVIEW] V1-03: Hardcoded output requires source inspection"
echo "[REVIEW] V1-05: External data independence requires source inspection"
echo "[REVIEW] V1-06: Network independence requires source inspection"

echo
if (( failures == 0 )); then
    echo "RESULT: PASS (automated checks)"
    exit 0
else
    echo "RESULT: FAIL ($failures failed checks)"
    exit 1
fi
