-- Global autocommands.
local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- Extra filetype detection for dotfiles (LazyVim's util.dot extra).
vim.filetype.add({
  extension = { rasi = "rasi", rofi = "rasi", wofi = "rasi" },
  filename = { ["vifmrc"] = "vim" },
  pattern = {
    [".*/waybar/config"] = "jsonc",
    [".*/mako/config"] = "dosini",
    [".*/kitty/.+%.conf"] = "kitty",
    [".*/hypr/.+%.conf"] = "hyprlang",
  },
})

-- Highlight yanked and put text. Nvim 0.13: vim.hl.hl_op + TextPutPost;
-- 0.12 (other machines) only has vim.hl.on_yank for yanks.
local has_hl_op = vim.hl.hl_op ~= nil
vim.api.nvim_create_autocmd(has_hl_op and { "TextYankPost", "TextPutPost" } or "TextYankPost", {
  group = augroup,
  desc = "Highlight yanked/put text",
  callback = function()
    if has_hl_op then
      vim.hl.hl_op({ higroup = "IncSearch", timeout = 150 })
    else
      vim.hl.on_yank({ higroup = "IncSearch", timeout = 150 })
    end
  end,
})

-- Restore the cursor to the last known position.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  desc = "Restore cursor position",
  callback = function(ev)
    if vim.tbl_contains({ "gitcommit", "gitrebase" }, vim.bo[ev.buf].filetype) then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(ev.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Prose filetypes get wrapping and spell checking.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "markdown", "markdown.mdx", "gitcommit", "text", "tex" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Terminal buffers should not show line numbers.
vim.api.nvim_create_autocmd("TermOpen", {
  group = augroup,
  desc = "Terminal window settings",
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
  end,
})

-- Qt Designer for .ui files: <leader>cq (Qt 6 Designer preferred, Qt 5 fallback).
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = augroup,
  pattern = "*.ui",
  callback = function(ev)
    local designer
    for _, c in ipairs({ "designer6", "/usr/lib/qt6/bin/designer", "/usr/lib64/qt6/bin/designer", "designer-qt6", "designer" }) do
      if vim.fn.executable(c) == 1 then
        designer = c
        break
      end
    end
    if not designer then
      return
    end
    vim.keymap.set("n", "<leader>cq", function()
      vim.fn.jobstart({ designer, vim.api.nvim_buf_get_name(ev.buf) }, { detach = true })
    end, { buffer = ev.buf, desc = "Open in Qt Designer" })
  end,
})
