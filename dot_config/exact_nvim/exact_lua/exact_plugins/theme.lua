return {
  spec = {
    src = "https://github.com/thesimonho/kanagawa-paper.nvim",
    version = "neovim",
  },
  config = function()
    vim.o.background = "dark"
    vim.cmd.colorscheme("kanagawa-paper-ink")
  end,
}
