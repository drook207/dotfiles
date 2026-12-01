return {
  spec = { src = "https://github.com/nvim-telescope/telescope.nvim" },
  config = function()
    local telescope = require("telescope")
    local builtin = require("telescope.builtin")

    telescope.setup({
      defaults = {
        prompt_prefix = "  ",
        selection_caret = " ",
        path_display = { "smart" },
        mappings = {
          i = {
            ["<C-u>"] = false,
            ["<C-d>"] = false,
          },
        },
        file_ignore_patterns = {
          "%.git/",
          "node_modules/",
          "build/",
          "%.cache/",
        },
      },
    })

    local map = vim.keymap.set
    map("n", "<leader><leader>", builtin.find_files, { desc = "Find files" })
    map("n", "<leader>sf", builtin.find_files, { desc = "Find files" })
    map("n", "<leader>sg", builtin.live_grep, { desc = "Live grep" })
    map("n", "<leader>sw", builtin.grep_string, { desc = "Grep word under cursor" })
    map("n", "<leader>sd", builtin.diagnostics, { desc = "Diagnostics" })
    map("n", "<leader>sb", builtin.buffers, { desc = "Buffers" })
    map("n", "<leader>sh", builtin.help_tags, { desc = "Help tags" })
    map("n", "<leader>sk", builtin.keymaps, { desc = "Keymaps" })
    map("n", "<leader>sr", builtin.resume, { desc = "Resume last picker" })
    map("n", "<leader>s.", builtin.oldfiles, { desc = "Recent files" })
    map("n", "<leader>s/", builtin.current_buffer_fuzzy_find, { desc = "Search current buffer" })
    map("n", "<leader>ss", builtin.builtin, { desc = "Telescope pickers" })
    map("n", "<leader>bb", builtin.buffers, { desc = "Buffers" })
    map("n", "<leader>fr", builtin.oldfiles, { desc = "Recent files" })

    -- Git pickers.
    map("n", "<leader>gs", builtin.git_status, { desc = "Git status" })
    map("n", "<leader>gc", builtin.git_commits, { desc = "Git commits" })
    map("n", "<leader>gb", builtin.git_branches, { desc = "Git branches" })
    map("n", "<leader>gt", builtin.git_stash, { desc = "Git stash" })
  end,
}
