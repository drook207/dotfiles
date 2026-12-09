return {
  spec = { src = "https://github.com/gbprod/yanky.nvim" },
  config = function()
    -- Only sync the ring with the system clipboard when a provider is
    -- configured (lua/config/options.lua; OSC 52 over SSH); otherwise yanky
    -- would raise "clipboard: No provider".
    local sync_clipboard = vim.o.clipboard ~= ""

    require("yanky").setup({
      system_clipboard = {
        enabled = sync_clipboard,
        sync_with_ring = sync_clipboard,
      },
      highlight = { timer = 150 },
    })

    -- Telescope extension for the yank history (telescope is configured first).
    pcall(function()
      require("telescope").load_extension("yank_history")
    end)

    local map = vim.keymap.set
    map({ "n", "x" }, "<leader>p", function()
      local ok = pcall(function()
        require("telescope").extensions.yank_history.yank_history({})
      end)
      if not ok then
        vim.cmd("YankyRingHistory")
      end
    end, { desc = "Open yank history" })
    map({ "n", "x" }, "y", "<Plug>(YankyYank)", { desc = "Yank text" })
    map({ "n", "x" }, "p", "<Plug>(YankyPutAfter)", { desc = "Put after" })
    map({ "n", "x" }, "P", "<Plug>(YankyPutBefore)", { desc = "Put before" })
    map({ "n", "x" }, "gp", "<Plug>(YankyGPutAfter)", { desc = "Put after selection" })
    map({ "n", "x" }, "gP", "<Plug>(YankyGPutBefore)", { desc = "Put before selection" })
    map("n", "[y", "<Plug>(YankyCycleForward)", { desc = "Cycle yank forward" })
    map("n", "]y", "<Plug>(YankyCycleBackward)", { desc = "Cycle yank backward" })
    map("n", "]p", "<Plug>(YankyPutIndentAfterLinewise)", { desc = "Put indented after" })
    map("n", "[p", "<Plug>(YankyPutIndentBeforeLinewise)", { desc = "Put indented before" })
    map("n", ">p", "<Plug>(YankyPutIndentAfterShiftRight)", { desc = "Put and indent right" })
    map("n", "<p", "<Plug>(YankyPutIndentAfterShiftLeft)", { desc = "Put and indent left" })
    map("n", "=p", "<Plug>(YankyPutAfterFilter)", { desc = "Put after filter" })
    map("n", "=P", "<Plug>(YankyPutBeforeFilter)", { desc = "Put before filter" })
  end,
}
