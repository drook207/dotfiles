return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { { ".luarc.json", ".luarc.jsonc", "stylua.toml", ".stylua.toml" }, ".git" },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = {
        globals = { "vim" },
        disable = { "missing-fields" },
      },
      -- workspace.library is filled by lazydev.nvim (lua/plugins/lazydev.lua).
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
      hint = { enable = true },
      completion = { callSnippet = "Replace" },
    },
  },
}
