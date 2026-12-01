# Neovim config (vim.pack + built-in LSP)

This config replaces LazyVim/lazy.nvim with Neovim's built-in plugin manager
(`vim.pack`) and the built-in LSP client (`vim.lsp.config` / `vim.lsp.enable`).

## Requirements

- Neovim **0.12+** (tested with 0.12.6)
- `git`, `curl`, `tar`, a C compiler and `tree-sitter` CLI 0.26+ for parsers
- `mason.nvim` is used to install LSP servers, formatters and linters into
  `stdpath("data")/mason/bin`. That directory is added to `PATH` in `init.lua`.
- System clipboard sync is only enabled when a clipboard provider is reachable
  and Neovim is not running over SSH. This avoids `clipboard: No provider`
  errors; `<leader>y`/`<leader>Y` fall back to the unnamed register.

## Layout

```
init.lua                 entry point (leader, PATH, module loading)
lua/config/options.lua   editor options (2-space soft tabs, relative numbers, …)
lua/config/keymaps.lua   global keymaps
lua/config/autocmds.lua  global autocommands
lua/config/pack.lua      vim.pack loader + plugin order
lua/config/lsp.lua       diagnostics, LSP keymaps, enabled servers
lua/config/qmlls.lua     qmlls launcher (CMake presets / compile_commands.json)
lsp/<server>.lua         one config per language server
lua/plugins/<plugin>.lua one file per plugin (spec + config + keymaps)
plugin/after/transparency.lua
```

## Managing plugins

- Install / update everything: `:lua vim.pack.update()`
- Review and confirm the update buffer with `:write`, discard with `:quit`
- The lockfile is `nvim-pack-lock.json`; keep it under version control.
- Remove a plugin: delete its spec from `lua/config/pack.lua`, restart, then
  `:lua vim.pack.del({ "plugin-name" })`.

Add a new plugin by creating `lua/plugins/my-plugin.lua`:

```lua
return {
  spec = { src = "https://github.com/owner/my-plugin.nvim" },
  config = function()
    require("my-plugin").setup({})
  end,
}
```

…and add `"plugins.my-plugin"` to the list in `lua/config/pack.lua`.

## Statusline

`lualine.nvim` is configured like LazyVim's statusline: mode, git branch,
project root, diagnostics, filetype icon, pretty path, Trouble symbols, DAP
status, diff, progress/location and a clock.

## Working directory

`project.nvim` runs with `manual_mode = true`: opening a file does **not**
change Neovim's cwd. cmake-tools and Telescope therefore keep using the
directory Neovim was started in. Switch projects explicitly with `<leader>fp`.

## Sessions

Terminal buffers are excluded from `sessionoptions`, so `:mksession`/`:restart`
do not try to restore them. This avoids errors such as
`E474: Invalid argument: buftype=terminal`.

## Snacks

Enabled like LazyVim: `indent`, `notifier`, `scope`, `words`, `bigfile`,
`quickfile`, `scratch`, the dashboard and a floating terminal. Telescope,
neo-tree and dressing remain the picker, explorer and input backend, so the
Snacks `picker`, `explorer` and `input` modules are disabled. Scrolling
animations stay off.

## Key bindings (selection)

Leader is `<Space>`.

| Mapping | Action |
| --- | --- |
| `<C-s>` | Save (insert mode is left; visual selection is restored) |
| `<leader>wq` | Quit current window |
| `<leader>uh` | Toggle LSP inlay hints (enabled by default) |
| `<CR>` | Accept the selected completion suggestion (blink.cmp) |
| `<Up>` / `<Down>` | Select previous/next completion suggestion |
| `<leader><leader>` | Telescope file search |
| `<leader>-` | Horizontal split (below) |
| `<leader>\|` | Vertical split (right) |
| `<leader>gg` / `<leader>gG` | Lazygit (git root / cwd) |
| `<leader>ft` / `<leader>fT` | Floating terminal (root dir / cwd) |
| `<C-/>` | Toggle floating terminal |
| `<leader>n` | Notification history |
| `<leader>un` | Dismiss all notifications |
| `<leader>.` / `<leader>S` | Scratch buffer / select scratch buffer |
| `<leader>e` | File explorer (neo-tree) |
| `<leader>sf` / `<leader>sg` | Find files / live grep |
| `<leader>sd` | Diagnostics picker |
| `<leader>ca` | Code action |
| `<leader>cr` | Rename (inc-rename) |
| `<leader>cf` | Format buffer |
| `<leader>cd` | Line diagnostics |
| `<leader>xx` | Trouble diagnostics |
| `<leader>db` / `<leader>dc` | Toggle breakpoint / run |
| `<leader>tr` / `<leader>tf` | Run nearest test / test file |
| `<leader>C*` | CMake (generate, build, run, presets, kits …) |
| `<leader>Q*` | qmake (generate, build, run, kits, configs …) |
| `<leader>q*` | Qt Assist / Qt Docs |
| `<leader>R*` | Remote deploy / run / debug |
| `<leader>a*` | Claude Code |
| `<leader>G*` | GitHub (gh.nvim) |

See `lua/plugins/*.lua` for the full list; `which-key` shows groups after
pressing `<Space>`.

## Personal plugins

The four plugins from the GitHub profile are wired in with their original
options and key bindings:

- `drook207/qmake-tools.nvim`
- `drook207/qt-assist.nvim`
- `drook207/qt-docs.nvim`
- `drook207/remote-deploy.nvim`
