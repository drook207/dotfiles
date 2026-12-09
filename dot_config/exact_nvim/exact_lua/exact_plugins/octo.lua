-- GitHub issues / PRs / reviews through the gh CLI (replaces gh.nvim + litee).
-- Buffer-local mappings inside Octo buffers: `:h octo-mappings`, or
-- `:Octo actions` / <leader>Ga for a picker of everything available.
return {
  spec = { src = "https://github.com/pwntester/octo.nvim" },
  lazy = true,
  config = function()
    require("octo").setup({
      picker = "telescope",
      enable_builtin = true,
      default_merge_method = "squash",
    })

    -- Octo buffers are markdown: use its treesitter highlighting.
    vim.treesitter.language.register("markdown", "octo")

    local map = vim.keymap.set
    map("n", "<leader>GG", "<cmd>Octo<cr>", { desc = "Octo (all commands)" })
    map("n", "<leader>Ga", "<cmd>Octo actions<cr>", { desc = "Actions" })
    map("n", "<leader>Gi", "<cmd>Octo issue list<cr>", { desc = "List issues" })
    map("n", "<leader>GI", "<cmd>Octo issue search<cr>", { desc = "Search issues" })
    map("n", "<leader>Gn", "<cmd>Octo issue create<cr>", { desc = "New issue" })
    map("n", "<leader>Gp", "<cmd>Octo pr list<cr>", { desc = "List PRs" })
    map("n", "<leader>GP", "<cmd>Octo pr search<cr>", { desc = "Search PRs" })
    map("n", "<leader>Gc", "<cmd>Octo pr create<cr>", { desc = "Create PR" })
    map("n", "<leader>Go", "<cmd>Octo pr checkout<cr>", { desc = "Checkout PR" })
    map("n", "<leader>Gd", "<cmd>Octo pr diff<cr>", { desc = "PR diff" })
    map("n", "<leader>Grs", "<cmd>Octo review start<cr>", { desc = "Start review" })
    map("n", "<leader>Grr", "<cmd>Octo review resume<cr>", { desc = "Resume review" })
    map("n", "<leader>Grc", "<cmd>Octo review comments<cr>", { desc = "Pending comments" })
    map("n", "<leader>Grm", "<cmd>Octo review submit<cr>", { desc = "Submit review" })
    map("n", "<leader>Grd", "<cmd>Octo review discard<cr>", { desc = "Discard review" })
    map("n", "<leader>GR", "<cmd>Octo repo list<cr>", { desc = "List repos" })
    map("n", "<leader>Gs", "<cmd>Octo search<cr>", { desc = "Search GitHub" })
  end,
}
