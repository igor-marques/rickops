# RickOps: Rust experiment notes

## Environment

- Operating system: Ubuntu 26.04.1 LTS.
- Architecture: x86-64.
- Rust edition: 2024.
- Rust compiler: 1.101.0.
- Cargo: 1.101.0.
- Rustup: 1.29.4.
- LLVM: 23.1.8.
- Rustfmt: 1.12.0-stable.
- Clippy: 0.1.101.
- GCC: 15.2.0.
- GNU Binutils: 2.46.
- GNU Make: 4.4.1.
- External Rust crate dependencies: none.

## Challenge: v1

### Experiment overview

- Date: 27 December 2026.
- Objective: implement the simplest RickOps challenge in Rust.
- Implementation: a single `main` function using the `println!` macro.
- Primary build method: Cargo.
- Alternative build method: direct compilation with `rustc`.

Rust was selected as the first programming language explored by
RickOps.

### AI collaboration

ChatGPT acted as the primary AI collaborator, proposing the development
environment, implementation, validation scripts and documentation.

Gemini contributed a second opinion during the earlier project
planning and repository architecture discussions.

The human collaborator reviewed the proposals, installed the
development tools, created the files, executed the commands and
inspected the results.

The introduction of reusable validation scripts originated from a
human suggestion following the initial manual validation exercises.

ChatGPT subsequently proposed separating shared functional validation
from language-specific validation and adding validator self-tests.

### Technical decisions

- Native development tools were installed through Ubuntu's package
  manager using `build-essential`.
- Rust was installed through Rustup rather than Ubuntu's packaged
  Rust compiler.
- The stable Rust toolchain and default installation profile were used.
- Rustup was configured not to modify shell startup files.
- Cargo was selected as the primary build system.
- The Cargo lock file is retained in version control.
- The application has no external Rust crate dependencies.
- Generated build artefacts remain outside version control.
- No system-wide application installation is required.
- Default compiler and build settings were retained as an initial
  baseline.

### Problems and corrections

No compilation, formatting, linting or application execution errors
were encountered.

Unexpected `cargo:rerun-if-env-changed` diagnostic messages appeared
during the Rustup installation process. Their origin was not
established, but subsequent toolchain verification and application
compilation succeeded.

The initial manual validation exercises were expanded into reusable
scripts following a suggestion from the human collaborator.

### Verification

Both the Cargo-built executable and the directly compiled executable
passed the shared v1 functional validator.

| Requirement | Verification | Result |
| --- | --- | --- |
| V1-01 | Exact stdout comparison | PASS |
| V1-02 | Byte-level newline verification | PASS |
| V1-03 | Source inspection | PASS |
| V1-04 | Execution with stdin redirected from `/dev/null` | PASS |
| V1-05 | Source inspection and empty working directory | PASS |
| V1-06 | Source inspection | PASS |
| V1-07 | Exit status verification | PASS |
| V1-08 | Exact stdout and empty stderr | PASS |

Additional checks:

- Rustfmt: passed.
- Cargo compilation check: passed.
- Clippy with warnings treated as errors: passed.
- Shared validator self-tests: 8 passed, 0 failed.
- Generated build artefact ignore rules: verified.

Filesystem and network system calls were not independently traced.
External data and network independence were assessed through source
inspection and observable application behaviour.

### Technical observations

Both compilation methods produced native x86-64 ELF executables.

Both executables were position-independent, dynamically linked,
contained debugging information and were not stripped.

The Cargo-built executable used the following runtime components:

- Linux virtual dynamic shared object (`linux-vdso.so.1`).
- GCC runtime support library (`libgcc_s.so.1`).
- GNU C standard library (`libc.so.6`).
- Linux dynamic linker and loader.

The hardcoded message was recoverable from the compiled executable
using the `strings` utility.

The application produces 24 bytes of standard output, including the
terminating newline.

### Preliminary size observations

| Build method | Approximate executable size |
| --- | --- |
| Cargo debug build | 4.5 MiB |
| Direct rustc compilation | 4.4 MiB |

The Cargo build directory occupied approximately 4.7 MiB.

These values were obtained using `ls -lh` and `du -sh`. They are
rounded observations rather than controlled benchmark measurements.

No deliberate optimisation, symbol stripping or static-linking
experiments were performed.

### Lessons learned

- Rust's standard output macro provides a straightforward
  implementation of the v1 challenge.
- Cargo is convenient but is not required to compile a standalone
  Rust source file.
- A minimal source file does not necessarily produce a minimal
  executable.
- Dynamically linked executables may still contain substantial
  statically linked library code.
- Functional validation can be separated from language-specific
  development tools.
- Validation tools benefit from their own positive and negative
  test cases.
- Automated behavioural checks do not replace source inspection.

### Further exploration

Potential future Rust experiments include:

- Cargo release builds.
- Compiler optimisation levels.
- Debugging information and symbol stripping.
- Static versus dynamic linking.
- Executable section analysis.
- Disassembly and generated machine code.
- Compilation time, startup time and memory measurements.
- Alternative target architectures.
- Progression to subsequent RickOps challenges.

These experiments are optional and are not prerequisites for
completing v1.
