-- Global keymaps. Plugin-specific mappings live next to the plugin in
-- lua/plugins/<plugin>.lua.
local map = vim.keymap.set

-- Keep j/k on visual lines when there is no count.
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down (visual line)" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up (visual line)" })

-- Search navigation stays centered.
map("n", "n", "nzzzv", { desc = "Next search result" })
map("n", "N", "Nzzzv", { desc = "Previous search result" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Splits (same keys as LazyVim).
map("n", "<leader>-", "<C-w>s", { desc = "Split window below" })
map("n", "<leader>|", "<C-w>v", { desc = "Split window right" })

-- Window navigation.
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Resize windows.
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- Move selected lines.
map("v", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Files / buffers.
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<leader>wq", "<cmd>quit<cr>", { desc = "Quit window" })

-- Ctrl+S saves in every mode. In insert mode it leaves insert mode first; in
-- visual/select mode the selection is restored with `gv` after writing.
map("i", "<C-s>", "<Esc><Cmd>write<CR>", { desc = "Save file (leave insert mode)" })
map("n", "<C-s>", "<Cmd>write<CR>", { desc = "Save file" })
map({ "v", "s" }, "<C-s>", "<Esc><Cmd>write<CR>gv", { desc = "Save file (keep selection)" })
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New file" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })
map("n", "<leader>qQ", "<cmd>qa!<cr>", { desc = "Quit all (force)" })

-- Clipboard helpers. Fall back to the unnamed register when no system
-- clipboard provider is available (SSH, headless, TTY, …).
local has_clipboard = vim.o.clipboard ~= ""
map({ "n", "v" }, "<leader>y", has_clipboard and '"+y' or "y", { desc = "Yank to system clipboard" })
map({ "n", "v" }, "<leader>Y", has_clipboard and '"+Y' or "Y", { desc = "Yank line to system clipboard" })

-- Diagnostics navigation.
map("n", "[d", function() vim.diagnostic.goto_prev({ border = "rounded" }) end, { desc = "Previous diagnostic" })
map("n", "]d", function() vim.diagnostic.goto_next({ border = "rounded" }) end, { desc = "Next diagnostic" })

-- UI toggles.
local diagnostics_enabled = true
map("n", "<leader>ud", function()
  diagnostics_enabled = not diagnostics_enabled
  vim.diagnostic.enable(diagnostics_enabled)
end, { desc = "Toggle diagnostics" })

map("n", "<leader>uL", function()
  vim.opt.relativenumber = not vim.opt.relativenumber:get()
end, { desc = "Toggle relative line numbers" })

map("n", "<leader>uw", function()
  vim.opt.wrap = not vim.opt.wrap:get()
end, { desc = "Toggle wrap" })

map("n", "<leader>us", function()
  vim.opt.spell = not vim.opt.spell:get()
end, { desc = "Toggle spell" })

map("n", "<leader>ur", "<cmd>redraw!<cr>", { desc = "Redraw screen" })

map("n", "<leader>uh", function()
  local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
  vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
end, { desc = "Toggle inlay hints" })
