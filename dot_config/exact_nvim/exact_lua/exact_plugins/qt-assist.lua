-- https://github.com/drook207/qt-assist.nvim
return {
  spec = { src = "https://github.com/drook207/qt-assist.nvim" },
  config = function()
    require("qt-assist").setup({
      naming = {
        member_prefixes = { "m_", "m", "_" }, -- bool mFoo -> foo
        getter = "{name}", -- bool foo()
        bool_getter = nil, -- e.g. "is{Name}"
        setter = "set{Name}", -- void setFoo()
        setter_param = "{name}",
        signal = "{name}Changed", -- void fooChanged()
      },
      property = {
        full = "Q_PROPERTY({type} {name} READ {getter} WRITE {setter} NOTIFY {signal} FINAL)",
      },
      signal = { emit = "emit", keyword = "signals" },
      definitions = "source", -- bodies into the .cpp
      missing_namespace = "create", -- create missing namespaces in the .cpp
      namespace_style = "nested", -- namespace a::b {
      source = { create_missing = "ask" },
      auto_save = false,
    })

    local map = vim.keymap.set
    map({ "n", "x" }, "<leader>qa", "<cmd>QtAssist<cr>", { desc = "Qt Assist: actions" })
    map("n", "<leader>qp", "<cmd>QtAssist property<cr>", { desc = "Qt Assist: Q_PROPERTY + member" })
    map({ "n", "x" }, "<leader>qg", "<cmd>QtAssist getset<cr>", { desc = "Qt Assist: getter/setter" })
    map("n", "<leader>qd", "<cmd>QtAssist define<cr>", { desc = "Qt Assist: create definition" })
    map("n", "<leader>qD", "<cmd>QtAssist define_all<cr>", { desc = "Qt Assist: all missing definitions" })
    map("n", "<leader>qm", "<cmd>QtAssist move<cr>", { desc = "Qt Assist: move definition to .cpp" })
    map("n", "<leader>qs", "<cmd>QtAssistSwitch<cr>", { desc = "Qt Assist: switch header/source" })
  end,
}
