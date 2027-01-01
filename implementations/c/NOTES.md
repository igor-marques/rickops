# RickOps C implementation notes

## Development environment

| Component | Version |
| --- | --- |
| Operating system | Ubuntu 26.04.1 LTS |
| Architecture | x86-64 |
| GCC | 15.2.0 |
| GNU Binutils | 2.46 |
| GNU Make | 4.4.1 |
| glibc | 2.43 |

The existing development environment already contained the
required C compiler, assembler, linker and inspection utilities.

These tools were installed during the earlier Rust implementation
as part of the Ubuntu `build-essential` toolchain.

No additional packages were installed for this experiment.

Clang was not available in the tested environment.

---

## Challenge v1: Hello, Rick!

### Overview

- Development period: 2026-12-31 to 2027-01-01.
- Objective: implement and validate the RickOps v1 challenge in C.
- Secondary objective: explore the native compilation pipeline
  and inspect the resulting executable.

The implementation uses a hardcoded string and the C standard
library function `puts()`.

Although the application itself is deliberately trivial, the
experiment provides an opportunity to examine how source code
becomes executable machine code.

### AI collaboration

ChatGPT acted as the primary AI collaborator, proposing the
implementation, compilation experiments, validation script
and documentation.

Gemini acted as a secondary reviewer, contributing suggestions
regarding:

- Explicit selection of the C17 language standard.
- Strict compiler warning flags.
- Inspection of intermediate compilation artefacts.
- Comparison with the earlier Rust executable.
- Documentation of the staged compilation pipeline and its
  potential implications for debugging metadata.

The human collaborator executed commands, inspected results,
reviewed generated content and retained responsibility for
technical decisions and repository changes.

The existing shared functional validation architecture,
originally proposed by the human collaborator during the Rust
implementation, was reused without modification.

### Technical decisions

#### Language standard

C17 was selected explicitly using `-std=c17`.

Inspection of the installed GCC compiler showed that its default
C language mode reports `__STDC_VERSION__` as `202311L`,
corresponding to C23.

The compiler also recognised the following explicitly selected
language standards:

| Standard | `__STDC_VERSION__` |
| --- | --- |
| C90 | Not defined |
| C99 | 199901L |
| C11 | 201112L |
| C17 | 201710L |
| C23 | 202311L |

Explicit selection of C17 avoids relying on compiler defaults
that may change between versions.

It does not guarantee identical compiler behaviour or binary
reproducibility across different toolchains.

#### Implementation

The implementation uses `puts()` rather than `printf()` because
no formatted output is required.

The function automatically appends a newline to the supplied
string.

The application has no additional application dependencies,
external configuration or required input.

#### Compiler configuration

The following compiler options were selected:

- `-std=c17`
- `-Wall`
- `-Wextra`
- `-Wpedantic`
- `-Werror`
- `-O0`
- `-g`

Strict diagnostics were enabled, optimisation was disabled and
debugging information was retained.

The objective was inspectability and a straightforward
development build, rather than minimum executable size or
maximum runtime performance.

The compiler's default linking configuration and security
settings were retained.

No Makefile or additional build system was introduced.

### Compilation pipeline experiment

Instead of relying exclusively on a conventional single-command
GCC build, the compilation pipeline was explored explicitly.

The stages were:

1. Preprocessing: C source to preprocessed C.
2. Compilation: preprocessed C to assembly.
3. Assembly: assembly to relocatable ELF object.
4. Linking: relocatable object to executable ELF file.

The commands required to reproduce these stages are documented
in the challenge README.

#### Observed artefact sizes

| Artefact | Size (bytes) |
| --- | ---: |
| Original C source (`main.c`) | 90 |
| Preprocessed C (`main.i`) | 15,108 |
| Assembly with debug information (`main.s`) | 4,493 |
| Assembly without debug information (`main-no-debug.s`) | 670 |
| Relocatable object (`main.o`) | 3,816 |
| Linked executable (`rickops`) | 17,216 |
| Directly compiled executable (`rickops-direct`) | 17,216 |

These measurements describe the specific tested environment
and compiler configuration.

They are not general properties of the C language.

#### Preprocessing

The original source contained six lines and occupied 90 bytes.

The preprocessed source contained 563 lines and occupied
15,108 bytes.

Most of this expansion resulted from processing the standard
library header `stdio.h` and its associated declarations.

The preprocessed output also retained source-location markers.

The expansion illustrates the distinction between including
library declarations during preprocessing and incorporating
library implementations into the final executable.

#### Assembly and debugging information

The assembly generated with debugging information contained
296 lines and occupied 4,493 bytes.

The assembly generated without debugging information contained
45 lines and occupied 670 bytes.

Despite this difference, both assembly files contained the
same nine processor instructions in `main()`.

