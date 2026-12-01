return {
  spec = { src = "https://github.com/stevearc/dressing.nvim" },
  config = function()
    require("dressing").setup({
      input = {
        border = "rounded",
      },
      select = {
        backend = { "telescope", "builtin" },
        builtin = { border = "rounded" },
      },
    })
  end,
}
