-- Native fzf sorter for Telescope (fzf syntax: 'exact ^prefix suffix$ !not).
-- Built with `make` after install/update (build hook in lua/config/pack.lua);
-- `:PackBuild telescope-fzf-native.nvim` rebuilds it by hand.
local function lib_path(path)
  return path .. "/build/libfzf.so"
end

local function build(path)
  local res = vim.system({ "make" }, { cwd = path }):wait()
  if res.code ~= 0 then
    error("make failed:\n" .. (res.stderr or "") .. (res.stdout or ""))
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