The additional assembly content primarily represented DWARF
debugging information and source-location metadata rather than
additional application instructions.

The generated assembly also contained an absolute development
directory path.

This illustrates a potential privacy and reproducibility concern
when distributing generated artefacts containing debugging
information.

Compiler options for remapping embedded development paths may
be explored in future experiments.

#### Relocatable object file

The assembler produced an ELF64 little-endian x86-64 relocatable
object containing debugging information.

The object file was not a loadable executable.

Inspection identified:

- 23 ELF sections.
- No program headers.
- No executable entry point.
- 30 bytes of machine instructions in `.text`.
- 24 bytes of string data in `.rodata`.
- A defined `main` symbol.
- An undefined `puts` symbol.

The string data included a terminating null byte rather than
a newline.

The newline is supplied by `puts()` during execution.

Two relocations in `.rela.text` were particularly relevant:

| Relocation type | Target |
| --- | --- |
| `R_X86_64_PC32` | `.rodata` |
| `R_X86_64_PLT32` | `puts` |

These represented references requiring resolution during
linking.

Additional relocations were associated with debugging and
unwind information.

#### Machine code

Disassembly of the object file identified nine processor
instructions in `main()`, occupying 30 bytes.

The instruction sequence included:

- An `endbr64` instruction.
- Function stack-frame setup.
- RIP-relative addressing of the hardcoded string.
- Transfer of the string address into the first argument
  register according to the System V AMD64 calling convention.
- A call to `puts()`.
- Assignment of zero as the return value.
- Function stack-frame restoration and return.

The `endbr64` instruction reflects the compiler's enabled
control-flow protection configuration.

Its presence alone does not establish that the corresponding
hardware protection is enforced during execution.

#### Linking

GCC was used as the linker driver rather than invoking the
linker directly.

This allowed GCC to arrange the required C runtime startup
objects, libraries and linker options.

Comparison of the object file and executable disassembly
confirmed that the linker resolved the previously incomplete
instruction displacements.

For the string reference:

```text
Before linking: 48 8d 05 00 00 00 00
After linking:  48 8d 05 ac 0e 00 00
```

For the function call:

```text
Before linking: e8 00 00 00 00
After linking:  e8 f0 fe ff ff
```

The linked executable retained the same nine instructions
and 30 bytes of machine code in `main()`.

The call to `puts()` targeted an entry in the Procedure
Linkage Table (PLT), rather than embedding the implementation
of `puts()` directly into the executable.

#### Native executable

The final executable was identified as:

- ELF64.
- Little-endian.
- x86-64.
- Position-independent executable (PIE).
- Dynamically linked.
- Containing debugging information.
- Not stripped.

The executable contained 37 ELF sections and 14 program
headers.

The dynamic loader was identified as:

```text
/lib64/ld-linux-x86-64.so.2
```

The `ldd` output identified glibc, the dynamic loader and the
Linux virtual dynamic shared object (vDSO).

The vDSO is provided by the kernel rather than loaded from
an ordinary shared-library file.

Selected executable addresses were:

| Symbol or data | Address |
| --- | --- |
| `_start` | `0x1060` |
| `main` | `0x1149` |
| `puts@plt` | `0x1050` |
| Hardcoded string | `0x2004` |

These addresses describe the linked ELF image and are not
fixed absolute runtime addresses for a position-independent
executable.

The ELF entry point corresponded to `_start`, not `main()`.

This illustrates the distinction between the executable entry
point and the entry point of the C application itself.

The application relies on the dynamic loader and C runtime
startup code before execution reaches `main()`.

### Staged versus direct compilation

Following inspection of the staged compilation pipeline,
a conventional single-command GCC build was performed.

Both approaches produced executables occupying exactly
17,216 bytes.

The SHA-256 checksum of both executables was:

```text
7a94b0b3c5b8b96a847956f320c725485957d5f872d0de73cea5408b2cb84d97
```

A byte-by-byte comparison using `cmp` confirmed that the
executables were identical.

Disassembly of `main()` also produced identical instructions
and addresses.

Both executables passed the shared functional validator.

Gemini had suggested documenting the staged compilation
procedure when discussing source-path and debugging metadata.

The subsequent comparison demonstrated that, under the
tested conditions, explicitly separating the compilation
stages did not alter the final binary, including its
debugging information.

This is an observed result for the tested source, toolchain,
development directory and compiler configuration.

It does not establish universal reproducibility across
different environments or build configurations.

The direct compilation procedure was selected for normal
builds and automated validation.

The staged pipeline remains documented as an optional
educational experiment.

### Comparison with Rust and Python

The earlier Rust v1 implementation produced a Cargo debug
executable of approximately 4.5 MiB.

The C v1 executable occupied 17,216 bytes, or approximately
16.81 KiB.

