return {
  spec = { src = "https://github.com/monaqa/dial.nvim" },
  config = function()
    local augend = require("dial.augend")
    require("dial.config").augends:register_group({
      default = {
        augend.integer.alias.decimal,
        augend.integer.alias.hex,
        augend.constant.alias.bool,
        augend.constant.new({
          elements = { "&&", "||" },
          word = false,
          cyclic = true,
        }),
      },
    })

    local map = vim.keymap.set
    map("n", "<C-a>", function()
      require("dial.map").manipulate("increment", "normal")
    end, { desc = "Increment" })
    map("n", "<C-x>", function()
      require("dial.map").manipulate("decrement", "normal")
    end, { desc = "Decrement" })
    map("x", "<C-a>", function()
      require("dial.map").manipulate("increment", "visual")
    end, { desc = "Increment" })
    map("x", "<C-x>", function()
      require("dial.map").manipulate("decrement", "visual")
    end, { desc = "Decrement" })
    map("n", "g<C-a>", function()
      require("dial.map").manipulate("increment", "gnormal")
    end, { desc = "Increment (g)" })
    map("n", "g<C-x>", function()
      require("dial.map").manipulate("decrement", "gnormal")
    end, { desc = "Decrement (g)" })
  end,
}
