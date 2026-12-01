return {
  spec = { src = "https://github.com/nvim-mini/mini.ai" },
  config = function()
    require("mini.ai").setup({ n_lines = 500 })
  end,
}
