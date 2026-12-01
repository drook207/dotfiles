return {
  spec = { src = "https://github.com/akinsho/bufferline.nvim" },
  config = function()
    require("bufferline").setup({
      options = {
        mode = "buffers",
        diagnostics = "nvim_lsp",
        always_show_bufferline = false,
        show_buffer_close_icons = true,
        show_close_icon = false,
        color_icons = true,
        separator_style = "thin",
        offsets = {
          {
            filetype = "neo-tree",
            text = "Explorer",
            highlight = "Directory",
            text_align = "left",
          },
        },
      },
    })

    local map = vim.keymap.set
    map("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Previous buffer" })
    map("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next buffer" })
    map("n", "<leader>bp", "<cmd>BufferLinePick<cr>", { desc = "Pick buffer" })
    map("n", "<leader>bP", "<cmd>BufferLineTogglePin<cr>", { desc = "Toggle buffer pin" })
    map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
    map("n", "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", { desc = "Close other buffers" })
    map("n", "<leader>br", "<cmd>BufferLineCloseRight<cr>", { desc = "Close buffers to the right" })
    map("n", "<leader>bl", "<cmd>BufferLineCloseLeft<cr>", { desc = "Close buffers to the left" })
  end,
}
