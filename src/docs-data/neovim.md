---
title: Neovim
excerpt: Format and lint the current buffer with ducktools.nvim.
description: Install ducktools.nvim, default format-on-save behavior, commands, and health checks.
order: 9
---

[ducktools.nvim](https://github.com/dont-be-evil-company/ducktools.nvim) formats and lints the current buffer with Ducktools. The plugin does not ask you to list formatters or linters, and it does not install them.

Neovim 0.10 or newer. The `ducktools` executable must be on `PATH`.

## Install

lazy.nvim:

```lua
{
  "dont-be-evil-company/ducktools.nvim",
  opts = {},
}
```

With no setup, the plugin formats on save and lints after read, write, and leaving insert mode.

## Use

```lua
require("ducktools").setup({
    cmd = "ducktools",
    format_on_save = {
      timeout_ms = 10000,
      slow_ms = 0
    },
    lint = {
      events = {
        "BufReadPost",
        "BufWritePost",
        "InsertLeave"
      },
      debounce_ms = 200,
    },
    timeout_ms = 15000,
    formatexpr = false,
})
```

| Command                  | Action                                                                   |
| ------------------------ | ------------------------------------------------------------------------ |
| `:DucktoolsFormat`       | Format the buffer. A range formats only the hunks that touch that range. |
| `:DucktoolsLint`         | Lint the buffer.                                                         |
| `:DucktoolsLintFix`      | Run `ducktools lint --fix` on the file and reload the buffer.            |
| `:DucktoolsInfo`         | Show detected tools, missing executables, and format conflicts.          |
| `:checkhealth ducktools` | Check that `ducktools` is on `PATH`.                                     |

A buffer with no matching tool, and a repository with no tools, is left alone. Format on save writes the buffer first, then runs ducktools without blocking Neovim. `:wq`, `:x`, and `ZZ` wait on the way out so the file on disk is formatted.
