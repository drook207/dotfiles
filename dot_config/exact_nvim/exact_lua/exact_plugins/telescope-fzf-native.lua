-- Native fzf sorter for Telescope (fzf syntax: 'exact ^prefix suffix$ !not).
-- Built with `make` (Windows: CMake) after install/update (build hook in lua/config/pack.lua);
-- `:PackBuild telescope-fzf-native.nvim` rebuilds it by hand.
local win = vim.fn.has("win32") == 1

local function lib_path(path)
  return path .. (win and "/build/libfzf.dll" or "/build/libfzf.so")
end

local function build(path)
  local cmds = { { "make" } }
  if win then
    -- --fresh: the generator may differ from the last build
    local configure = { "cmake", "--fresh", "-S.", "-Bbuild", "-DCMAKE_BUILD_TYPE=Release", "-DCMAKE_POLICY_VERSION_MINIMUM=3.5" }
    -- CMake finds Visual Studio by itself, but not a MinGW on PATH
    if vim.fn.executable("cl") == 0 and vim.fn.executable("gcc") == 1 and vim.fn.executable("mingw32-make") == 1 then
      vim.list_extend(configure, { "-G", "MinGW Makefiles" })
    end
    cmds = { configure, { "cmake", "--build", "build", "--config", "Release", "--target", "install" } }
  end
  for _, cmd in ipairs(cmds) do
    local res = vim.system(cmd, { cwd = path }):wait()
    if res.code ~= 0 then
      error(cmd[1] .. " failed:\n" .. (res.stderr or "") .. (res.stdout or ""))
    end
  end
end

return {
  spec = { src = "https://github.com/nvim-telescope/telescope-fzf-native.nvim" },
  build = build,
  config = function()
    local path = vim.pack.get({ "telescope-fzf-native.nvim" })[1].path
    if not vim.uv.fs_stat(lib_path(path)) then
      -- Installed before the build hook existed (or the build was removed).
      vim.notify("telescope-fzf-native: building libfzf …")
      local ok, err = pcall(build, path)
      if not ok then
        vim.notify("telescope-fzf-native: " .. err, vim.log.levels.ERROR)
        return
      end
    end
    require("telescope").load_extension("fzf")
  end,
}
