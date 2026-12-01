return {
  spec = { src = "https://github.com/MagicDuck/grug-far.nvim" },
  config = function()
    require("grug-far").setup({})
    vim.keymap.set("n", "<leader>sR", "<cmd>GrugFar<cr>", { desc = "Search and replace (grug-far)" })
  end,
}
