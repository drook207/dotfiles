-- qmlls launcher: find the active build directory and the qmlls binary that
-- matches the Qt used by the project (CMake presets / compile_commands.json).
local M = {}

local uv = vim.uv or vim.loop

local function read_json(path)
  local f = io.open(path, "r")
  if not f then
    return nil
  end
  local ok, data = pcall(vim.json.decode, f:read("*a"))
  f:close()
  return ok and data or nil
end

local function norm(p)
  if not p or p == "" then
    return nil
  end
  p = vim.fs.normalize(p)
  p = uv.fs_realpath(p) or p
  return (p:gsub("/+$", ""))
end

local function expand(s, root, preset)
  s = s:gsub("%${sourceDir}", function()
    return root
  end)
  s = s:gsub("%${presetName}", function()
    return preset.name
  end)
  s = s:gsub("%$env{([%w_]+)}", function(v)
    return os.getenv(v) or ""
  end)
  return s
end

local function lookup(map, preset, field, key)
  local seen = {}
  local function walk(p)
    if not p or seen[p.name] then
      return nil
    end
    seen[p.name] = true
    local t = p[field]
    if key then
      if type(t) == "table" and t[key] ~= nil then
        local v = t[key]
        return type(v) == "table" and v.value or v
      end
    elseif t ~= nil then
      return t
    end
    local parents = p.inherits
    if type(parents) == "string" then
      parents = { parents }
    end
    for _, name in ipairs(parents or {}) do
      local v = walk(map[name])
      if v ~= nil then
        return v
      end
    end
  end
  return walk(preset)
end

local function is_build_dir(dir)
  return dir and uv.fs_stat(dir .. "/CMakeCache.txt") ~= nil
end

