return {
  spec = { src = "https://github.com/nvim-telescope/telescope.nvim" },
  config = function()
    local telescope = require("telescope")
    local builtin = require("telescope.builtin")

    telescope.setup({
      pickers = {
        -- ripgrep lists files (respects .gitignore, includes dotfiles).
        find_files = {
          find_command = { "rg", "--files", "--color=never", "--hidden", "--glob=!**/.git/*" },
        },
      },
      extensions = {
        -- Loaded in lua/plugins/telescope-fzf-native.lua.
        fzf = {
          fuzzy = true,
          override_generic_sorter = true,
          override_file_sorter = true,
          case_mode = "smart_case",
        },
      },
      defaults = {
        prompt_prefix = "  ",
        selection_caret = " ",
        -- Paths relative to the picker's directory (the project root for
        -- the search pickers below). "smart" shortened paths against every
        -- path seen in the session and prefixed them with "../".
        -- "truncate" only cuts the start when a path is too long.
        path_display = { "truncate" },
        mappings = {
          i = {
            ["<C-u>"] = false,
            ["<C-d>"] = false,
          },
        },
        -- live_grep/grep_string: ripgrep incl. hidden files, never .git.
        vimgrep_arguments = {
          "rg",
          "--color=never",
          "--no-heading",
          "--with-filename",
          "--line-number",
          "--column",
          "--smart-case",
          "--hidden",
          "--glob=!**/.git/*",
        },
        file_ignore_patterns = {
          "%.git/",
          "node_modules/",
          "%f[%w_]build/", -- only a directory named exactly "build"
          "%.cache/",
        },
      },
    })

    local map = vim.keymap.set
    -- Search pickers start at the project root of the current file
    -- (config.util: git root / outermost CMake project), like LazyVim.
    -- Uppercase variants search the cwd instead.
    local function root(picker)
      return function()
        builtin[picker]({ cwd = require("config.util").root() })
      end
    end
    map("n", "<leader><leader>", root("find_files"), { desc = "Find files (root dir)" })
    map("n", "<leader>sf", root("find_files"), { desc = "Find files (root dir)" })
    map("n", "<leader>sF", builtin.find_files, { desc = "Find files (cwd)" })
    map("n", "<leader>sg", root("live_grep"), { desc = "Live grep (root dir)" })
    map("n", "<leader>sG", builtin.live_grep, { desc = "Live grep (cwd)" })
    map({ "n", "x" }, "<leader>sw", root("grep_string"), { desc = "Grep word/selection (root dir)" })
    map({ "n", "x" }, "<leader>sW", builtin.grep_string, { desc = "Grep word/selection (cwd)" })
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
