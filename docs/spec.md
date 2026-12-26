# RickOps functional specifications

## Purpose

This document defines the common functional requirements for RickOps challenges.

Implementations of the same challenge should produce equivalent observable behaviour while allowing different technical approaches, programming paradigms and computing environments.

## General conventions

- Challenge identifiers represent functional milestones rather than software release versions.
- Each challenge is preserved as an independent implementation.
- Implementations should satisfy the requirements of their respective challenge.
- Internal architecture, algorithms, dependencies and tooling are left to the implementation unless explicitly constrained.
- Source code and reproducible build and execution instructions must be provided.
- Precompiled binaries are optional.
- Performance optimisation and benchmarking are optional unless explicitly required by a challenge.
- Environment-specific limitations and deviations from the specification must be documented.

The terms MUST, SHOULD and MAY indicate mandatory requirements, recommendations and optional features, respectively.

## v1: Hello, Rick!

**Status:** Defined

### Objective

Implement the simplest possible Rickroll in the selected programming language or computing environment, equivalent to a conventional Hello World program.

### Expected output

`Never gonna give you up`

### Functional requirements

| ID | Requirement |
|---|---|
| V1-01 | The program MUST output the exact specified text, preserving capitalisation and spacing. |
| V1-02 | The output MUST end with a single newline. |
| V1-03 | The message MUST be hardcoded into the program. |
| V1-04 | The program MUST NOT require user input. |
| V1-05 | The program MUST NOT require external data files. |
| V1-06 | The program MUST NOT require network access during execution. |
| V1-07 | The program MUST terminate successfully with exit code 0, where applicable. |
| V1-08 | The program MUST NOT produce additional output on stdout or stderr during normal execution. |

### Implementation freedom

Implementations MAY use any suitable language, runtime, compiler, interpreter, library or toolchain.

There are no restrictions on source code length, executable size, compilation time, execution time or memory consumption.

Unnecessarily elaborate implementations are welcome, provided they satisfy the functional requirements.

### Verification

For conventional command-line implementations, verification consists of checking:

- Exact standard output, including the terminating newline.
- Absence of additional standard output and standard error.
- Successful termination.
- Absence of required user input, external data files and network access during execution.

Automated tests MAY be provided but are not mandatory.

### Environment-specific exceptions

Some computing environments may lack conventional standard streams, process exit codes or equivalent operating system abstractions.

Such implementations SHOULD preserve the intended observable behaviour as closely as possible and MUST document any deviations from the specification.

## Future challenges

The following challenges represent proposed directions for future development. Their detailed requirements will be defined before implementation.

| Challenge | Working title | Proposed objective |
|---|---|---|
| v2 | Read, Rick! | Read and display text from a local file. |
| v3 | Interactive Rick | Advance through lines in response to user input. |
| v4 | Do you know Rick? | Implement an interactive missing-word guessing game. |
| v5+ | To be determined | Explore additional functionality and complexity. |

Future challenges are not commitments and may be revised, extended or abandoned.

## External data and media

Where challenges require external text, audio, video or other media, implementations should separate software from the supplied content.

Copyrighted material must not be distributed through the repository without appropriate permission.

Original, public-domain or appropriately licensed test fixtures MAY be included.
