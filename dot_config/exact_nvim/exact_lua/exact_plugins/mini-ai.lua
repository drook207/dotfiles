-- Text objects. Treesitter-based ones (queries from
-- nvim-treesitter-textobjects) like in LazyVim:
--   af/if function, ac/ic class, aa/ia argument (mini.ai built-in), ao/io
--   block/conditional/loop, at/it tag, ad/id digits, ae/ie word segment,
--   ag/ig whole buffer, au/iu function call. aL/iL: "last" variant
--   (aLf = previous function); al/il are Nvim's built-in buffer/line.
return {
  spec = { src = "https://github.com/nvim-mini/mini.ai" },
  config = function()
    local ai = require("mini.ai")
    local ts = ai.gen_spec.treesitter
    ai.setup({
      n_lines = 500,
      -- "Last" textobjects on aL/iL: al/il are built-in in Nvim 0.13 (whole
      -- buffer / current line without surrounding white space).
      mappings = {
        around_last = "aL",
        inside_last = "iL",
      },
      custom_textobjects = {
        o = ts({
          a = { "@block.outer", "@conditional.outer", "@loop.outer" },
          i = { "@block.inner", "@conditional.inner", "@loop.inner" },
        }),
        f = ts({ a = "@function.outer", i = "@function.inner" }),
        c = ts({ a = "@class.outer", i = "@class.inner" }),
        t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" },
        d = { "%f[%d]%d+" },
        e = {
          { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
          "^().*()$",
        },
        g = function()
          local from = { line = 1, col = 1 }
          local to = { line = vim.fn.line("$"), col = math.max(vim.fn.getline("$"):len(), 1) }
          return { from = from, to = to }
        end,
        u = ai.gen_spec.function_call(),
        U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }),
      },
    })
  end,
}
