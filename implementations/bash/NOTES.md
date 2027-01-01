# RickOps Bash implementation notes

## Development environment

- Operating system: Ubuntu 26.04.1 LTS.
- Architecture: x86-64.
- Shell: GNU Bash 5.3.9(1)-release (`x86_64-pc-linux-gnu`).
- System `sh`: `/bin/sh -> /usr/bin/dash`.
- Conda: inactive.
- ShellCheck: not installed.
- `strace`: available.
- No additional software was installed for this implementation.

## Challenge v1: Hello, Rick!

### Overview

- Date: 1 January 2027.
- Objective: implement RickOps v1 using Bash.
- Approach: use a shell built-in without invoking an external executable for the output operation.

### AI collaboration

The collaboration model was deliberately reversed for this implementation.

- Gemini: primary AI collaborator and driver.
- ChatGPT: secondary reviewer and navigator.
- Human: execution, testing, technical decisions and final approval.

Gemini proposed the implementation, environment inspection, validation wrapper and initial process model experiments.

ChatGPT reviewed the implementation, suggested simplifying the temporary validation runner, identified documentation limitations and proposed an additional process creation experiment.

The human executed the commands, inspected the results and corrected the duplicate validation banner.

### Technical decisions

- **Built-in `printf`:** `src/main.sh` calls `builtin printf 'Never gonna give you up\n'` rather than `echo` or an external binary, avoiding `echo` flag and escape ambiguity and external executable resolution.

- **Strict mode:** `set -euo pipefail` matches the repository's existing Bash scripts, even though v1 consists of a single output statement.

- **Executable script:** the implementation supports both explicit interpreter invocation and direct execution through its shebang.

- **Interpreter selection:** the implementation validator accepts an optional Bash executable and provides an explicit error message when the requested executable cannot be found.

- **Optional linting:** ShellCheck is invoked when available. Linting failures stop validation. ShellCheck was not installed in the development environment, so this branch was not exercised.

- **Validator wrapper:** `scripts/validate.sh` creates a temporary executable runner using `mktemp` and an `EXIT` trap.

ChatGPT proposed the following simpler alternative:

```bash
bash "$repo_dir/validation/v1/validate.sh" \
    "$bash_bin" "$project_dir/src/main.sh"
```

The shared validator already supports commands with arguments, as demonstrated by the Python implementation.

Both approaches passed functional validation. The temporary runner was retained for this implementation, although the direct invocation avoids temporary executable creation and an additional interpreter invocation.

### Process model experiments

The availability of both built-in and external implementations of `printf` was established using:

```bash
bash -c 'type -a printf echo'
```

Both commands were available as Bash built-ins and external executables.

Three experiments were performed using `strace` to investigate how Bash executes built-in and external commands.

#### Experiment A: Built-in printf

```bash
strace -f -e trace=execve,clone,vfork,fork \
    bash -c "builtin printf 'Never gonna give you up\n'"
```

Observed behaviour:

- One `execve()` call starts Bash.
- Bash performs the output operation internally.
- No external executable is invoked for `printf`.
- No child process creation is observed.
- The process exits with status `0`.

#### Experiment B: External printf as the final command

```bash
strace -f -e trace=execve,clone,vfork,fork \
    bash -c "/usr/bin/printf 'Never gonna give you up\n'"
```

Observed behaviour:

- The first `execve()` call starts Bash.
- A second `execve()` call executes `/usr/bin/printf`.
- No child process creation is observed.
- The process exits with status `0`.

Bash applies a final-command execution optimisation in this invocation context. The external executable replaces the existing Bash process image rather than running in a separate child process.

#### Experiment C: External printf followed by a no-op

ChatGPT proposed adding the `:` built-in after the external command to test whether Bash would retain the parent process.

```bash
strace -f -e trace=execve,clone,clone3,vfork,fork,wait4,waitid \
    bash -c "/usr/bin/printf 'Never gonna give you up\n'; :"
```

Observed behaviour:

- An `execve()` call starts Bash.
- Bash creates a child process using `clone()`.
- The child executes `/usr/bin/printf` using `execve()`.
- The parent waits using `wait4()`.
- The child prints the expected output and exits with status `0`.
- The parent collects the child's exit status.
- A `SIGCHLD` notification is observed.
- A subsequent non-blocking `wait4()` returns `ECHILD`.
- Bash exits with status `0`.

