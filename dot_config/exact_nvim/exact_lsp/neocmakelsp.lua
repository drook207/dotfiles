-- neocmakelsp. Two things matter here:
--
-- * root_dir: with plain `root_markers = { "CMakeLists.txt", ... }` every
--   subdirectory that has its own CMakeLists.txt became a separate root, so a
--   second (third, …) neocmakelsp instance was started per subproject. The
--   root is now the git root or the outermost CMake project
--   (config.util.root_for_path), so one project = one server.
-- * init_options: formatting is done by conform (cmake-format) and linting by
--   nvim-lint (cmake-lint). Letting the server do both as well produced
--   duplicate diagnostics, and `scan_cmake_in_package` scans every CMake
--   package on the system at startup, which caused request timeouts.
return {
  cmd = { "neocmakelsp", "stdio" },
  filetypes = { "cmake" },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    if fname ~= "" then
      on_dir(require("config.util").root_for_path(fname) or vim.fs.dirname(fname))
    end
  end,
  init_options = {
    format = { enable = false },
    lint = { enable = false },
    scan_cmake_in_package = false,
    semantic_token = false,
  },
}
