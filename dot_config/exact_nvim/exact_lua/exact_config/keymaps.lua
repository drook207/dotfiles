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
-- <C-l> also clears Nvim 0.13 multicursors (|mcursor-clear|): while cursors
-- exist it does the default <C-l> (clear cursors, :nohlsearch, redraw).
map("n", "<C-l>", function()
  if require("config.util").multicursor_active() then
    vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
    vim.cmd("nohlsearch | diffupdate | normal! \12")
  else
    vim.cmd.wincmd("l")
  end
end, { desc = "Go to right window / clear multicursors" })

-- Resize windows.
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- Comments: Neovim's built-in gc/gcc (Comment.nvim was removed). Add a
-- comment on a new line below/above, like Comment.nvim's gco/gcO.
map("n", "gco", "o<Esc>Vcx<Esc><Cmd>normal gcc<CR>fxa<BS>", { desc = "Add comment below" })
map("n", "gcO", "O<Esc>Vcx<Esc><Cmd>normal gcc<CR>fxa<BS>", { desc = "Add comment above" })

-- Move selected lines.
map("v", "J", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- Windows: <leader>w<key> runs <C-w><key> (LazyVim style). <leader>w itself
-- used to be :write, which made <leader>wq depend on timeoutlen and usually
-- just saved the file. Save with <C-s>.
for key, desc in pairs({
  q = "Quit window",
  c = "Close window",
  o = "Close other windows",
  s = "Split below",
  v = "Split right",
  h = "Go to left window",
  j = "Go to lower window",
  k = "Go to upper window",
  l = "Go to right window",
  w = "Switch windows",
  x = "Swap with next window",
  T = "Move window to new tab",
  ["="] = "Equalize window sizes",
}) do
  map("n", "<leader>w" .. key, "<C-w>" .. key, { desc = desc })
end
map("n", "<leader>wd", "<C-w>c", { desc = "Delete window" })

-- Files / buffers.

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
-- (vim.diagnostic.goto_prev/goto_next are deprecated; jump() is the API now.)
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous diagnostic" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })

-- UI toggles (<leader>u…) live in lua/config/toggles.lua (Snacks.toggle).
map("n", "<leader>ur", "<cmd>redraw!<cr>", { desc = "Redraw screen" })
