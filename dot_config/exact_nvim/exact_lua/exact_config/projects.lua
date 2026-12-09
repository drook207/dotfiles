-- Recent projects + Telescope picker (<leader>fp). Replaces project.nvim,
-- which is unmaintained, only learned projects via :ProjectRoot in manual
-- mode, and recorded sub-directories with their own CMakeLists.txt as
-- separate projects.
--
-- Every opened file records its project root (config.util.root_for_path:
-- git root / outermost CMake project / other markers). The cwd is never
-- changed automatically; picking a project does `:cd` (cmake-tools and
-- telescope follow the cwd) and opens find_files there.
local M = {}

local util = require("config.util")
local file = vim.fn.stdpath("data") .. "/projects.json"
local max_entries = 100
local list ---@type string[]|nil  most recent first
local dirty = false

local function load()
  if list then
    return list
  end
  list = {}
  local f = io.open(file, "r")
  if f then
    local ok, data = pcall(vim.json.decode, f:read("*a"))
    f:close()
    if ok and type(data) == "table" then
      list = data
    end
  else
    -- One-time import from project.nvim; sub-directories collapse to their
    -- real project root.
    local old = io.open(vim.fn.stdpath("data") .. "/project_nvim/project_history", "r")
    if old then
      for line in old:lines() do
        local root = vim.fn.isdirectory(line) == 1 and (util.root_for_path(line) or line) or nil
        if root and not vim.tbl_contains(list, root) then
          list[#list + 1] = root
        end
      end
      old:close()
      dirty = true
    end
  end
  return list
end

local function save()
  if not dirty or not list then
    return
  end
  vim.fn.mkdir(vim.fs.dirname(file), "p")
  local f = io.open(file, "w")
  if f then
    f:write(vim.json.encode(list))
    f:close()
    dirty = false
  end
end

--- Move `dir` to the front of the list.
function M.add(dir)
  if not dir or dir == "" then
    return
  end
  local l = load()
  if l[1] == dir then
    return
  end
  for i = #l, 1, -1 do
    if l[i] == dir then
      table.remove(l, i)
    end
  end
  table.insert(l, 1, dir)
  while #l > max_entries do
    table.remove(l)
  end
  dirty = true
end

--- Recent project roots, most recent first.
function M.list()
  return vim.deepcopy(load())
end

function M.remove(dir)
  local l = load()
  for i = #l, 1, -1 do
    if l[i] == dir then
      table.remove(l, i)
      dirty = true
    end
  end
end

function M.pick()
  local ok = pcall(require, "telescope")
  if not ok then
    vim.notify("projects: telescope not available", vim.log.levels.ERROR)
    return
  end
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local actions = require("telescope.actions")
  local state = require("telescope.actions.state")

  local function finder()
    local items = vim.tbl_filter(function(d)
      return vim.fn.isdirectory(d) == 1
    end, load())
    return finders.new_table({
      results = items,
      entry_maker = function(dir)
        local display = vim.fs.basename(dir) .. "  " .. vim.fn.fnamemodify(dir, ":~")
        return { value = dir, display = display, ordinal = display }
      end,
    })
  end

  pickers
    .new({}, {
      prompt_title = "Projects  (<C-d> remove)",
      finder = finder(),
      sorter = conf.generic_sorter({}),
      attach_mappings = function(bufnr, map)
        actions.select_default:replace(function()
          local entry = state.get_selected_entry()
          actions.close(bufnr)
          if entry then
            vim.cmd.cd(vim.fn.fnameescape(entry.value))
            M.add(entry.value)
            require("telescope.builtin").find_files({ cwd = entry.value })
          end
        end)
        map({ "i", "n" }, "<C-d>", function()
          local entry = state.get_selected_entry()
          if entry then
            M.remove(entry.value)
            state.get_current_picker(bufnr):refresh(finder(), { reset_prompt = false })
          end
        end)
        return true
      end,
    })
    :find()
end

function M.setup()
  local group = vim.api.nvim_create_augroup("UserProjects", { clear = true })
  vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(ev)
      if vim.bo[ev.buf].buftype ~= "" then
        return
      end
      local name = vim.api.nvim_buf_get_name(ev.buf)
      M.add(name ~= "" and util.root_for_path(name) or nil)
    end,
  })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "FocusLost" }, { group = group, callback = save })
  vim.keymap.set("n", "<leader>fp", M.pick, { desc = "Projects" })
end

return M
