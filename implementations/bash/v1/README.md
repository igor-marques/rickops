# RickOps Bash v1: Hello, Rick!

## Overview

Bash `v1` implementation of RickOps (`Never gonna give you up`), using Bash's built-in `printf` to avoid external command resolution and keep application execution self-contained.

## Requirements

- GNU Bash (tested on GNU Bash 5.3.9(1)-release, x86-64).
- Standard Linux utilities for the validation scripts.
- Optional: ShellCheck (linting is performed when installed and skipped automatically when absent).

## Directory structure

```text
implementations/bash/v1/
├── README.md
├── scripts/
│   └── validate.sh
└── src/
    └── main.sh
```

## Implementation

`src/main.sh` uses `builtin printf` explicitly so that `PATH` lookup cannot divert it to `/usr/bin/printf`:

```bash
#!/usr/bin/env bash

set -euo pipefail

builtin printf 'Never gonna give you up\n'
```

## Run

Run the following commands from the repository root.

Explicit interpreter invocation:

```bash
bash implementations/bash/v1/src/main.sh
```

Direct execution via shebang (`#!/usr/bin/env bash`):

```bash
./implementations/bash/v1/src/main.sh
```

Expected output:

```text
Never gonna give you up
```

No compilation or application-specific dependencies are required.

## Validation

Run the implementation validator, which defaults to `bash` or accepts an explicit Bash executable:

```bash
bash implementations/bash/v1/scripts/validate.sh
bash implementations/bash/v1/scripts/validate.sh /usr/bin/bash
```

The validator performs:

- Interpreter identification.
- Syntax checking.
- ShellCheck linting, when available.
- Shared v1 functional validation.

Negative check for a missing interpreter (expected exit status: `1`):

```bash
bash implementations/bash/v1/scripts/validate.sh nope
echo "Exit status: $?"
```

The implementation can also be tested directly using the shared validator.

Explicit interpreter invocation:

```bash
bash validation/v1/validate.sh \
    /usr/bin/bash \
    "$(realpath implementations/bash/v1/src/main.sh)"
```

Shebang-based execution:

```bash
bash validation/v1/validate.sh \
    "$(realpath implementations/bash/v1/src/main.sh)"
```

## Validation limitations

The implementation validator creates a temporary executable runner. Its temporary filesystem must permit executable files.

The shared validator checks functional behaviour but does not enforce filesystem or network isolation.

## Further information

- [Bash implementation notes](../NOTES.md)
- [RickOps challenge specification](../../../docs/spec.md)
- [Shared validation documentation](../../../validation/README.md)
