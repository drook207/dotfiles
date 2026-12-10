return {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--fallback-style=llvm",
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  -- One clangd per project: the same root as telescope/statusline
  -- (config.util), so files in git submodules belong to the superproject
  -- instead of starting a second clangd (clangd still finds the
  -- superproject's compile_commands.json by searching upward).
  root_dir = function(bufnr, on_dir)
    local path = vim.api.nvim_buf_get_name(bufnr)
    local root = require("config.util").root_for_path(path)
      or vim.fs.root(bufnr, { ".clangd", "compile_commands.json", "compile_flags.txt", "meson.build", "build.ninja" })
    if not root then
      -- Outside any project (system/third-party headers reached via gd):
      -- reuse the running clangd instead of starting one per directory.
      local running = vim.lsp.get_clients({ name = "clangd" })[1]
      root = running and running.root_dir or vim.fs.dirname(path)
    end
    on_dir(root)
  end,
}
