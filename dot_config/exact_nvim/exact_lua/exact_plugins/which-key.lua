return {
  spec = { src = "https://github.com/folke/which-key.nvim" },
  config = function()
    require("which-key").setup({
      preset = "classic",
      -- Classic layout (full width at the bottom) but with a border; its
      -- colour comes from WhichKeyBorder (lua/config/highlights.lua).
      win = {
        border = "rounded",
        title = true,
        title_pos = "center",
      },
      spec = {
        { "<leader>a", group = "ai" },
        { "<leader>b", group = "buffer" },
        { "<leader>c", group = "code" },
        { "<leader>C", group = "cmake" },
        { "<leader>Cf", group = "current file" },
        { "<leader>Cs", group = "select" },
        { "<leader>Cp", group = "preset" },
        { "<leader>Cq", group = "quick" },
        { "<leader>Co", group = "open" },
        { "<leader>Cx", group = "close" },
        { "<leader>CX", group = "stop" },
        { "<leader>d", group = "debug" },
        { "<leader>f", group = "file" },
        { "<leader>g", group = "git" },
        { "<leader>G", group = "github (octo)" },
        { "<leader>Gr", group = "review" },
        { "<leader>o", group = "session" },
        { "<leader>q", group = "qt" },
        { "<leader>Q", group = "qmake" },
        { "<leader>Qa", group = "qmake args" },
        { "<leader>Qs", group = "select" },
        { "<leader>Qt", group = "build type" },
        { "<leader>Qo", group = "open" },
        { "<leader>Qx", group = "close" },
        { "<leader>QC", group = "configs" },
        { "<leader>QK", group = "kits" },
        { "<leader>R", group = "remote" },
        { "<leader>s", group = "search" },
        { "<leader>t", group = "test" },
        { "<leader>u", group = "ui" },
        { "<leader>w", group = "windows" },
        { "<leader>x", group = "diagnostics" },
      },
    })
  end,
}
