return {
  spec = { src = "https://github.com/lewis6991/gitsigns.nvim" },
  config = function()
    local gs = require("gitsigns")
    gs.setup({
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      current_line_blame = false,
    })

    local map = vim.keymap.set
    map("n", "]h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, { desc = "Next git hunk" })
    map("n", "[h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, { desc = "Previous git hunk" })
    map("n", "<leader>ghs", gs.stage_hunk, { desc = "Stage hunk" })
    map("n", "<leader>ghr", gs.reset_hunk, { desc = "Reset hunk" })
    map("n", "<leader>ghS", gs.stage_buffer, { desc = "Stage buffer" })
    map("n", "<leader>ghR", gs.reset_buffer, { desc = "Reset buffer" })
    map("n", "<leader>ghp", gs.preview_hunk, { desc = "Preview hunk" })
    map("n", "<leader>ghb", function()
      gs.blame_line({ full = true })
    end, { desc = "Blame line" })
    map("n", "<leader>ghd", gs.diffthis, { desc = "Diff this" })
    map("n", "<leader>ght", gs.preview_hunk_inline, { desc = "Preview hunk inline" })
    map("n", "<leader>ghw", gs.toggle_word_diff, { desc = "Toggle word diff" })
  end,
}
