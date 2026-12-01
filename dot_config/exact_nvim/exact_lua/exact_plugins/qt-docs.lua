-- https://github.com/drook207/qt-docs.nvim
return {
  spec = { src = "https://github.com/drook207/qt-docs.nvim" },
  config = function()
    require("qt-docs").setup({
      -- paths = { "~/Qt/Docs/Qt-6.8.0" }, -- empty = search automatically
      window = "vsplit", -- "float" | "split" | "vsplit" | "tab" | "current"
      map_k = true, -- K: Qt docs if available, otherwise LSP hover
      online = {
        enabled = true,
        base_url = "https://doc.qt.io/qt-6/",
        mode = "render", -- or "browser"
      },
    })

    local map = vim.keymap.set
    map("n", "<leader>qk", "<cmd>QtDocHover<cr>", { desc = "Qt docs: hover" })
    map("n", "<leader>qK", "<cmd>QtDoc<cr>", { desc = "Qt docs: open page" })
    map("n", "<leader>q/", "<cmd>QtDocSearch<cr>", { desc = "Qt docs: search" })
    map("n", "<leader>qb", "<cmd>QtDocBrowser<cr>", { desc = "Qt docs: open in browser" })
  end,
}
