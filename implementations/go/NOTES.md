# RickOps Go implementation notes

## Development environment

- Operating system: Ubuntu 26.04.1 LTS, x86-64.
- Toolchain: Go 1.27.5, linux/amd64.
- Installation: user-local under `$HOME/.local/go`.
- Installation archive: `go1.27.5.linux-amd64.tar.gz`.
- SHA-256 checksum matched the supplied reference.
- No elevated privileges or persistent shell profile changes.
- Conda: inactive.

Go environment defaults:

| Variable | Value |
| --- | --- |
| GOROOT | `$HOME/.local/go` |
| GOPATH | `$HOME/go` |
| GOMODCACHE | `$HOME/go/pkg/mod` |
| GOCACHE | `$HOME/.cache/go-build` |

Inspection tools:

- `readelf`
- `ldd`
- `file`
- `nm`
- `objdump`
- `strace`
- `go tool nm`
- `go tool objdump`
- `go version -m`

## Challenge v1: Hello, Rick!

### Overview

Development date: 1 January 2027.

The objective was to implement the RickOps v1 challenge in Go,
using the standard library and producing a native executable.

The implementation also provided an opportunity to investigate
static linking, embedded runtime infrastructure, executable
metadata, thread creation and compiler optimisation.

### AI collaboration

- Primary assistant and driver: Gemini.
- Secondary reviewer and navigator: ChatGPT.
- Human collaborator: execution, testing, technical decisions
  and final approval.

Gemini led toolchain installation, implementation, validation
script development and executable inspection.

ChatGPT reviewed the implementation and identified a mutating
formatting check in the initial validator. It also suggested
additional executable inspection, runtime thread analysis
and the function inlining experiment.

The human collaborator executed the experiments, supplied
terminal output, reviewed the proposed changes and approved
the final implementation.

### Technical decisions

- Use the official Go toolchain installed locally.
- Use a standalone Go module with no third-party dependencies.
- Declare Go 1.27 as the minimum required version in `go.mod`.
- Use the standard library `fmt.Println` function.
- Export `GOTOOLCHAIN=local` during validation to prevent
  automatic toolchain switching and downloading.
- Retain default compiler optimisations and debugging metadata.
- Generate executable files under `build/`.
- Reuse the shared RickOps v1 functional validator.
- Perform read-only formatting verification using `gofmt -l`.
- Include static analysis using `go vet`.

The formatter accompanying the selected Go executable is
preferred. Falling back to `gofmt` from `PATH` introduces
a minor portability limitation because it may belong to
a different Go installation.

### ELF and executable inspection

The default executable was inspected using:

```bash
file build/rickops
readelf -h -l build/rickops
readelf -S -W build/rickops
ldd build/rickops
```

Observed characteristics:

| Property | Result |
| --- | --- |
| Executable size | 2,346,569 bytes |
| ELF class | ELF64 |
| Architecture | x86-64 |
| ELF type | ET_EXEC |
| Position-independent executable | No |
| Linking | Static |
| Dynamic interpreter | Absent |
| Entry point | `0x47f800` |
| Program headers | 6 |
| Section headers | 26 |
| Executable stack | No |
| Debug information | Present |
| Stripped | No |

Both Go and GNU build identifiers were present.

The executable was statically linked despite the default
build configuration reporting `CGO_ENABLED=1`.

`ldd` reported:

```text
not a dynamic executable
```

This was the first statically linked native executable
produced during the RickOps project.

Static linking removes the requirement for a dynamic
interpreter and shared libraries at startup in this build.
It does not remove dependencies on the operating system
and its system call interface.

### Executable size breakdown

The following values were calculated from the ELF section
sizes reported by `readelf`.

| Component | Bytes | Percentage |
| --- | ---: | ---: |
| Machine code (`.text`) | 626,385 | 26.7% |
| Go function, type and PC metadata | 777,683 | 33.1% |
| Debug sections | 702,865 | 30.0% |
| Symbol and string tables | 128,177 | 5.5% |
| Read-only data (`.rodata`) | 62,946 | 2.7% |
| Other sections, headers and padding | 48,513 | 2.1% |
| Total | 2,346,569 | 100% |

Percentages are rounded independently.

The Go metadata category includes:

- `.gopclntab`
- `.go.type`
- `.go.func`

Additional Go-specific sections include:

- `.go.buildinfo`
- `.go.fipsinfo`
- `.go.module`
- `.noptrdata`
- `.noptrbss`

The `.bss` and `.noptrbss` sections are of type `NOBITS`
and therefore do not contribute their full memory sizes
to the executable file.

### Embedded build and version control metadata

The executable was inspected using:

```bash
GOTOOLCHAIN=local go version -m build/rickops
```

