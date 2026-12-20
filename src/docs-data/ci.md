---
title: CI
excerpt: Run ducktools check in continuous integration without writing files.
description: Use ducktools check in CI, interpret exit codes, and install project tools before the job runs.
order: 6
---

`ducktools check` is the non-mutating command. It verifies formatting and runs linters. It does not pass `--fix`. A missing selected tool fails (exit 3) unless you pass `--allow-missing`. A repository with no selected tools fails (exit 2) instead of reporting a clean tree.

```sh
ducktools check --json
```

Exit `0` is clean. Exit `1` is a violation. Exit `2` is a usage problem or a formatter conflict. Exit `4` means a tool failed to run. Diagnostics from the underlying tools are passed through. SARIF and GitHub annotations are not generated in this version.

Example step, after `ducktools` is installed in the job:

```yaml
- name: Ducktools check
  run: ducktools check
```

Install the formatters and linters with the project's own package manager before this step. Ducktools will not fetch them.
