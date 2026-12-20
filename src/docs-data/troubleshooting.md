---
title: Troubleshooting
excerpt: Common failures, missing root, missing tools, format conflicts, and recursion.
description: Fix no-repository-root exits, unverified trees, missing executables, formatter conflicts, and recursive Ducktools calls.
order: 7
---

These notes cover the failures Ducktools reports most often.

## The command exits outside a repository

Ducktools exits 2 with "no repository root" when the upward search finds no VCS root, Ducktools config, or workspace marker. It does not walk that directory. A `package.json` in the home directory is not a repository root. `--root <dir>` or `--no-root-search` scans a directory that has no marker.

## The command says the repository was not verified

Exit 2 with "did not verify" means no formatter or linter was selected. Matching files are not enough. Add the tool's own config or dependency, install it with that ecosystem's package manager, and run Ducktools again. `ducktools tools` and `ducktools doctor` show what was found.

## A tool is installed globally and still missing

Ducktools does not run a `PATH` binary unless the project selected that tool. Put the executable in `node_modules/.bin`, in the project virtualenv, or pin it:

```toml
[tools.prettier]
executable = "/usr/local/bin/prettier"
```

Exit 3 means a selected tool has no executable. Ducktools will not install it for you. `--allow-missing` downgrades the failure to a warning for local use. `check` remains strict unless you pass that flag.

## Two formatters conflict

Exit 2 names the tools and a sample of the files. Pick one for that invocation with `--tool ruff`, or save an owner:

```toml
[format]
conflictPolicy = "error"

[[format.owners]]
glob = "**/*.py"
tool = "ruff"
```

`conflictPolicy = "prefer-primary"` keeps the higher-ranked formatter instead of failing.

## Nothing changed, but the root looks wrong

Run `ducktools doctor`. Most tools run at the repository root. PHP tools run in the Composer package, Go tools run in the module directory, Prettier runs in the directory of its config or package, and `terraform validate` and TFLint run in the Terraform module directory.

## Recursion

If a tool or package script launches `ducktools`, `duckfmt`, `ducklint`, or `duckpkg`, the child sees `DUCKTOOLS_DEPTH=1` and exits 2. Ducktools also refuses to execute a binary with one of those names as a formatter or linter.
