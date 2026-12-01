return {
  spec = { src = "https://github.com/xvzc/chezmoi.nvim" },
  config = function()
    require("chezmoi").setup({
      edit = { watch = false, force = false },
      notification = { on_open = true, on_apply = true, on_watch = false },
    })
    pcall(function()
      require("telescope").load_extension("chezmoi")
    end)
    vim.keymap.set("n", "<leader>sz", "<cmd>ChezmoiEdit<cr>", { desc = "Edit chezmoi file" })
  end,
}
