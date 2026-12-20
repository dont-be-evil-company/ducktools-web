---
title: Adapters
excerpt: Supported formatters and linters, and how Ducktools invokes them.
description: Adapter ids, binaries, roles, and v1 limitations for JavaScript, Python, Go, PHP, Lua, Odin, .NET, Terraform, and HTTP files.
order: 3
---

Ducktools never downloads a tool. A strongly detected missing executable fails with exit 3 and an install hint. `--allow-missing` downgrades that to a warning. `check` stays strict unless `--allow-missing` is set.

## JavaScript and TypeScript

| Id                | Binary         | Roles               |
| ----------------- | -------------- | ------------------- |
| `eslint`          | `eslint`       | lint                |
| `oxlint`          | `oxlint`       | lint                |
| `prettier`        | `prettier`     | format              |
| `oxfmt`           | `oxfmt`        | format              |
| `viteplus` (`vp`) | `vp`           | format, lint, check |
| `svelte-check`    | `svelte-check` | check               |

Vite+ is enabled only with both a `vite-plus` dependency or a static import of `"vite-plus"`, and a `fmt:` or `lint:` key in the Vite config. A bare `vite.config.ts` does not enable it.

Prettier runs in the directory of its config or package so plugins such as `prettier-plugin-svelte` resolve. ESLint is invoked with `--config` because the process cwd is the repo root.

## Python and YAML

| Id         | Binary     | Roles        |
| ---------- | ---------- | ------------ |
| `ruff`     | `ruff`     | format, lint |
| `black`    | `black`    | format       |
| `yamllint` | `yamllint` | lint         |

A dedicated config outranks a dependency. `[tool.ruff]` and `[tool.black]` together are a format conflict. `flake8` and `pylint` are recognized and reported as skipped.

## .NET

`dotnet format <solution-or-project> --no-restore`. Format check, lint, and `check` add `--verify-no-changes`. Lint uses `dotnet format analyzers`. Ducktools does not run `dotnet build`.

## Lua

| Id         | Binary     | Roles               |
| ---------- | ---------- | ------------------- |
| `luacheck` | `luacheck` | lint                |
| `stylua`   | `stylua`   | format, lint        |
| `lualint`  | `lualint`  | lint, explicit only |

`ducklint` runs `stylua --check` and shows the diff. `ducklint --fix` writes that formatting. `lualint` runs only with `--tool lualint` or `[tools.lualint] enabled = true`.

## Odin

| Id        | Binary    | Roles  |
| --------- | --------- | ------ |
| `odin`    | `odin`    | lint   |
| `odinfmt` | `odinfmt` | format |

`odin check` receives a package directory. A file target widens to that file's package. odinfmt uses stdin. Check mode compares raw bytes and does not write.

## Go

A `go.mod` or `go.work` selects `gofmt` and `go vet`. Matching `.go` files are not enough on their own.

| Id              | Binary          | Roles  |
| --------------- | --------------- | ------ |
| `gofmt`         | `gofmt`         | format |
| `govet`         | `go`            | lint   |
| `golangci-lint` | `golangci-lint` | lint   |

`golangci-lint` is selected from a project `.golangci.yml`, `.golangci.yaml`, `.golangci.toml`, or `.golangci.json`. When that config covers a module, Ducktools does not also run `go vet` there. Go tools run in the module directory.

## PHP and Laravel

| Id             | Binary         | Role                  |
| -------------- | -------------- | --------------------- |
| `pint`         | `pint`         | format                |
| `php-cs-fixer` | `php-cs-fixer` | format                |
| `phpstan`      | `phpstan`      | lint                  |
| `psalm`        | `psalm`        | lint                  |
| `phpcs`        | `phpcs`        | lint                  |
| `php`          | `php`          | `php -l` syntax check |
| `rector`       | `rector`       | lint, explicit        |

PHP tools run from the Composer package. Ducktools does not run `composer install` or Composer scripts.

## Terraform and OpenTofu

| Id                          | Binary       | Role                             |
| --------------------------- | ------------ | -------------------------------- |
| `terraform`                 | `terraform`  | format, lint                     |
| `tofu`                      | `tofu`       | format, lint                     |
| `tflint`                    | `tflint`     | lint                             |
| `terragrunt`                | `terragrunt` | format                           |
| `trivy`, `checkov`, `tfsec` | same         | lint, explicit, one scanner only |

`validate` runs only when the module directory already contains `.terraform`. Ducktools does not run `init`, `plan`, `apply`, `tflint --init`, or `terragrunt run-all`.

## HTTP

| Id           | Binary       | Roles        |
| ------------ | ------------ | ------------ |
| `kulala-fmt` | `kulala-fmt` | format, lint |

`kulala-fmt.yaml`, a dependency on `@dont-be-evil-company/kulala-fmt` or `@mistweaverco/kulala-fmt`, or a `.http` or `.rest` file selects `kulala-fmt`. Each command accepts one path, so Ducktools runs one process per file.

## Not implemented

These are not adapters in v1: Biome, dprint, yamlfmt, shfmt, `dotnet build`, and a profiling command. SARIF and GitHub annotations are not emitted.
