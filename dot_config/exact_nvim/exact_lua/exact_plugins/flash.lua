return {
  spec = { src = "https://github.com/folke/flash.nvim" },
  config = function()
    require("flash").setup({})
    local map = vim.keymap.set
    map({ "n", "x", "o" }, "s", function()
      require("flash").jump()
    end, { desc = "Flash jump" })
    map({ "n", "x", "o" }, "S", function()
      require("flash").treesitter()
    end, { desc = "Flash treesitter" })
    map("n", "<C-s>", function()
      require("flash").toggle()
    end, { desc = "Toggle flash search" })
  end,
}
