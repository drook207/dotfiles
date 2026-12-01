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

local function active_build_dir(root)
  local ok, cmake = pcall(require, "cmake-tools")
  if ok and cmake.get_build_directory then
    local ok2, dir = pcall(cmake.get_build_directory)
    dir = ok2 and dir and norm(tostring(dir)) or nil
    if dir and vim.fn.isdirectory(dir) == 1 then
      return dir
    end
  end
  local cc = uv.fs_realpath(root .. "/compile_commands.json")
  if cc then
    return norm(vim.fs.dirname(cc))
  end
end

local function first_executable(candidates)
  for _, c in ipairs(candidates) do
    if c and vim.fn.executable(c) == 1 then
      return c
    end
  end
end

function M.build_cmd(root)
  local bin, args = nil, {}
  local build = active_build_dir(root)
  local presets = read_json(root .. "/CMakePresets.json")

  if build then
    vim.list_extend(args, { "-b", build })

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

return M
