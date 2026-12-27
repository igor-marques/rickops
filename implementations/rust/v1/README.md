# RickOps: Rust v1

## Hello, Rick!

The first Rust implementation of RickOps.

This challenge is equivalent to a conventional Hello World program,
with a different hardcoded message.

## Requirements

- Rust compiler (`rustc`).
- Cargo.
- A compatible native linker and supporting system libraries.
- Rustfmt and Clippy for implementation validation.
- Bash and GNU command-line utilities for automated validation.

The implementation has no external Rust crate dependencies.

## Development environment

Developed and tested on:

| Component | Version |
| --- | --- |
| Operating system | Ubuntu 26.04.1 LTS |
| Architecture | x86-64 |
| Rust edition | 2024 |
| Rust compiler | 1.101.0 |
| Cargo | 1.101.0 |
| Rustup | 1.29.4 |
| GCC | 15.2.0 |
| GNU Binutils | 2.46 |

The versions above describe the tested environment rather than
minimum version requirements.

Rust was installed using Rustup with the stable toolchain and
default installation profile.

## Build and execute

Run the following commands from this implementation directory.

If Rustup was installed without modifying the shell startup files,
activate the Rust environment first:

```bash
source "$HOME/.cargo/env"
```

### Cargo debug build

```bash
cargo build --offline --locked
```

Execute the generated binary:

```bash
./target/debug/rickops
```

### Direct compilation with rustc

The application can also be compiled directly without Cargo:

```bash
mkdir -p build
rustc --edition=2024 src/main.rs -o build/rickops
```

Execute the generated binary:

```bash
./build/rickops
```

Validate the directly compiled executable:

```bash
bash ../../../validation/v1/validate.sh "$(realpath build/rickops)"
```

Both compilation approaches use the same source code and produce
functionally equivalent applications.

Cargo remains the primary build method for this implementation.
Direct compilation is provided as an alternative for experimentation.

### Expected output

```text
Never gonna give you up
```

The output is followed by a single newline.

No user input, external data files or network connection is required
during normal application execution.

## Validation

From this implementation directory:

```bash
bash scripts/validate.sh
```

The validation script performs:

- Rust formatting verification.
- Compilation checks.
- Clippy linting, treating warnings as errors.
- Offline compilation using the existing lock file.
- Shared v1 functional validation.

The shared validator is maintained in `validation/v1/` at the
repository root.

## Generated artefacts

Cargo-generated build artefacts are stored in `target/` and excluded
from version control.

The source code, Cargo manifest, lock file and validation scripts are
maintained in the repository.

No system-wide application installation is required.

Executables produced through direct compilation are stored in `build/`,
which is also excluded from version control.

## Implementation notes

The application uses Rust's standard `println!` macro to write the
hardcoded message to standard output.

See `../NOTES.md` for experiment notes, technical observations,
validation results and AI collaboration details.

## Specification

This implementation follows the v1 functional requirements defined
in `docs/spec.md` at the repository root.
