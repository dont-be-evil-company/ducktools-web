---
title: Configuration
excerpt: Optional .ducktools.toml policy, user config, and the JSON Schema.
description: Ducktools configuration file, schema URL, tool args, batch size, and format owners.
order: 4
---

Most repositories need no Ducktools file. Native tool configs are enough.

Optional policy lives at the repository root: `.ducktools.toml`. If both `.ducktools.toml` and `ducktools.toml` exist, the dotted name wins.

The schema is served at [https://ducktools.dev/config.schema.json](https://ducktools.dev/config.schema.json). Editors that understand TOML schemas use:

```toml
#:schema https://ducktools.dev/config.schema.json

version = 1

[discovery]
root = "auto"
includeNestedRepositories = false

[execution]
jobs = 4
missingTools = "error"
# batchSize = 64

[lint]
duplicatePolicy = "independent"

[format]
conflictPolicy = "error"

[[format.owners]]
glob = "**/*.py"
tool = "ruff"

[tools.lualint]
enabled = true

[tools.eslint]
args = ["--max-warnings", "0"]
```

`version` must be 1. `discovery.root` must be `"auto"`; use `--root` on the command line to override. Unknown keys and unknown tool ids are errors. `missingTools` is `error` or `warn`. Format conflicts are `error` or `prefer-primary`.

`[tools.<id>] args` is a list of extra argv elements for that adapter. `--tool-arg` replaces that list for the adapter you name.

`execution.batchSize` is the maximum number of files passed to one tool process. The built-in default is 64. The same key in the user config (`$XDG_CONFIG_HOME/ducktools/config.toml`, or `~/.config/ducktools/config.toml`) applies when the project file leaves it unset. A project value always wins.

`ducktools init` prints a starter file. `ducktools init --yes` writes `.ducktools.toml` and does not modify native tool configs. `--force` is required to overwrite an existing file.

Environment variables used by Ducktools itself use the `DUCKTOOLS_` prefix. `DUCKTOOLS_DEPTH` is the recursion guard.
