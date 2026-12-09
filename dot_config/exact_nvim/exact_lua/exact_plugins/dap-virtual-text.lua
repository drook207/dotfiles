return {
  spec = { src = "https://github.com/theHamsta/nvim-dap-virtual-text" },
  lazy = true, -- config runs right after startup (lua/config/pack.lua)
  config = function()
    require("nvim-dap-virtual-text").setup({})
  end,
}
