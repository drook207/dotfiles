return {
  spec = { src = "https://github.com/nvim-neo-tree/neo-tree.nvim", version = "v3.x" },
  config = function()
    -- Starting `nvim <dir>` opens neo-tree through its netrw hijack
    -- (filesystem.hijack_netrw_behavior, default "open_default").
    require("neo-tree").setup({
      close_if_last_window = true,
      popup_border_style = "rounded",
      enable_git_status = true,
      enable_diagnostics = true,
      sources = { "filesystem", "buffers", "git_status" },
      source_selector = {
        winbar = true,
        statusline = false,
      },
      default_component_configs = {
        indent = { padding = 0 },
      },
      filesystem = {
        bind_to_cwd = false,
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        filtered_items = {
          visible = false,
          hide_dotfiles = false,
          -- Hides build/ & co. (and avoids file watchers on them when
          -- expanded). Press H in neo-tree to show hidden items.
          hide_gitignored = true,
        },
      },
      buffers = {
        follow_current_file = { enabled = true },
      },
      git_status = {
        window = { position = "float" },
      },
      window = {
        width = 32,
        mappings = {
          ["l"] = "open",
          ["h"] = "close_node",
          ["<space>"] = "none",
          ["o"] = "open",
          ["s"] = "open_split",
          ["v"] = "open_vsplit",
          ["t"] = "open_tabnew",
          ["Y"] = {
            function(state)
              local node = state.tree:get_node()
              local path = node:get_id()
              local reg = vim.o.clipboard ~= "" and "+" or '"'
              vim.fn.setreg(reg, path, "c")
            end,
            desc = "Copy path to clipboard",
          },
        },
      },
    })

    local function execute(opts)
      return function()
        -- Resolve the cwd when the key is pressed, not at startup.
        require("neo-tree.command").execute(vim.tbl_extend("force", { dir = vim.fn.getcwd() }, opts))
      end
    end

    -- Like LazyVim: lowercase = project root of the current file
    -- (config.util), uppercase = cwd.
    local function root_explorer()
      require("neo-tree.command").execute({ toggle = true, dir = require("config.util").root() })
    end

    local map = vim.keymap.set
    map("n", "<leader>e", root_explorer, { desc = "Explorer (root dir)" })
    map("n", "<leader>fe", root_explorer, { desc = "Explorer (root dir)" })
    map("n", "<leader>E", execute({ toggle = true }), { desc = "Explorer (cwd)" })
    map("n", "<leader>fE", execute({ toggle = true }), { desc = "Explorer (cwd)" })
    map("n", "<leader>ge", execute({ source = "git_status", toggle = true }), { desc = "Git explorer" })
    map("n", "<leader>be", execute({ source = "buffers", toggle = true }), { desc = "Buffer explorer" })
  end,
}
