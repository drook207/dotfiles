-- Types for editing this config with lua_ls: adds Neovim's runtime and, on
-- demand, the plugin a `require("…")` refers to to lua_ls' workspace
-- library. Without it lua_ls only knew $VIMRUNTIME (no plugin types,
-- "undefined global Snacks").
return {
  spec = { src = "https://github.com/folke/lazydev.nvim" },
  config = function()
    require("lazydev").setup({
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    })
  end,
}
