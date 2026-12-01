-- Mason manages the external LSP servers, formatters and linters. It adds its
-- bin directory to PATH during setup (init.lua does it earlier as well, so
-- built-in LSP can find the servers before the UI is opened).
return {
  spec = { src = "https://github.com/mason-org/mason.nvim" },
  config = function()
    require("mason").setup({
      ui = { border = "rounded" },
    })
  end,
}
