---
title: CLI
excerpt: Commands, flags, exit codes, and JSON output.
description: ducktools, duckfmt, ducklint, and duckpkg command reference, flags, exit codes, and JSON documents.
order: 2
---

`ducktools` is the canonical CLI. `duckfmt` and `ducklint` are the official wrappers for `fmt` and `lint`. They have no subcommands: every positional argument is a path. `duckpkg` is the wrapper for dependency upgrades. Its first positional is the subcommand.

```sh
ducktools <command> [paths...]
duckfmt [paths...]
ducklint [paths...]
duckpkg up [paths...]
```

## Commands

| Command                                    | Effect                                                                                            |
| ------------------------------------------ | ------------------------------------------------------------------------------------------------- |
| `fmt`                                      | Format. Writes files unless `--check` is set.                                                     |
| `lint`                                     | Lint. Writes only with `--fix`.                                                                   |
| `check`                                    | Format check plus lint. Never writes. Does not pass `--fix` to tools.                             |
| `plan <fmt\|lint\|check>`                  | Print the plan. Does not execute tools and does not write source files.                           |
| `tools`                                    | List supported adapters and the ones detected here.                                               |
| `doctor`                                   | Explain the root, evidence, executables, and conflicts. `--no-exec` skips version probes.         |
| `init`                                     | Print or write `.ducktools.toml`. Does not edit native configs.                                   |
| `duckpkg up`                               | Upgrade direct dependencies. `update` is an alias. Interactive unless `--non-interactive` is set. |
| `version`                                  | Print `<name> <version>` and `https://ducktools.dev`.                                             |
| `completion <bash\|zsh\|fish\|powershell>` | Print a completion script. Copies are in `completions/`.                                          |
| `help`                                     | Show help.                                                                                        |

## Flags

| Flag                      | Meaning                                                                                              |
| ------------------------- | ---------------------------------------------------------------------------------------------------- |
| `--scope repo\|cwd`       | Default `repo`. `cwd` with no paths limits the run to the current directory.                         |
| `--root <dir>`            | Use this directory as the repository root.                                                           |
| `--no-root-search`        | Use the invocation directory as the root.                                                            |
| `--tool <id>`             | Run only this adapter. Repeatable. `vp` means `viteplus`. On `duckpkg`, the id is a package manager. |
| `--non-interactive`       | On `duckpkg up`, upgrade every outdated direct dependency without a prompt.                          |
| `--exclude-tool <id>`     | Skip this adapter. Repeatable.                                                                       |
| `--jobs N`                | Maximum parallel independent tasks.                                                                  |
| `--include <glob>`        | Keep relative paths matching the glob.                                                               |
| `--exclude <glob>`        | Ignore these relative paths for file selection and tool discovery.                                   |
| `--tool-arg <id>:<arg>`   | Append one argv element to that adapter. Repeatable.                                                 |
| `--allow-missing`         | Warn instead of failing when a detected tool is not installed.                                       |
| `--include-checkers`      | On `lint`, also run diagnostics such as `svelte-check`.                                              |
| `--check`                 | On `fmt`, verify without writing.                                                                    |
| `--fix`                   | On `lint`, request safe fixes.                                                                       |
| `--json`, `--output json` | JSON on stdout.                                                                                      |
| `--verbose`               | Print every tool's output, executable, working directory, and argv.                                  |
| `--yes`, `--force`        | `init` writes the file; `--force` overwrites.                                                        |
| `--no-exec`               | `doctor` does not run `--version`.                                                                   |

Flags accept `--flag=value`. `--` is rejected. Use `--tool-arg`. The same flags can be set from the environment with a `DUCKTOOLS_` prefix when the flag is omitted, for example `DUCKTOOLS_JOBS`, `DUCKTOOLS_SCOPE`, and `DUCKTOOLS_NON_INTERACTIVE`.

## Exit codes

| Code | Meaning                                               |
| ---- | ----------------------------------------------------- |
| 0    | Success                                               |
| 1    | Lint or formatting violations                         |
| 2    | Usage, discovery, or an ownership conflict            |
| 3    | A required executable is missing                      |
| 4    | A tool failed to start or returned an execution error |
| 130  | Interrupted                                           |

When several tasks fail, the result is the highest of 130, 4, 3, 2, 1, 0.

An empty detection is not success. `ducktools check` in a repository with no selected tools exits 2 and says the tree was not verified.

## JSON

`schemaVersion` is `1`. Empty slices are `[]`. Plan fields include `command`, `invokedAs`, `invocationCwd`, `repoRoot`, `marker`, `scope`, `targets`, `discoveredCandidates`, `selectedTools`, `skippedTools`, `conflicts`, `tasks`, `warnings`, and `unownedCount`.

`plan` is safe to snapshot. The same inputs and the same resolved executables produce the same document.

When `DUCKTOOLS_PROGRESS=json` and the run uses `--json`, ducktools writes one JSON object per line to stderr as each task starts and finishes.

```json
{"ducktoolsEvent":"start","adapterId":"prettier","action":"format"}
{"ducktoolsEvent":"done","adapterId":"prettier","action":"format","exitCode":0,"durationMs":12}
```
