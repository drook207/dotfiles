-- Treesitter text objects. The queries (@function.outer, @class.inner, …)
-- are used by mini.ai (af/if, ac/ic, aa/ia — lua/plugins/mini-ai.lua); this
-- file adds the ]f/[f, ]F/[F, ]k/[k jumps.
return {
  spec = {
    src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
    version = "main",
  },
  config = function()
    require("nvim-treesitter-textobjects").setup({
      move = { set_jumps = true },
    })

    local move = require("nvim-treesitter-textobjects.move")
    local function m(lhs, fn, query, desc)
      vim.keymap.set({ "n", "x", "o" }, lhs, function()
        move[fn](query, "textobjects")
      end, { desc = desc })
    end
    m("]f", "goto_next_start", "@function.outer", "Next function start")
    m("[f", "goto_previous_start", "@function.outer", "Previous function start")
    m("]F", "goto_next_end", "@function.outer", "Next function end")
    m("[F", "goto_previous_end", "@function.outer", "Previous function end")
    m("]k", "goto_next_start", "@class.outer", "Next class start")
    m("[k", "goto_previous_start", "@class.outer", "Previous class start")
  end,
}