| Implementation | Artefact | Observed size |
| --- | --- | ---: |
| Rust v1 | Cargo debug executable | Approximately 4.5 MiB |
| C v1 | GCC debug executable | 17,216 bytes |
| Python v1 | Python source file | 33 bytes |

The Rust and C executables were both dynamically linked,
unstripped and contained debugging information.

However, their runtime implementations, standard library
integration, compiler configurations and debugging metadata
differ substantially.

The C implementation delegates output functionality to the
shared C standard library.

The Rust executable incorporates substantial standard
library code into the executable itself.

The Python source file requires an external interpreter and
is therefore not directly comparable to either native
executable.

These measurements are descriptive observations rather than
a controlled benchmark of language efficiency.

No runtime, memory consumption or compilation performance
benchmarks were performed.

### Validation

The existing shared RickOps v1 functional validator was
reused without modification.

An implementation-specific wrapper was introduced to:

- Locate the requested compiler.
- Report compiler information.
- Create the build directory.
- Compile using the selected compiler options.
- Report executable information and size.
- Invoke the shared functional validator.

The wrapper was tested using the default compiler selection
and an explicit `/usr/bin/gcc` path.

The resulting executables passed all automated functional
checks.

Repeated builds retained the observed executable size and
SHA-256 checksum.

#### Requirements verification

| Requirement | Result | Verification |
| --- | --- | --- |
| V1-01 | PASS | Exact standard output comparison |
| V1-02 | PASS | Exact terminating newline comparison |
| V1-03 | PASS | Source inspection |
| V1-04 | PASS | Execution without standard input |
| V1-05 | PASS | Empty working directory and source inspection |
| V1-06 | PASS | Source inspection |
| V1-07 | PASS | Exit status comparison |
| V1-08 | PASS | Standard output and standard error comparison |

All eight v1 requirements were satisfied using the existing
verification methodology.

### Problems and corrections

#### Silent failure when requesting an unavailable compiler

The initial AI-generated validation wrapper located the
compiler using `command -v` under `set -e`.

When the human collaborator attempted to select Clang,
which was not installed, the script terminated without
displaying an explanatory message.

Although the script correctly failed to proceed, its error
reporting was insufficient.

The compiler lookup was subsequently changed to explicitly
check whether the requested compiler could be located.

The corrected script reported:

```text
Error: C compiler not found: clang
```

It terminated with exit status 1.

The default GCC validation was repeated successfully after
the correction.

This demonstrates the value of testing failure paths rather
than validating only successful execution.

A similar lookup pattern was identified in the earlier
Python validation wrapper. Improving its error reporting
was deferred to a separate maintenance change.

#### Generated artefacts and privacy

Inspection of generated assembly revealed absolute
development directory paths in debugging metadata.

The existing repository-level `build/` exclusion correctly
prevented generated assembly, object files and executables
from appearing among untracked source files.

No generated binary or intermediate compilation artefact
is intended for inclusion in version control.

### Verification limitations

- Only GCC was tested successfully.
- Alternative C compilers remain untested.
- Only GNU/Linux on x86-64 was tested.
- No syscall tracing or enforced network isolation was used.
- No static linking or executable stripping was attempted.
- No optimisation-level comparison was performed.
- No controlled performance benchmarks were performed.
- Binary equivalence was established only within the tested
  development environment.

The shared validator establishes functional behaviour under
its test conditions but does not provide complete filesystem
or network isolation.

Source inspection complements the automated checks.

### Lessons learned

- Explicit language standards reduce reliance on compiler
  defaults.
- Preprocessing can substantially expand even a minimal
  source file.
- Debugging information can increase artefact size without
  increasing application instruction count.
- A relocatable object can contain machine code without
  being a loadable executable.
- Relocations allow references to be resolved during linking.
- The C application entry point differs from the ELF
  executable entry point.
- Dynamic linking allows applications to use shared library
  functionality without embedding its full implementation.
- Equivalent build procedures can be compared experimentally
  at the binary level.
- Executable size alone is insufficient for comparing
  programming language efficiency.
- Failure-path testing can reveal usability problems that
  successful execution does not expose.
- Debugging metadata can contain environment-specific
  information that should be considered before distributing
  generated artefacts.

### Further exploration

Potential future experiments include:

- GCC versus Clang.
- Alternative C language standards.
- Compiler optimisation levels.
- Debugging information and executable stripping.
- Static versus dynamic linking.
- Reproducible builds and development path remapping.
- Manual linker invocation.
- Makefiles and alternative build systems.
- Native assembly implementations.
- Direct Linux system calls without the C standard library.
- Manually constructed ELF executables.
- Cross-compilation to alternative processor architectures.
- Controlled executable size and performance comparisons.

These are optional future experiments and are not required
for completion of the v1 challenge.
