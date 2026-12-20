---
title: Root and scope
excerpt: How Ducktools finds the repository root and which files it selects.
description: VCS markers, workspace markers, file ignores, evidence ranks, and format ownership.
order: 5
---

Ducktools walks upward from the directory where you invoked it. The nearest supported VCS root wins. The search does not prefer one VCS kind across different directories: a closer Git root beats a farther Jujutsu root.

## VCS markers

Same-directory precedence:

1. Jujutsu: a `.jj` directory
2. Git: a `.git` directory or a `.git` file (worktrees)
3. Mercurial: `.hg`
4. Subversion: `.svn`
5. Bazaar: `.bzr`
6. Pijul: `.pijul`
7. Darcs: `_darcs`
8. Fossil: a `.fslckout` or `_FOSSIL_` file

No VCS binary is required. Nested repositories are not entered unless `discovery.includeNestedRepositories` is true.

If nothing above is a VCS root:

1. The nearest ancestor with `.ducktools.toml`, then `ducktools.toml`.
2. The nearest workspace marker, such as `pnpm-workspace.yaml`, `package.json`, `pyproject.toml`, or `go.work`.
3. Otherwise there is no repository root. Ducktools exits 2 and does not walk the invocation directory.

A workspace marker in the home directory does not select that directory. A VCS marker or Ducktools config there still does.

`--root` overrides the search. `--no-root-search` uses the invocation directory and scans it.

## Files

The walk does not follow directory symlinks. Pruned directories include `node_modules`, `.git`, `.jj`, `dist`, `build`, `target`, `vendor`, and similar generated trees.

`.gitignore` and `.ignore` are honored without requiring Git. Explicit file arguments are included even when ignored.

## Evidence

A tool is selected from project evidence, not from the presence of a language:

| Rank | Evidence                                                   |
| ---- | ---------------------------------------------------------- |
| 4    | `--tool`, or `enabled = true` for an explicit-only adapter |
| 3    | A dedicated config file                                    |
| 2    | A dependency declaration                                   |
| 1    | A package script plus a local binary                       |
| 0    | Weak hints, which never become a candidate                 |

Local project binaries beat `PATH`. A global tool on `PATH` is not run unless the project selected it.

Two formatters are never both applied to the same file. Equal-strength conflicts fail until you set an owner or pass `--tool`. See [adapters](/docs/adapters) for the supported tools.
