-- <leader>u… toggles via Snacks.toggle: which-key shows each toggle's current
-- state (on/off icon) next to its key. Loaded after the plugins.
local toggle = Snacks.toggle

toggle.diagnostics():map("<leader>ud")
toggle.option("relativenumber", { name = "Relative numbers" }):map("<leader>uL")
toggle.line_number():map("<leader>ul")
toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
toggle.option("spell", { name = "Spelling" }):map("<leader>us")
toggle.option("conceallevel", { off = 0, on = 2, name = "Conceal" }):map("<leader>uc")
toggle.inlay_hints():map("<leader>uh")
toggle.treesitter():map("<leader>uT")
toggle.indent():map("<leader>ug")
toggle.words():map("<leader>uW")
toggle.zoom():map("<leader>wm"):map("<leader>uZ")

-- Diagnostics as virtual lines below the cursor line (full message text)
-- instead of virtual text at the end of the line.
toggle
  .new({
    id = "virtual_lines",
    name = "Diagnostic virtual lines",
    get = function()
      return vim.diagnostic.config().virtual_lines ~= false
    end,
    set = function(state)
      -- With virtual lines on, the cursor line shows no virtual text (no
      -- duplicates); with them off, virtual text is shown on every line.
      local virtual_text = vim.deepcopy(require("config.lsp").virtual_text)
      if state then
        virtual_text.current_line = false
      end
      vim.diagnostic.config({
        virtual_lines = state and { current_line = true } or false,
        virtual_text = virtual_text,
      })
    end,
  })
  :map("<leader>uv")

toggle
  .new({
    id = "treesitter_context",
    name = "Treesitter context",
    get = function()
      return require("treesitter-context").enabled()
    end,
    set = function(state)
      require("treesitter-context")[state and "enable" or "disable"]()
    end,
  })
  :map("<leader>ut")

-- Format on save (lua/plugins/conform.lua): vim.g.autoformat globally,
-- vim.b.autoformat per buffer (overrides the global value).
toggle
  .new({
    id = "autoformat",
    name = "Format on save (global)",
    get = function()
      return vim.g.autoformat ~= false
    end,
    set = function(state)
      vim.g.autoformat = state
      vim.b.autoformat = nil
    end,
  })
  :map("<leader>uf")

toggle
  .new({
    id = "autoformat_buffer",
    name = "Format on save (buffer)",
    get = function()
      if vim.b.autoformat ~= nil then
        return vim.b.autoformat
      end
      return vim.g.autoformat ~= false
    end,
    set = function(state)
      vim.b.autoformat = state
    end,
  })
  :map("<leader>uF")

-- Built-in undo tree (Neovim 0.12).
vim.keymap.set("n", "<leader>uu", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd("Undotree")
end, { desc = "Undo tree" })
