return {
  cmd = function(dispatchers, config)
    local root = (config and config.root_dir)
      or vim.fs.root(0, { "CMakePresets.json", "CMakeLists.txt", ".git" })
      or vim.fn.getcwd()
    return vim.lsp.rpc.start(require("config.qmlls").build_cmd(root), dispatchers, { cwd = root })
  end,
  filetypes = { "qml", "qmljs" },
  root_markers = { "CMakePresets.json", "CMakeLists.txt", ".git" },
}
