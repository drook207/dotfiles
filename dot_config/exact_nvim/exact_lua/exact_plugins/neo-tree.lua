return {
  spec = { src = "https://github.com/nvim-neo-tree/neo-tree.nvim", version = "v3.x" },
  config = function()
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
          hide_gitignored = false,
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
        require("neo-tree.command").execute(opts)
      end
    end

    local map = vim.keymap.set
    map("n", "<leader>e", execute({ toggle = true, dir = vim.fn.getcwd() }), { desc = "Explorer (cwd)" })
    map("n", "<leader>E", execute({ toggle = true, dir = vim.fn.getcwd() }), { desc = "Explorer (cwd)" })
    map("n", "<leader>fe", execute({ toggle = true, dir = vim.fn.getcwd() }), { desc = "Explorer (cwd)" })
    map("n", "<leader>fE", execute({ toggle = true, dir = vim.fn.getcwd() }), { desc = "Explorer (cwd)" })
    map("n", "<leader>ge", execute({ source = "git_status", toggle = true }), { desc = "Git explorer" })
    map("n", "<leader>be", execute({ source = "buffers", toggle = true }), { desc = "Buffer explorer" })

    -- Open the explorer when Neovim is started with a directory argument.
    vim.api.nvim_create_autocmd("BufEnter", {
      group = vim.api.nvim_create_augroup("NeotreeStartDirectory", { clear = true }),
      once = true,
      callback = function()
        if package.loaded["neo-tree"] then
          return
        end
        local stats = vim.uv.fs_stat(vim.fn.argv(0))
        if stats and stats.type == "directory" then
          require("neo-tree")
        end
      end,
    })
  end,
}
