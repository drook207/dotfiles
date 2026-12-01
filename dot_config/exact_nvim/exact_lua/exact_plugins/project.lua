return {
  spec = { src = "https://github.com/ahmedkhalf/project.nvim" },
  config = function()
    require("project_nvim").setup({
      detection_methods = { "pattern" },
      patterns = { ".git", "_darcs", ".hg", ".bzr", ".svn", "Makefile", "CMakeLists.txt", "*.pro" },
      -- Do not change Neovim's cwd automatically when a file is opened.
      -- cmake-tools follows DirChanged and telescope searches cwd; both should
      -- keep using the directory Neovim was started in until you switch
      -- projects explicitly with <leader>fp.
      manual_mode = true,
    })
    pcall(function()
      require("telescope").load_extension("projects")
    end)
    vim.keymap.set("n", "<leader>fp", "<cmd>Telescope projects<cr>", { desc = "Projects" })
  end,
}
