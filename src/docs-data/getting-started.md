---
title: Getting started
excerpt: Build or install Ducktools, then format and lint from any directory in the repo.
description: Install Ducktools and run fmt, lint, check, and plan from the repository root or a nested directory.
order: 1
---

Ducktools runs the formatters and linters a repository already configured. It does not ship a lint engine, and it does not download tools.

Install it from the [install page](/install), then put `ducktools` on your `PATH`.

From a repository that already has a formatter or linter config, including from a nested package:

```sh
ducktools plan fmt
ducktools fmt --check
ducktools lint
ducktools check
```

`plan` prints what would run and does not execute tools. `fmt` writes. `fmt --check` and `check` do not. `lint --fix` asks supported tools for safe fixes.

No `.ducktools.toml` is required. Ducktools reads native files such as `.prettierrc`, `eslint.config.js`, `pyproject.toml`, `*.slnx`, and `ols.json`.

With no paths, the whole repository is the target. A path is resolved from the directory where you ran the command:

```sh
cd packages/web/src
duckfmt ../app.ts
ducklint --scope=cwd
```

The first command formats one file. The second lints only the current subtree. In both cases the tool's working directory is the repository root.

The official wrappers are `duckfmt` (`ducktools fmt`), `ducklint` (`ducktools lint`), and `duckpkg` (`ducktools duckpkg`). They are four binaries and one implementation.
