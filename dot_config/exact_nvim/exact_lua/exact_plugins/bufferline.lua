return {
  spec = { src = "https://github.com/akinsho/bufferline.nvim" },
  config = function()
    require("bufferline").setup({
      options = {
        mode = "buffers",
        -- Delete buffers without closing their windows (see <leader>bd).
        close_command = function(n)
          Snacks.bufdelete(n)
        end,
        right_mouse_command = function(n)
          Snacks.bufdelete(n)
        end,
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
    -- Plain :bdelete closes the window showing the buffer. When that is the
    -- last editor window, neo-tree's close_if_last_window then quits Neovim.
    -- Snacks.bufdelete keeps the window layout and shows another buffer.
    map("n", "<leader>bd", function()
      Snacks.bufdelete()
    end, { desc = "Delete buffer" })
    map("n", "<leader>bD", function()
      Snacks.bufdelete({ force = true })
    end, { desc = "Delete buffer (force)" })
    map("n", "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", { desc = "Close other buffers" })
    map("n", "<leader>br", "<cmd>BufferLineCloseRight<cr>", { desc = "Close buffers to the right" })
    map("n", "<leader>bl", "<cmd>BufferLineCloseLeft<cr>", { desc = "Close buffers to the left" })
  end,
}
