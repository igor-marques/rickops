# RickOps C v1: Hello, Rick!

## Overview

The first C implementation of RickOps.

This implementation satisfies the v1 challenge by printing the
hardcoded text `Never gonna give you up`, followed by a single
newline, and terminating successfully.

It uses the C standard library and has no additional application
dependencies.

## Requirements

- A C17-compatible compiler supporting the specified compiler flags.
- A suitable C standard library and native build toolchain.
- Bash and standard GNU/Linux utilities for automated validation.
- GNU Binutils for the optional compilation pipeline inspection.

The implementation was developed and tested using:

| Component | Version |
| --- | --- |
| Operating system | Ubuntu 26.04.1 LTS |
| Architecture | x86-64 |
| GCC | 15.2.0 |
| GNU Binutils | 2.46 |
| glibc | 2.43 |
| C language standard | C17 |

No additional software installation was required in the existing
development environment.

## Directory structure

```text
v1/
├── README.md
├── scripts/
│   └── validate.sh
└── src/
    └── main.c
```

Generated build artefacts are stored in `build/`, which is excluded
from version control by the repository-level `.gitignore`.

## Implementation

The application is implemented in `src/main.c`:

```c
#include <stdio.h>

int main(void) {
    puts("Never gonna give you up");
    return 0;
}
```

The standard library function `puts()` writes the hardcoded string
to standard output and appends a newline.

## Build

From the `implementations/c/v1/` directory:

```bash
mkdir -p build

gcc -std=c17 -Wall -Wextra -Wpedantic -Werror \
    -O0 -g src/main.c -o build/rickops
```

### Compiler options

| Option | Purpose |
| --- | --- |
| `-std=c17` | Select the C17 language standard |
| `-Wall` | Enable commonly useful compiler warnings |
| `-Wextra` | Enable additional compiler warnings |
| `-Wpedantic` | Enable diagnostics related to strict ISO C compliance |
| `-Werror` | Treat enabled compiler warnings as errors |
| `-O0` | Disable compiler optimisation |
| `-g` | Generate debugging information |

The selected options prioritise explicit language standards,
diagnostics and inspectability rather than executable size or
runtime performance.

The compiler's default linking configuration is retained.

## Run

```bash
./build/rickops
```

Expected output:

```text
Never gonna give you up
```

The application requires no arguments, interactive input, external
data files or network access during execution.

## Validation

Run the implementation-specific validation script:

```bash
bash scripts/validate.sh
```

The script:

1. Locates the requested compiler.
2. Reports compiler information.
3. Creates the build directory if necessary.
4. Compiles the application using the specified compiler options.
5. Reports executable information and file size.
6. Invokes the shared RickOps v1 functional validator.

GCC is selected by default. An alternative compatible compiler
can be requested by name or absolute executable path:

```bash
bash scripts/validate.sh /usr/bin/gcc
```

If the requested compiler cannot be located, the script reports
an error and exits with status 1.

Alternative compilers have not yet been tested.

The shared validator can also be invoked directly against an
existing executable:

```bash
bash ../../../validation/v1/validate.sh \
    "$(realpath build/rickops)"
```

Automated validation checks exact standard output, the terminating
newline, empty standard error, successful termination and execution
without standard input or working-directory files.

Source inspection complements automated validation for hardcoded
output, external data independence and network independence.

## Optional: Explore the compilation pipeline

The conventional GCC invocation performs multiple compilation
stages automatically.

For educational purposes, these stages can be performed separately.

### 1. Preprocessing

```bash
mkdir -p build

gcc -std=c17 -E src/main.c -o build/main.i
```

Inspect the preprocessed source:

```bash
wc -lc src/main.c build/main.i
tail -n 25 build/main.i
```

### 2. Compilation to assembly

```bash
gcc -std=c17 -Wall -Wextra -Wpedantic -Werror \
    -O0 -g -S build/main.i -o build/main.s
```

Inspect the generated assembly:

```bash
cat build/main.s
```

An additional assembly file without debugging information can
be generated for comparison:

```bash
gcc -std=c17 -Wall -Wextra -Wpedantic -Werror \
    -O0 -S build/main.i -o build/main-no-debug.s
```

### 3. Assembly to object file

```bash
gcc -c build/main.s -o build/main.o
```

Inspect the relocatable ELF object:

```bash
file build/main.o
readelf -h build/main.o
size -A build/main.o
nm build/main.o
readelf -r build/main.o
objdump -dr build/main.o
objdump -s -j .rodata build/main.o
```

### 4. Linking

```bash
gcc build/main.o -o build/rickops
```

GCC is used as the linker driver to arrange the required C runtime
startup objects, libraries and linker options.

Inspect the resulting executable:

```bash
file build/rickops
readelf -h build/rickops
readelf -l build/rickops
ldd build/rickops
size -A build/rickops
objdump -d --disassemble=main build/rickops
objdump -s -j .rodata build/rickops
```

### 5. Compare staged and direct compilation

Compare the executable produced by the preceding staged
compilation pipeline (`build/rickops`) with an executable
compiled directly from the original C source
(`build/rickops-direct`).


```bash
gcc -std=c17 -Wall -Wextra -Wpedantic -Werror \
    -O0 -g src/main.c -o build/rickops-direct

sha256sum build/rickops build/rickops-direct

if cmp -s build/rickops build/rickops-direct; then
    echo "Executables are byte-for-byte identical"
else
    echo "Executables differ at the binary level"
fi
```

Both compilation approaches produced byte-for-byte identical
executables in the tested environment.

This observation does not guarantee binary reproducibility across
different machines, compiler versions or build configurations.

The staged pipeline is optional and is not required for normal
execution or validation.

## Generated artefacts

All generated files remain local to the `build/` directory.

Debugging information may include absolute development paths and
other environment-specific metadata.

Generated assembly, object files and executables are not committed
to the repository.

## Further information

- [RickOps challenge specification](../../../docs/spec.md)
- [Repository structure and conventions](../../../docs/structure.md)
- [Shared validation documentation](../../../validation/README.md)
- [C implementation and experiment notes](../NOTES.md)
