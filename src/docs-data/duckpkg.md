---
title: duckpkg
excerpt: Upgrade direct dependencies with the package manager the manifest already uses.
description: duckpkg up checklist, non-interactive upgrades, supported package managers, Docker images, and CI pins.
order: 8
---

`duckpkg up` upgrades direct dependencies. `update` is an alias. The default is a checklist of outdated direct dependencies, grouped by manifest, with a bugfix, feature, and major column. Release candidates are omitted.

```sh
duckpkg up
duckpkg update --non-interactive --tool go
```

`--non-interactive` applies the same default selection and is required when the process is not a terminal. `--tool` selects `npm`, `pnpm`, `yarn`, `bun`, `go`, `composer`, `poetry`, `uv`, `pdm`, `pip`, `dotnet`, `terraform`, `tofu`, `docker`, or `ci`.

Node follows `packageManager`, then the nearest lockfile. A workspace is one project. Two lockfiles in one directory fail until `--tool` names one of them. `.gitignore` and `.ignore` are honored.

Composer reads `composer.lock` when it is present. pip uses the version pinned in `requirements.txt` when that package is not installed in the active environment.

`docker` reads Dockerfiles and Compose files. `ci` reads Bitbucket, GitHub, and GitLab CI YAML. Image tags and action pins are offered as concrete versions. Applying rewrites the pin in the file.

In a terminal, each package manager has its own spinner while updates are fetched and while the upgrade runs. A pipe has no spinner.
