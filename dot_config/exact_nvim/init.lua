-- Neovim configuration built on the built-in plugin manager (`vim.pack`) and
-- the built-in LSP client (`vim.lsp.config` / `vim.lsp.enable`).
--
-- Layout:
--   lua/config/options.lua   -> editor options
--   lua/config/keymaps.lua   -> global keymaps
--   lua/config/autocmds.lua  -> global autocommands
--   lua/config/pack.lua      -> vim.pack loader and plugin order
--   lua/config/lsp.lua       -> LSP keymaps, diagnostics and enabled servers
--   lsp/*.lua                -> one config per language server
--   lua/plugins/*.lua        -> one file per plugin

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Mason installs LSP servers, formatters and linters here. Put the directory
-- on PATH before the first LSP/formatter starts.
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if vim.fn.isdirectory(mason_bin) == 1 and not vim.env.PATH:find(mason_bin, 1, true) then
  local sep = vim.fn.has("win32") == 1 and ";" or ":"
  vim.env.PATH = mason_bin .. sep .. vim.env.PATH
end

require("config.options")
require("config.pack").setup()
require("config.lsp")
require("config.keymaps")
require("config.toggles")
require("config.highlights").setup()
require("config.autocmds")
require("config.projects").setup()
