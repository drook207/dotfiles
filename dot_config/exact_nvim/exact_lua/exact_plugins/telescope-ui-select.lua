-- vim.ui.select through Telescope (code actions, cmake-tools/qmake-tools
-- menus, …). Replaces dressing.nvim (archived); vim.ui.input is snacks.input.
return {
  spec = { src = "https://github.com/nvim-telescope/telescope-ui-select.nvim" },
  config = function()
    pcall(require("telescope").load_extension, "ui-select")
  end,
}
