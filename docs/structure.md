# RickOps repository structure

## Purpose

This document establishes conventions for organising RickOps implementations, source code, documentation, tests, resources and generated artefacts.

These conventions aim to support independent, reproducible experiments while respecting the characteristics of different programming languages, toolchains and computing environments.

Consistency of purpose is preferred over uniformity of structure.

## Repository organisation

The repository follows a language-first organisation.

```text
rickops/
├── README.md
├── LICENSE
├── .gitignore
├── docs/
│   ├── spec.md
│   ├── backlog.md
│   ├── structure.md
│   └── ai-notes-template.md
└── implementations/
    ├── rust/
    │   ├── NOTES.md
    │   ├── v1/
    │   ├── v2/
    │   └── ...
    ├── python/
    │   ├── NOTES.md
    │   ├── v1/
    │   └── ...
    └── ...
```

Language directory names and challenge identifiers should use lowercase characters.

Alternative computing environments or unconventional implementations may adopt appropriate directory names and structures where a programming language is not the primary distinguishing characteristic.

## Challenge independence

Each challenge implementation should be independently buildable and executable.

Earlier implementations should remain available when subsequent challenges are introduced.

Corrections, documentation improvements and implementation refinements do not require new challenge directories. Challenge identifiers represent functional milestones rather than software revisions.

## Challenge directory structure

A challenge directory may contain the following files and subdirectories:

```text
vN/
├── README.md
├── src/
├── include/
├── tests/
├── fixtures/
├── benchmarks/
├── scripts/
├── assets/
├── examples/
├── config/
├── build/
├── dist/
└── language-specific build files
```

Their intended responsibilities are:

- `README.md`: implementation-specific build, execution and verification instructions.
- `src/`: application source code.
- `include/`: header files and interface declarations.
- `tests/`: automated tests and verification code.
- `fixtures/`: reproducible test inputs and expected outputs.
- `benchmarks/`: benchmarking code and methodology.
- `scripts/`: supporting automation.
- `assets/`: original or appropriately licensed resources.
- `examples/`: example inputs and usage.
- `config/`: non-sensitive application configuration.
- `build/`: generated build artefacts.
- `dist/`: generated distributable packages.

These directories are illustrative rather than mandatory.

Directories should only be introduced when they serve a practical purpose.

## Language and toolchain conventions

Implementations should respect established conventions within their respective programming ecosystems.

Language-specific manifests, dependency declarations, lock files and build configuration should be maintained where appropriate.

Source code should generally be separated from documentation, configuration and generated artefacts. Simpler layouts are acceptable for small implementations or where established ecosystem conventions favour them.

Native build directory conventions, such as Cargo's `target/`, may be retained rather than replaced with a common directory name.

Relevant structural deviations should be documented where necessary.

## Build artefacts and execution

Generated executables, object files, caches, intermediate compilation files and distributable packages should generally remain outside version control.

Repository-wide and implementation-specific Git ignore rules should be maintained as appropriate.

RickOps implementations should support local execution without requiring system-wide installation.

Normal execution should not require:

- Installation into system executable directories.
- Modification of shell startup files.
- Modification of system or user PATH variables.
- Administrator or elevated privileges.

Installation and configuration of development toolchains are separate considerations.

Experiments specifically investigating installation, deployment, privileged execution or alternative computing environments may depart from these conventions where justified and documented.

Precompiled binaries and distributable packages may optionally be published through GitHub Releases.

## Documentation responsibilities

Documentation should be maintained at the appropriate organisational level:

- The repository README describes the project, its objectives and guiding principles.
- `docs/spec.md` defines functional challenge requirements.
- `docs/backlog.md` collects potential future experiments.
- `docs/structure.md` establishes repository organisation conventions.
- `docs/ai-notes-template.md` provides guidance for documenting experiments.
- Language-level `NOTES.md` files record technical findings, AI collaboration, problems, corrections and lessons learned across challenges.
- Challenge-level `README.md` files provide the instructions required to reproduce individual implementations.

Language-level notes may be organised using challenge-specific sections.

Documentation should avoid unnecessary duplication.

## Resources and test data

Resources and test fixtures should be introduced only when required by an implementation.

Original, public-domain or appropriately licensed resources may be included in the repository.

Copyrighted media and other externally supplied resources should remain separate from the source repository unless redistribution is permitted.

Credentials, private information and sensitive configuration must not be committed.

## Validation

Shared functional validators may be maintained in a root-level
`validation/` directory, organised by challenge identifier.

For example:

```text
validation/
├── README.md
└── v1/
    ├── validate.sh
    └── self-test.sh
```

Shared validators should evaluate observable behaviour against the
corresponding functional specification without depending on a particular
programming language.

Implementation-specific validation scripts may be maintained within
the corresponding challenge directory, typically under `scripts/`.

These scripts may perform language-specific checks, build the
application and invoke the shared functional validator.

Validator self-tests may be included to verify that validation tools
correctly distinguish successful and unsuccessful implementations.

Validation scripts should:

- Be maintained as version-controlled source files.
- Report validation failures clearly.
- Return meaningful exit codes where supported.
- Avoid modifying application source files.
- Keep generated validation artefacts outside version control.
- Document requirements, assumptions and limitations.

Automated validation is encouraged but is not mandatory for every
computing environment. Alternative approaches may be used where
appropriate.

Passing automated checks does not necessarily establish compliance
with every functional requirement. Requirements that cannot be
verified automatically should be assessed through source inspection
or other suitable methods.

## Evolution

These conventions may evolve as RickOps explores additional languages, toolchains, architectures and computing environments.

Repository organisation should support experimentation rather than impose unnecessary constraints or administrative overhead.
