-- Shared helpers: project root detection used by lualine, snacks (terminal,
-- lazygit), the project picker and neocmakelsp.
local M = {}

-- Markers for non-CMake projects. CMake is handled separately (see below)
-- because nested CMakeLists.txt files must not create sub-projects.
M.markers = { "go.work", "go.mod", "Cargo.toml", "package.json", "pyproject.toml", "Makefile", "*.pro" }

local function has(dir, name)
  if name:find("*", 1, true) then
    return #vim.fn.glob(dir .. "/" .. name, true, true) > 0
  end
  return vim.uv.fs_stat(dir .. "/" .. name) ~= nil
end

--- Root directory for a file path (not cached).
--- Order: git root > outermost CMake project inside it > nearest other marker.
---@param path string absolute file or directory path
---@return string|nil
function M.root_for_path(path)
  if not path or path == "" then
    return nil
  end
  local git = vim.fs.root(path, ".git")
  if git then
    return git
  end
  -- Outermost directory with CMakeLists.txt / CMakePresets.json.
  local cmake
  for dir in vim.fs.parents(path) do
    if has(dir, "CMakePresets.json") or has(dir, "CMakeLists.txt") then
      cmake = dir
    end
  end
  if cmake then
    return cmake
  end
  for dir in vim.fs.parents(path) do
    for _, m in ipairs(M.markers) do
      if has(dir, m) then
        return dir
      end
    end
  end
  return nil
end

-- Per-buffer cache: the statusline asks on every redraw.
local cache = {} ---@type table<integer, {name: string, root: string|false}>

vim.api.nvim_create_autocmd({ "BufWipeout", "BufFilePost", "DirChanged" }, {
  group = vim.api.nvim_create_augroup("UserRootCache", { clear = true }),
  callback = function(ev)
    if ev.event == "DirChanged" then
      cache = {}
    else
      cache[ev.buf] = nil
    end
  end,
})

--- Project root of a buffer (cached), falling back to the cwd.
---@param buf? integer
---@return string
function M.root(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  local name = vim.api.nvim_buf_get_name(buf)
  local c = cache[buf]
  if not c or c.name ~= name then
    local path = name ~= "" and vim.bo[buf].buftype == "" and name or nil
    c = { name = name, root = path and M.root_for_path(path) or false }
    cache[buf] = c
  end
  return c.root or vim.fn.getcwd()
end

--- Git root of the current buffer, falling back to the cwd.
function M.git_root()
  local name = vim.api.nvim_buf_get_name(0)
  return (name ~= "" and vim.fs.root(name, ".git")) or vim.fn.getcwd()
end

return M
