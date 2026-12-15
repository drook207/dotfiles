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
    local mc = require("config.util").multicursor_active
    -- Normal mode: dial, except during a multicursor session (Nvim 0.13),
    -- where the built-in keys act at every cursor (g<C-a> numbers them).
    local function normal(lhs, fn)
      return function()
        if mc() then
          return lhs
        end
        return require("dial.map")[fn]()
      end
    end
    map("n", "<C-a>", normal("<C-a>", "inc_normal"), { expr = true, desc = "Increment" })
    map("n", "<C-x>", normal("<C-x>", "dec_normal"), { expr = true, desc = "Decrement" })
    map("n", "g<C-a>", normal("g<C-a>", "inc_gnormal"), { expr = true, desc = "Increment (g) / number cursors" })
    map("n", "g<C-x>", normal("g<C-x>", "dec_gnormal"), { expr = true, desc = "Decrement (g)" })
    map("x", "<C-a>", function()
      require("dial.map").manipulate("increment", "visual")
    end, { desc = "Increment" })
    map("x", "<C-x>", function()
      require("dial.map").manipulate("decrement", "visual")
    end, { desc = "Decrement" })
  end,
}
