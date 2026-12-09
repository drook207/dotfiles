-- Editor options. Loaded before plugins so every plugin sees the same base.
local opt = vim.opt

-- Leader is set in init.lua; keep a visible reminder here.
-- vim.g.mapleader = " "

-- Line numbers ---------------------------------------------------------------
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.colorcolumn = "120"

-- Indentation: 2 spaces, soft tabs ------------------------------------------
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = true
opt.autoindent = true
opt.shiftround = true

-- Search ---------------------------------------------------------------------
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Windows / UI ---------------------------------------------------------------
opt.wrap = false
opt.linebreak = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.splitright = true
opt.splitbelow = true
opt.termguicolors = true
opt.winborder = "rounded"
opt.showmode = false
opt.cmdheight = 1
opt.laststatus = 3
opt.showtabline = 2
opt.pumheight = 12
opt.mouse = "a"

-- Only sync with the system clipboard when a provider is actually reachable.
-- In SSH sessions (and in environments without a display) `unnamedplus` would
-- fail with "clipboard: No provider" on every yank.
local function system_clipboard_available()
  if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
    return false
  end
  if vim.fn.has("mac") == 1 then
    return vim.fn.executable("pbcopy") == 1
  end
  if vim.fn.has("win32") == 1 then
    return true
  end
  if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1 and vim.fn.executable("wl-paste") == 1 then
    return true
  end
  if vim.env.DISPLAY and (vim.fn.executable("xclip") == 1 or vim.fn.executable("xsel") == 1) then
    return true
  end
  return false
end

if system_clipboard_available() then
  opt.clipboard = "unnamedplus"
elseif vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
  -- Over SSH: copy into the local clipboard with OSC 52 (kitty, foot,
  -- wezterm, alacritty, ghostty, … ; tmux needs `set -g set-clipboard on`).
  -- Paste stays on the unnamed register: OSC 52 reads are blocked by most
  -- terminals and would make every `p` wait for a timeout. Use the
  -- terminal's paste (Ctrl+Shift+V) for text from the local machine.
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
  opt.clipboard = "unnamedplus"
end

opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣", extends = "›", precedes = "‹" }
opt.fillchars = { eob = " ", fold = " ", foldopen = "", foldclose = "" }

-- Files / history ------------------------------------------------------------
opt.undofile = true
-- Swap files protect unsaved changes against crashes and warn when the same
-- file is open in a second Neovim. They live in stdpath("state")/swap.
opt.swapfile = true
opt.backup = false
opt.updatetime = 250
opt.timeoutlen = 400
opt.ttimeoutlen = 10
opt.confirm = true
opt.writebackup = false

-- Completion -----------------------------------------------------------------
opt.completeopt = { "menu", "menuone", "noselect" }

-- Folding (treesitter-based; see lua/plugins/treesitter.lua) -----------------
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldcolumn = "1"

-- Misc -----------------------------------------------------------------------
-- Do not save terminal buffers in sessions. They cannot be restored reliably
-- and `:restart`/`:mksession` can fail with "E474: Invalid argument:
-- buftype=terminal" when the buffer is recreated as a normal buffer.
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp", "folds" }
opt.formatoptions = "jcroqlnt"

-- No plugin here uses the remote-plugin providers; disabling them skips their
-- checks (and the :checkhealth warnings about missing pynvim/neovim modules).
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0

vim.g.have_nerd_font = true
