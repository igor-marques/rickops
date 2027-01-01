# RickOps Go v1: Hello, Rick!

## Overview

Go v1 implementation of RickOps, using the standard library
`fmt.Println` function in a standalone Go module with no
third-party dependencies.

## Requirements

- Go toolchain supporting Go 1.27 or later.
- Bash and standard Linux utilities for validation.
- Tested with Go 1.27.5 on Linux x86-64.

The development toolchain was installed locally under
`$HOME/.local/go`, without elevated privileges or persistent
shell configuration changes.

For this installation, configure the current shell with:

```bash
export PATH="$HOME/.local/go/bin:$PATH"
```

## Directory structure

```text
implementations/go/v1/
├── go.mod
├── README.md
├── scripts/
│   └── validate.sh
└── src/
    └── main.go
```

The generated `build/` directory is excluded from version control.

## Implementation

`src/main.go`:

```go
package main

import "fmt"

func main() {
	fmt.Println("Never gonna give you up")
}
```

The implementation uses only the Go standard library.

## Build and run

From the repository root:

```bash
cd implementations/go/v1
```

Compile and execute directly using the Go toolchain:

```bash
GOTOOLCHAIN=local go run ./src
```

Alternatively, build a standalone executable:

```bash
mkdir -p build

GOTOOLCHAIN=local go build -o build/rickops ./src

./build/rickops
```

Expected output:

```text
Never gonna give you up
```

`GOTOOLCHAIN=local` prevents automatic toolchain switching
and downloading. It does not pin an exact installed Go version
or independently prohibit network access during compilation.

## Validation

From the repository root:

```bash
bash implementations/go/v1/scripts/validate.sh
```

An explicit Go executable can also be supplied:

```bash
bash implementations/go/v1/scripts/validate.sh \
    "$HOME/.local/go/bin/go"
```

The validator performs:

- Toolchain identification.
- Read-only formatting verification using `gofmt -l`.
- Static analysis using `go vet ./...`.
- Native executable compilation.
- Executable information reporting.
- Shared RickOps v1 functional validation.

The formatter accompanying the selected Go executable is
preferred. If unavailable, the validator falls back to `gofmt`
from `PATH`, which may belong to a different toolchain.

Test missing toolchain handling:

```bash
bash implementations/go/v1/scripts/validate.sh nope
echo "Exit status: $?"
```

Expected exit status: `1`.

The shared validator checks exact standard output, the
terminating newline, empty standard error, successful exit
status and execution without stdin or working-directory files.

Hardcoded output, external data independence and network
independence are additionally assessed through source inspection.

## Generated artefacts

All implementation binaries are generated under `build/`
and excluded from version control by the repository-level
`.gitignore`.

Go also maintains compilation and module caches outside
the repository.

## Further information

- [Go official website](https://go.dev/)
- [Go documentation](https://go.dev/doc/)
- [Go command documentation](https://pkg.go.dev/cmd/go)
- [Go implementation notes](../NOTES.md)
- [RickOps challenge specification](../../../docs/spec.md)
- [Shared validation documentation](../../../validation/README.md)
