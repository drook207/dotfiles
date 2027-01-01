return {
  spec = {
    src = "https://github.com/Saghen/blink.cmp",
    -- A release tag (not the v1 branch) so blink can download the prebuilt
    -- Rust fuzzy matcher for exactly this version.
    version = vim.version.range("1.*"),
  },
  config = function()
    require("blink.cmp").setup({
      -- "enter": <CR> accepts the selected suggestion, <Up>/<Down> select
      -- items, <Tab>/<S-Tab> jump through snippets. <Tab> first accepts an
      -- AI ghost-text suggestion from minuet (lua/plugins/minuet.lua).
      keymap = {
        preset = "enter",
        ["<C-y>"] = { "select_and_accept", "fallback" },
        ["<Tab>"] = {
          function()
            local ok, vt = pcall(require, "minuet.virtualtext")
            if ok and vt.action.is_visible() then
              vt.action.accept()
              return true
            end
          end,
          "snippet_forward",
          "fallback",
        },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        ghost_text = { enabled = true },
      },
      sources = {
        default = { "lazydev", "lsp", "path", "snippets", "buffer" },
        providers = {
          lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
        },
      },
      -- Rust matcher (typo-tolerant, faster); falls back to Lua with a
      -- warning if the binary cannot be downloaded.
      fuzzy = { implementation = "prefer_rust_with_warning" },
      signature = { enabled = true },
    })
  end,
}
