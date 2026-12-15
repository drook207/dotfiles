-- qmlls (Qt QML language server). The command is built per project by
-- lua/config/qmlls.lua: build directory (-b), import paths and the qmlls
-- matching the project's Qt.
return {
  cmd = function(dispatchers, config)
    local root = (config and config.root_dir) or vim.fn.getcwd()
    return vim.lsp.rpc.start(require("config.qmlls").build_cmd(root), dispatchers, { cwd = root })
  end,
  filetypes = { "qml", "qmljs" },
  -- Build the QML type info in the background if the build dir lacks it.
  on_init = function(client)
    require("config.qmlls").ensure_types(client)
  end,
  -- One qmlls per project: the project root of config.util (git root,
  -- superproject for submodules, else outermost CMake project), not the
  -- nearest CMakeLists.txt, which gave each QML subdirectory its own server
  -- without a build directory ("Failed to import <Module>").
  root_dir = function(bufnr, on_dir)
    local path = vim.api.nvim_buf_get_name(bufnr)
    local root = require("config.util").root_for_path(path)
    if not root then
      -- Outside any project (Qt's own QML files reached via gd): reuse the
      -- running qmlls instead of starting one without a build directory.
      local running = vim.lsp.get_clients({ name = "qmlls" })[1]
      root = running and running.root_dir or vim.fs.dirname(path)
    end
    on_dir(root)
  end,
}