Selected embedded metadata:

```text
path    rickops/v1/src
mod     rickops/v1      (devel)
build   -buildmode=exe
build   -compiler=gc
build   CGO_ENABLED=1
build   GOARCH=amd64
build   GOOS=linux
build   GOAMD64=v1
build   vcs=git
build   vcs.revision=be36031c8811e3a79b1ba4a56e6b71a991f4bef3
build   vcs.time=2027-01-01T18:07:04Z
build   vcs.modified=true
```

The Go toolchain automatically embedded Git provenance,
including the current repository revision, commit timestamp
and modified working-tree status.

The recorded revision corresponded to the preceding Bash v1
commit because the Go implementation had not yet been committed.

Consequently, rebuilding identical application source after
committing it may produce a different executable.

The `-buildvcs=false` option was identified as a possible
subject for future reproducibility experiments but was not
used for the reference build.

### CGO comparison

An alternative executable was compiled with CGO disabled:

```bash
CGO_ENABLED=0 GOTOOLCHAIN=local go build \
    -o build/rickops-nocgo ./src
```

Results:

| Build | Size |
| --- | ---: |
| Default | 2,346,569 bytes |
| CGO disabled | 2,346,585 bytes |
| Difference | +16 bytes |

The executables had different SHA-256 checksums and were
not byte-for-byte identical.

The default executable was already statically linked.
Enabling CGO does not necessarily mean that the application
uses C interoperability.

The precise cause of the 16-byte difference was not isolated.
Possible contributing factors include embedded build settings,
build identifiers, metadata and alignment.

### Runtime thread and system call inspection

The reference executable was inspected using:

```bash
strace -f \
    -e trace=clone,clone3,futex,mmap,write \
    build/rickops 2>&1 | tail -n 30
```

Five distinct operating system thread IDs were observed,
including the initial thread.

The observed `clone` calls included flags such as:

- `CLONE_VM`
- `CLONE_FS`
- `CLONE_FILES`
- `CLONE_SIGHAND`
- `CLONE_THREAD`
- `CLONE_SYSVSEM`
- `CLONE_SETTLS`

These indicate thread creation within a shared process
rather than independent child processes.

Other observations included:

- Memory mapping through `mmap`.
- Thread synchronisation through `futex`.
- A `SIGURG` signal consistent with Go runtime preemption.
- Successful termination of the observed threads.

The application output was visible in the system call:

```text
write(1, "Never gonna give you up\n", 24)
```

The application contains no explicit `go` statements.
The observed thread creation therefore demonstrates
runtime-managed activity beyond the application source.

The trace was truncated to its final 30 lines.
The complete thread-creation ancestry and individual
thread responsibilities were not established.

The observed thread count is specific to this execution
and should not be treated as a fixed Go runtime requirement.

### Application function disassembly

Go's own binary inspection tools were used:

```bash
GOTOOLCHAIN=local go tool nm -size \
    build/rickops | grep -E ' main\.main$'

GOTOOLCHAIN=local go tool objdump \
    -s '^main\.main$' build/rickops
```

The application function was located at `0x499e40`
and occupied 82 bytes across 20 instructions.

The disassembly revealed:

- A goroutine stack capacity check.
- A function prologue reserving 56 bytes of stack space.
- Preparation of variadic interface arguments.
- A direct call to `fmt.Fprintln`.
- A function epilogue.
- A stack growth and retry path.

The stack check begins with:

```asm
CMPQ SP, 0x10(R14)
JBE  0x499e8b
```

The alternative execution path calls:

```asm
CALL runtime.morestack_noctxt.abi0(SB)
JMP  main.main(SB)
```

This illustrates Go's dynamically managed goroutine stacks.
The stack check also participates in runtime preemption.

Although the application source calls `fmt.Println`,
the generated machine code calls `fmt.Fprintln`.

The source-line information references `print.go`,
providing evidence that the compiler inlined the
`fmt.Println` wrapper into the application function.

### Function inlining experiment

Inlining was disabled specifically for the application package:

```bash
GOTOOLCHAIN=local go build \
    -gcflags='rickops/v1/src=-l' \
    -o build/rickops-noinline ./src
```

The alternative executable was inspected using:

```bash
GOTOOLCHAIN=local go tool nm -size \
    build/rickops-noinline | grep -E ' main\.main$'

GOTOOLCHAIN=local go tool objdump \
    -s '^main\.main$' build/rickops-noinline
```

Results:

| Metric | Default | No inlining | Difference |
| --- | ---: | ---: | ---: |
| `main.main` size | 82 B | 71 B | -11 B |
| Instructions | 20 | 19 | -1 |
| Reserved stack space | 56 B | 40 B | -16 B |
| Executable size | 2,346,569 B | 2,346,621 B | +52 B |
| Functional validation | PASS | PASS | None |

