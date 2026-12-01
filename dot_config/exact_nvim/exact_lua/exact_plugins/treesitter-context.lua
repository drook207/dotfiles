return {
  spec = { src = "https://github.com/nvim-treesitter/nvim-treesitter-context" },
  config = function()
    local tsc = require("treesitter-context")
    tsc.setup({ mode = "cursor", max_lines = 3 })
    vim.keymap.set("n", "<leader>ut", function()
      if tsc.enabled() then
        tsc.disable()
      else
        tsc.enable()
      end
    end, { desc = "Toggle treesitter context" })
  end,
}
