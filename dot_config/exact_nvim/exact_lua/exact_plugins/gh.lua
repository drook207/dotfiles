return {
  spec = { src = "https://github.com/ldelossa/gh.nvim" },
  config = function()
    require("litee.lib").setup()
    require("litee.gh").setup({})

    local map = vim.keymap.set
    map("n", "<leader>Gcc", "<cmd>GHCloseCommit<cr>", { desc = "Close commit" })
    map("n", "<leader>Gce", "<cmd>GHExpandCommit<cr>", { desc = "Expand commit" })
    map("n", "<leader>Gco", "<cmd>GHOpenToCommit<cr>", { desc = "Open to commit" })
    map("n", "<leader>Gcp", "<cmd>GHPopOutCommit<cr>", { desc = "Pop out commit" })
    map("n", "<leader>Gcz", "<cmd>GHCollapseCommit<cr>", { desc = "Collapse commit" })
    map("n", "<leader>Gip", "<cmd>GHPreviewIssue<cr>", { desc = "Preview issue" })
    map("n", "<leader>Gio", "<cmd>GHOpenIssue<cr>", { desc = "Open issue" })
    map("n", "<leader>Glt", "<cmd>LTPanel<cr>", { desc = "Toggle Litee panel" })
    map("n", "<leader>Gpc", "<cmd>GHClosePR<cr>", { desc = "Close PR" })
    map("n", "<leader>Gpd", "<cmd>GHPRDetails<cr>", { desc = "PR details" })
    map("n", "<leader>Gpe", "<cmd>GHExpandPR<cr>", { desc = "Expand PR" })
    map("n", "<leader>Gpo", "<cmd>GHOpenPR<cr>", { desc = "Open PR" })
    map("n", "<leader>Gpp", "<cmd>GHPopOutPR<cr>", { desc = "Pop out PR" })
    map("n", "<leader>Gpr", "<cmd>GHRefreshPR<cr>", { desc = "Refresh PR" })
    map("n", "<leader>Gpt", "<cmd>GHOpenToPR<cr>", { desc = "Open to PR" })
    map("n", "<leader>Gpz", "<cmd>GHCollapsePR<cr>", { desc = "Collapse PR" })
    map("n", "<leader>Grb", "<cmd>GHStartReview<cr>", { desc = "Begin review" })
    map("n", "<leader>Grc", "<cmd>GHCloseReview<cr>", { desc = "Close review" })
    map("n", "<leader>Grd", "<cmd>GHDeleteReview<cr>", { desc = "Delete review" })
    map("n", "<leader>Gre", "<cmd>GHExpandReview<cr>", { desc = "Expand review" })
    map("n", "<leader>Grs", "<cmd>GHSubmitReview<cr>", { desc = "Submit review" })
    map("n", "<leader>Grz", "<cmd>GHCollapseReview<cr>", { desc = "Collapse review" })
    map("n", "<leader>Gtc", "<cmd>GHCreateThread<cr>", { desc = "Create thread" })
    map("n", "<leader>Gtn", "<cmd>GHNextThread<cr>", { desc = "Next thread" })
    map("n", "<leader>Gtt", "<cmd>GHToggleThread<cr>", { desc = "Toggle thread" })
  end,
}
