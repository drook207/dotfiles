return {
  spec = { src = "https://github.com/nvim-treesitter/nvim-treesitter-context" },
  config = function()
    local tsc = require("treesitter-context")
    tsc.setup({ mode = "cursor", max_lines = 3 })
    -- <leader>ut toggle: lua/config/toggles.lua
  end,
}
