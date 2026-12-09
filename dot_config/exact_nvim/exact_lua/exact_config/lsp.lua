-- Built-in LSP setup. Server configs live in lsp/<server>.lua and are loaded
-- by Neovim when `vim.lsp.enable()` is called.
--
-- Completion (including LSP suggestions) is handled by blink.cmp; its
-- <CR>/<Up>/<Down> keymaps are configured in lua/plugins/blink-cmp.lua.
local M = {}
local map = vim.keymap.set

-- Use Neovim's built-in inlay hints and enable them by default.
-- Toggle per buffer with <leader>uh (see lua/config/keymaps.lua).
vim.lsp.inlay_hint.enable(true)

-- Virtual text everywhere except the cursor line; the cursor line shows the
-- full messages as virtual lines below it (long clang-tidy messages are no
-- longer cut off). Toggle with <leader>uv (lua/config/toggles.lua).
M.virtual_text = {
  spacing = 4,
  source = "if_many",
  prefix = "●",
}

vim.diagnostic.config({
  virtual_text = vim.tbl_extend("force", M.virtual_text, { current_line = false }),
  virtual_lines = { current_line = true },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
    header = "",
    prefix = "",
  },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
  callback = function(ev)
    local bufnr = ev.buf
    local function buf_map(mode, lhs, rhs, desc)
      map(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end

    -- Navigation.
    buf_map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    buf_map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    buf_map("n", "gI", vim.lsp.buf.implementation, "Go to implementation")
    buf_map("n", "gy", vim.lsp.buf.type_definition, "Go to type definition")

    -- References in a Telescope picker. `gr` is nowait so it does not wait
    -- for Neovim's default gr* mappings (grn/gra/… are covered by
    -- <leader>cr/<leader>ca).
    local function references()
      require("telescope.builtin").lsp_references({ include_declaration = false })
    end
    map("n", "gr", references, { buffer = bufnr, nowait = true, desc = "References" })
    buf_map("n", "<leader>gr", references, "References (Telescope)")

    -- Code actions / rename.
    buf_map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")

    -- inc-rename needs an expr mapping so its command-line preview works.
    -- Calling `:IncRename` via vim.cmd() breaks the preview and raises E31.
    map("n", "<leader>cr", function()
      local ok, inc_rename = pcall(require, "inc_rename")
      if ok then
        return ":" .. inc_rename.config.cmd_name .. " " .. vim.fn.expand("<cword>")
      end
      return ":lua vim.lsp.buf.rename()<cr>"
    end, { buffer = bufnr, expr = true, desc = "Rename symbol" })

    -- Diagnostics.
    buf_map("n", "<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
    buf_map("n", "<leader>cl", function()
      vim.cmd("checkhealth vim.lsp")
    end, "LSP health")

    -- C/C++ helpers from clangd_extensions.nvim.
    if vim.tbl_contains({ "c", "cpp", "objc", "objcpp", "cuda" }, vim.bo[bufnr].filetype) then
      buf_map("n", "<leader>ch", "<cmd>ClangdSwitchSourceHeader<cr>", "Switch source/header")
      buf_map("n", "<leader>cA", "<cmd>ClangdAST<cr>", "Clangd AST")
      buf_map("n", "<leader>ci", "<cmd>ClangdSymbolInfo<cr>", "Clangd symbol info")
    end
  end,
})

-- One config file per server is in lsp/. Servers not installed on the system
-- are simply not started; :checkhealth vim.lsp shows the state.
vim.lsp.enable({
  "bashls",
  "clangd",
  "docker_compose_language_service",
  "dockerls",
  "gopls",
  "jsonls",
  "lua_ls",
  "marksman",
  "neocmakelsp",
  "qmlls",
  "taplo",
  "yamlls",
  "zls",
})

return M
