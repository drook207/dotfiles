-- Diff/merge views (maintained fork of sindrets/diffview.nvim); used by
-- gitlab.nvim for MR reviews and on its own for git diffs/history.
return {
  spec = { src = "https://github.com/dlyongemallo/diffview-plus.nvim" },
  config = function()
    local map = vim.keymap.set
    map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Diffview (working tree)" })
    map("n", "<leader>gf", "<cmd>DiffviewFileHistory %<cr>", { desc = "File history" })
    map("n", "<leader>gF", "<cmd>DiffviewFileHistory<cr>", { desc = "Repo history" })
    map("n", "<leader>gq", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" })
  end,
}
