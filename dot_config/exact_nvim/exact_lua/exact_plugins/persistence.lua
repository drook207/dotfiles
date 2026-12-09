-- Sessions per working directory (and git branch), saved on exit.
-- <leader>o… : restore / last / select / don't save this one.
return {
  spec = { src = "https://github.com/folke/persistence.nvim" },
  config = function()
    local p = require("persistence")
    p.setup({})
    local map = vim.keymap.set
    map("n", "<leader>os", p.load, { desc = "Restore session (cwd)" })
    map("n", "<leader>ol", function()
      p.load({ last = true })
    end, { desc = "Restore last session" })
    map("n", "<leader>oS", p.select, { desc = "Select session" })
    map("n", "<leader>od", p.stop, { desc = "Don't save current session" })
  end,
}