The alternative build restored an explicit call to
`fmt.Println` rather than calling `fmt.Fprintln` directly.

The application function became smaller by approximately
13.41%, while the complete executable became larger by
approximately 0.0022%.

The work performed by the inlined wrapper was moved
outside the application function.

This demonstrates that reducing the size of an individual
function does not necessarily reduce the size of the
complete executable.

The alternative disassembly also contained:

```asm
0x499edd    0f1f00    NOPL 0(AX)
```

This three-byte no-operation instruction preceded the
stack growth call at `0x499ee0`.

Its placement is consistent with instruction alignment,
although the compiler's precise reason for inserting it
was not independently established.

The exact attribution of the 52-byte executable size
difference was not investigated further.

No execution performance measurements were performed.

### Comparison with previous native implementations

| Language | Application function | Executable size | Linking |
| --- | ---: | ---: | --- |
| C | 30 B | 17,216 B | Dynamic |
| Rust | Not measured | Approximately 4.5 MiB | Dynamic |
| Go | 82 B | 2,346,569 B | Static |

The Go executable contains substantial runtime infrastructure,
standard library code and runtime metadata.

These observations are not controlled benchmarks.
The implementations differ in compilation settings,
optimisation levels, runtime architecture, linking
strategies and debugging metadata.

### Problems and corrections

#### Download filename typo

An initial download command used the extension `.tar.g`
instead of `.tar.gz`.

The resulting 300-byte file was removed from `/tmp`.

#### Mutating formatting check

The initial validator used:

```bash
go fmt ./...
```

This command modifies source files in place.

ChatGPT identified the conflict with the RickOps convention
that validation scripts should not modify source files.

The command was replaced with:

```bash
gofmt -l src
```

The initial formatting operation was performed separately,
outside the validator.

#### Duplicate validation heading

The initial implementation validator duplicated the heading
already printed by the shared functional validator.

The redundant heading was removed.

#### Formatting negative test

A deliberately unformatted temporary Go source file was
created and inspected using `gofmt -l`.

The formatter correctly identified the file as requiring
formatting.

This tested the formatter's detection behaviour, not the
complete validator's negative formatting path.

#### Missing toolchain

The implementation validator was tested with a nonexistent
Go executable:

```bash
bash implementations/go/v1/scripts/validate.sh nope
```

It reported:

```text
Error: Go executable not found: nope
```

The observed exit status was `1`.

### Verification

The implementation passed formatting verification,
static analysis, compilation and shared functional validation.

The v1 requirements were assessed as follows:

| Requirement | Verification | Result |
| --- | --- | --- |
| V1-01: Exact output | Shared validator | PASS |
| V1-02: Single terminating newline | Shared validator | PASS |
| V1-03: Hardcoded output | Source inspection | PASS |
| V1-04: No required input | Shared validator and source inspection | PASS |
| V1-05: No external data files | Shared validator and source inspection | PASS |
| V1-06: No network during execution | Source inspection | PASS |
| V1-07: Successful exit status | Shared validator | PASS |
| V1-08: No additional output | Shared validator | PASS |

The alternative build with application-package inlining
disabled also passed shared functional validation.

### Verification limitations

- Testing was performed on Linux x86-64 using Go 1.27.5.
- Alternative operating systems and architectures were not tested.
- The shared validator does not enforce filesystem or
  network isolation.
- The selected syscall trace does not independently establish
  complete filesystem or network independence.
- The complete negative formatting path of the implementation
  validator was not tested.
- The formatter fallback may select a different Go toolchain.
- Exact causes of the CGO and inlining binary size differences
  were not isolated.
- Executable sizes and instruction counts are observational,
  not controlled performance benchmarks.

### Lessons learned

- Go can produce statically linked native executables
  without explicitly disabling CGO.
- A minimal Go application includes substantial runtime
  infrastructure.
- The Go runtime can create operating system threads
  without explicit application-level goroutine creation.
- Go's stack growth machinery is visible in application
  function disassembly.
- The Go toolchain automatically embeds build and Git metadata.
- Function inlining can increase the size of an individual
  function while reducing the complete executable size.
- Formatting commands and formatting checks are not equivalent.
- Go provides its own useful binary inspection utilities.

### Further exploration

Potential future experiments include:

- Explicitly stripped executables.
- Compiler optimisation and inlining comparisons.
- Build reproducibility and version control metadata.
- Cross-compilation.
- CGO-based C interoperability.
- Goroutines, channels and scheduler behaviour.
- Garbage collection and memory allocation.
- Execution time and memory consumption benchmarks.
- Containerised deployment.

These experiments are not required for completion of v1.
