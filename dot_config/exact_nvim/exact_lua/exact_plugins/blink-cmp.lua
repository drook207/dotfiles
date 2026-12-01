return {
  spec = {
    src = "https://github.com/Saghen/blink.cmp",
    version = "v1",
  },
  config = function()
    require("blink.cmp").setup({
      -- "enter": <CR> accepts the selected suggestion, <Up>/<Down> select
      -- items, <Tab>/<S-Tab> jump through snippets.
      keymap = {
        preset = "enter",
        ["<C-y>"] = { "select_and_accept", "fallback" },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        ghost_text = { enabled = true },
      },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
      fuzzy = { implementation = "lua" },
      signature = { enabled = true },
    })
  end,
}