The `ECHILD` result indicates that no remaining child processes are available to collect. It is not an application failure.

The trailing `:` is a shell built-in that performs no operation and returns success. Its presence requires Bash to retain the parent process to execute the remaining command.

The observed trace confirmed ChatGPT's prediction.

#### Comparison

All three experiments displayed the expected output and exited successfully.

| Experiment | Processes | `execve()` | `clone()` | Child process |
| --- | ---: | ---: | ---: | --- |
| A: Built-in printf | 1 | 1 | 0 | No |
| B: Final external printf | 1 | 2 | 0 | No |
| C: External printf followed by `:` | 2 | 2 | 1 | Yes |

The counts refer to the traced application processes, excluding `strace` itself and the surrounding interactive shell.

The experiments demonstrate three distinct execution strategies for producing the same output:

- Execution within the shell.
- Replacement of the shell process image.
- Creation and execution of a child process.

These observations apply to the tested Bash version and invocation conditions. They do not establish universal behaviour across shells, Bash versions or execution contexts.

### Problems and corrections

#### Interactive variable scope

ChatGPT proposed a simplified validator invocation using variables defined inside the implementation-specific validation script.

When executed directly in the interactive shell, the command failed:

```text
bash: /validation/v1/validate.sh: No such file or directory
```

The required variables were not defined in the interactive shell.

ChatGPT clarified the intended context and provided a standalone command using explicit paths. The corrected command passed validation.

No files were modified by the failed command.

#### Duplicate validation banner

The initial implementation validator printed the shared functional validation heading twice.

The redundant heading was removed from `scripts/validate.sh`, and subsequent validation passed.

#### Missing interpreter check

The implementation validator correctly reported an unavailable interpreter:

```text
Error: Bash executable not found: nope
```

This explicit error handling incorporates a lesson from the C v1 implementation.

The expected exit status is `1`, as defined in the validator source.

### Verification

The following checks passed:

- Explicit Bash interpreter invocation.
- Direct execution through the shebang.
- Implementation validator syntax checking.
- Application syntax checking.
- Default interpreter selection.
- Explicit interpreter selection.
- Shared functional validation.
- Missing interpreter error reporting.

#### Challenge requirements

| Requirement | Result | Verification |
| --- | --- | --- |
| V1-01: Exact output | Pass | Shared validator |
| V1-02: Single terminating newline | Pass | Shared validator |
| V1-03: Hardcoded output | Pass | Source inspection |
| V1-04: No required input | Pass | Shared validator and source inspection |
| V1-05: No external data files | Pass | Source inspection and isolated working directory |
| V1-06: No network access during execution | Pass | Source inspection |
| V1-07: Exit status 0 | Pass | Shared validator |
| V1-08: No additional output | Pass | Shared validator |

### Verification limitations

- ShellCheck was unavailable, so optional linting was not exercised.
- The temporary runner requires a temporary filesystem that permits executable files. A filesystem mounted with `noexec` may prevent validation.
- The process traces cover selected system calls rather than all system activity.
- The shared validator does not enforce filesystem or network isolation.
- Shell startup configuration and inherited environment variables were not independently isolated.
- The experiments were conducted on Linux x86-64 using GNU Bash 5.3.9.
- No cross-shell or cross-platform compatibility is claimed.
- The process model experiments are not performance benchmarks.

### Lessons

- Shell built-ins can perform operations without invoking external executables.
- Executing an external command does not necessarily create a new process.
- Bash can replace its own process image when no further shell execution is required.
- Adding a no-op command can change the process execution strategy without changing the visible output.
- `strace` provides direct evidence of process creation, executable replacement and child process collection.
- Shared validation infrastructure can support interpreted and compiled implementations without requiring identical execution mechanisms.

### Further exploration

Potential future experiments include:

- POSIX shell compatibility.
- Dash, Zsh and other shell implementations.
- Built-in versus external command performance.
- Shell startup behaviour and environment isolation.
- ShellCheck integration.
- Simplification of the temporary validation runner.
- Process substitution, pipelines and subshells.
- Exit status propagation and signal handling.
