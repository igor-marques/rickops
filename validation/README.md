# RickOps validation

## Purpose

This directory contains reusable functional validators for RickOps
challenges.

Functional validation is organised by challenge rather than programming
language, allowing different implementations to be evaluated against
the same functional specification.

The corresponding requirements are defined in `docs/spec.md`.

## Validation architecture

RickOps distinguishes between three types of validation:

- Shared functional validation: evaluates observable application behaviour.
- Implementation-specific validation: performs language-specific checks,
  compilation, formatting and linting.
- Validator self-tests: verify that shared validators accept correct
  behaviour and reject incorrect behaviour.

Implementation-specific scripts may invoke shared validators as part
of their validation process.

## Challenge v1: Hello, Rick!

The shared v1 validator checks:

- Successful termination with exit status 0.
- Exact standard output, including the terminating newline.
- Absence of standard error output.
- Successful execution without standard input.
- Successful execution from an initially empty working directory.

The validator uses a temporary directory that is removed when
validation finishes.

A ten-second execution timeout prevents non-terminating applications
from blocking validation. This is a validation safeguard rather than
a functional performance requirement.

## Usage

From the repository root:

```bash
bash validation/v1/validate.sh /absolute/path/to/executable
```

Interpreted implementations may also be validated:

```bash
bash validation/v1/validate.sh python3 /absolute/path/to/script.py
```

These are illustrative commands. Replace the paths with the actual
implementation paths.

Executable and script paths must be absolute when they would otherwise
depend on the original working directory.

## Exit status

The shared v1 validator uses the following exit codes:

| Code | Meaning |
| --- | --- |
| 0 | All automated functional checks passed |
| 1 | One or more functional checks failed |
| 2 | Missing command argument |

Unexpected infrastructure or shell errors may produce other exit codes.

## Validator self-tests

From the repository root:

```bash
bash validation/v1/self-test.sh
```

The self-tests cover:

- Correct output.
- Incorrect output.
- Missing terminating newline.
- Additional newline.
- Unexpected standard error output.
- Non-zero application exit status.
- Execution timeout.
- Missing command argument.

The timeout test intentionally takes approximately ten seconds.

## Requirements

The current validators are designed for Linux environments and require
Bash and standard GNU command-line utilities, including `timeout`,
`mktemp`, `cmp` and `diff`.

Alternative validation mechanisms may be introduced for other computing
environments.

## Limitations

Automated functional validation does not replace source inspection.

The v1 validator does not independently establish that:

- The output is hardcoded into the program.
- No external data files are accessed.
- No network communication occurs.

Execution from an empty working directory provides partial evidence of
external data independence but does not constitute filesystem isolation.

The validator is not a security sandbox and should only be used with
trusted implementations.

Requirements that cannot be established through automated functional
checks must be assessed separately and documented in the corresponding
experiment notes.
