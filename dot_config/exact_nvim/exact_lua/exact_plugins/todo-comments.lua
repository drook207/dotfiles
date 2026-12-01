return {
  spec = { src = "https://github.com/folke/todo-comments.nvim" },
  config = function()
    require("todo-comments").setup({})
    local map = vim.keymap.set
    map("n", "<leader>st", "<cmd>TodoTelescope<cr>", { desc = "Todo comments" })
    map("n", "<leader>xT", "<cmd>TodoTrouble<cr>", { desc = "Todo comments (Trouble)" })
  end,
}
