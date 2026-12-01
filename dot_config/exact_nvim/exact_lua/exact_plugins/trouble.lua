return {
  spec = { src = "https://github.com/folke/trouble.nvim" },
  config = function()
    require("trouble").setup({})

    local map = vim.keymap.set
    map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics" })
    map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer diagnostics" })
    map("n", "<leader>xL", "<cmd>Trouble loclist toggle<cr>", { desc = "Location list" })
    map("n", "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix list" })
    map("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols" })
    map("n", "<leader>cS", "<cmd>Trouble lsp toggle focus=false<cr>", { desc = "LSP references/symbols" })
  end,
}