local function inside(path, root)
  return path == root or path:sub(1, #root + 1) == root .. "/"
end

--- Build directory qmlls should read (-b). Order:
--- 1. the build directory selected in cmake-tools (if it belongs to root),
--- 2. compile_commands.json symlinked into the source root,
--- 3. the most recently configured CMake build dir in the usual places
---    (build/, build/*/, build-*/, cmake-build-*/, out/build/*/), which also
---    covers projects without CMakePresets.json.
local function active_build_dir(root)
  local ok, cmake = pcall(require, "cmake-tools")
  if ok and cmake.get_build_directory then
    local ok2, dir = pcall(cmake.get_build_directory)
    dir = ok2 and dir and norm(tostring(dir)) or nil
    if dir and inside(dir, root) and is_build_dir(dir) then
      return dir
    end
  end
  local cc = uv.fs_realpath(root .. "/compile_commands.json")
  if cc and is_build_dir(vim.fs.dirname(cc)) then
    return norm(vim.fs.dirname(cc))
  end
  local best, best_mtime
  for _, pattern in ipairs({ "build", "build/*", "build-*", "cmake-build-*", "out/build/*" }) do
    for _, dir in ipairs(vim.fn.glob(root .. "/" .. pattern, true, true)) do
      local st = uv.fs_stat(dir .. "/CMakeCache.txt")
      if st and (not best_mtime or st.mtime.sec > best_mtime) then
        best, best_mtime = dir, st.mtime.sec
      end
    end
  end
  return best and norm(best)
end

local function first_executable(candidates)
  for _, c in ipairs(candidates) do
    if c and vim.fn.executable(c) == 1 then
      return c
    end
  end
end

--- qmldir files of a build dir; skips third-party and CMake internals.
local function qmldirs(build)
  local found = {}
  for name, kind in
    vim.fs.dir(build, {
      depth = 10,
      skip = function(dir)
        local base = vim.fs.basename(dir)
        return not (base == "_deps" or base == "CMakeFiles" or base:match("^%.rcc") or base == "Testing")
      end,
    })
  do
    if kind == "file" and vim.fs.basename(name) == "qmldir" then
      found[#found + 1] = build .. "/" .. name
    end
  end
  return found
end

--- True if a qmldir references a typeinfo file that does not exist yet.
local function types_missing(build)
  for _, qmldir in ipairs(qmldirs(build)) do
    local f = io.open(qmldir, "r")
    if f then
      for line in f:lines() do
        local ti = line:match("^typeinfo%s+(%S+)")
        if ti and not uv.fs_stat(vim.fs.dirname(qmldir) .. "/" .. ti) then
          f:close()
          return true
        end
      end
      f:close()
    end
  end
  return false
end

-- Build directory used for each root's qmlls (set by build_cmd).
M.build_dirs = {} ---@type table<string, string|false>
-- Roots whose qmlls was started without type info (see ensure_types).
M.types_pending = {} ---@type table<string, boolean>

function M.build_cmd(root)
  local bin, args = nil, {}
  local build = active_build_dir(root)
  M.build_dirs[root] = build or false
  local presets = read_json(root .. "/CMakePresets.json")
  local user = read_json(root .. "/CMakeUserPresets.json")
  if user and user.configurePresets then
    presets = presets or {}
    presets.configurePresets = vim.list_extend(vim.list_extend({}, presets.configurePresets or {}), user.configurePresets)
  end

  if build then
    vim.list_extend(args, { "-b", build })
    if types_missing(build) then
      -- ensure_types() builds the type info and restarts qmlls; until then
      -- qmlls must not start its own (single-job) build in the same dir.
      M.types_pending[root] = true
      table.insert(args, "--no-cmake-calls")
    else
      -- qmlls rebuilds the type info itself (at start and when C++ files
      -- change). Its default is a single job, which made it crawl for
      -- minutes when the build was out of date.
      vim.list_extend(args, { "--cmake-jobs", tostring(uv.available_parallelism()) })
    end

    if presets and presets.configurePresets then
      local map = {}
      for _, p in ipairs(presets.configurePresets) do
        map[p.name] = p
      end

      for _, p in ipairs(presets.configurePresets) do
        local bd = lookup(map, p, "binaryDir")
        if bd and norm(expand(bd, root, p)) == build then
          -- QML_IMPORT_PATH from "environment" (may be ':'-separated).
          local qip = lookup(map, p, "environment", "QML_IMPORT_PATH")
          if qip then
            for path in expand(qip, root, p):gmatch("[^:]+") do
              vim.list_extend(args, { "-I", (path:gsub("/+$", "")) })
            end
          end

          -- Native Qt (linux-gcc): QT_HOST_PATH/qml + matching qmlls.
          local host = lookup(map, p, "cacheVariables", "QT_HOST_PATH")
          local candidates = {}
          if host then
            host = expand(host, root, p):gsub("/+$", "")
            vim.list_extend(args, { "-I", host .. "/qml" })
            table.insert(candidates, host .. "/bin/qmlls")
          end

          -- Cross-SDK: qmlls from the host sysroot of the toolchain.
          local tc = lookup(map, p, "toolchainFile")
          if tc then
            local usr = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(expand(tc, root, p))))
            table.insert(candidates, usr .. "/bin/qmlls")
            table.insert(candidates, usr .. "/libexec/qmlls")
          end

          bin = first_executable(candidates)
          break
        end
      end
    end
  end

  -- Prefer a working system Qt qmlls over a possibly broken Mason wrapper.
  bin = bin
    or first_executable({
      "/usr/lib/qt6/bin/qmlls",
      "/usr/lib64/qt6/bin/qmlls",
      "/usr/libexec/qmlls",
      "qmlls",
    })

  local cmd = { bin or "qmlls" }
  vim.list_extend(cmd, args)
  return cmd
end

-- QML type info --------------------------------------------------------------
-- After `cmake` configure the build dir has the qmldir files and copied QML,
-- but not the .qmltypes of the C++ types (QML_ELEMENT, singletons, …): those
-- come from the build. Without them qmlls cannot resolve the project's own
-- modules. Qt's `all_qmltyperegistrations` target builds just that (moc +
-- qmltyperegistrar, seconds instead of a full build), so ensure_types()
-- builds it in the background when type info is missing and restarts qmlls.
-- Later C++ changes are picked up by qmlls itself (automatic CMake calls,
-- with all cores; see build_cmd).

local state = {} ---@type table<string, "building"|"done"|"hinted">

--- Called from qmlls on_init (lsp/qmlls.lua).
---@param client vim.lsp.Client
function M.ensure_types(client)
  local root = client.root_dir
  if not root or state[root] then
    return -- once per project and session (the restart calls this again)
  end
  local build = M.build_dirs[root]
  if not build then
    if uv.fs_stat(root .. "/CMakeLists.txt") then
      state[root] = "hinted"
      vim.notify(
        "qmlls: no configured CMake build directory, so the project's QML modules are unknown.\n"
          .. "Configure it first (cmake-tools: <leader>Cg / :CMakeGenerate), then :lsp restart qmlls.",
        vim.log.levels.WARN
      )
    end
    return
  end
  if not M.types_pending[root] then
    state[root] = "done"
    return
  end
  M.types_pending[root] = nil
  state[root] = "building"
  local start = uv.hrtime()
  vim.notify("qmlls: building QML type info (all_qmltyperegistrations) …")
  vim.system({ "cmake", "--build", build, "--target", "all_qmltyperegistrations" }, { text = true }, function(res)
    vim.schedule(function()
      state[root] = "done"
      if res.code ~= 0 then
        local msg = vim.trim(((res.stdout or "") .. (res.stderr or "")):sub(-800))
        vim.notify("qmlls: building QML type info failed:\n" .. msg, vim.log.levels.WARN)
        return
      end
      vim.notify(("qmlls: QML type info built (%.0f s), restarting qmlls"):format((uv.hrtime() - start) / 1e9))
      vim.cmd("lsp restart qmlls")
    end)
  end)
end

return M
