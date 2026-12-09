-- Tiny vim.pack loader.
--
-- Every file in lua/plugins/ describes exactly one plugin:
--
--   return {
--     spec = { src = "https://github.com/owner/repo", version = "main" },
--     config = function() ... end,
--     -- optional:
--     build = function(path) ... end, -- after install/update (e.g. `make`)
--     lazy = true,                    -- run config after startup (VeryLazy)
--   }
--
-- All specs are added first (so every plugin is on the runtimepath), then the
-- config functions run in the order below. `lazy = true` only defers the
-- config function to right after VimEnter: the first screen is drawn sooner,
-- and the plugin's keymaps exist a moment later. Use it only for plugins that
-- nothing else needs during startup (no statusline components, no
-- FileType/BufRead handlers for files given on the command line).
--
-- Commands:
--   :PackUpdate [name …]  update plugins (shows a confirmation buffer)
--   :PackClean            delete plugins that are no longer in M.plugins
--   :PackBuild [name …]   re-run build hooks
local M = {}

-- Order matters only for config functions; all plugins are added first.
M.plugins = {
  -- Dependencies / small helper plugins
  "plugins.plenary",
  "plugins.nui",
  "plugins.nvim-nio",
  "plugins.friendly-snippets",
  "plugins.schema-store",
  "plugins.mini-icons",

  -- UI / navigation
  "plugins.which-key",
  "plugins.theme",
  "plugins.bufferline",
  "plugins.lualine",
  "plugins.gitsigns",
  "plugins.telescope",
  "plugins.telescope-fzf-native",
  "plugins.telescope-ui-select",
  "plugins.neo-tree",

  -- Editing
  "plugins.treesitter",
  "plugins.treesitter-textobjects",
  "plugins.mini-ai",
  "plugins.mini-pairs",
  "plugins.mini-surround",
  "plugins.flash",
  "plugins.yanky",
  "plugins.dial",
  "plugins.treesitter-context",
  "plugins.ts-autotag",
  "plugins.blink-cmp",

  -- Formatting / linting / diagnostics
  "plugins.conform",
  "plugins.nvim-lint",
  "plugins.trouble",
  "plugins.todo-comments",

  -- UI helpers
  "plugins.snacks",
  "plugins.inc-rename",
  "plugins.render-markdown",
  "plugins.persistence",

  -- Tooling
  "plugins.mason",
  "plugins.lazydev",
  "plugins.cmake-tools",
  "plugins.clangd-extensions",

  -- Debugging (lazy)
  "plugins.dap",
  "plugins.dap-ui",
  "plugins.dap-virtual-text",
  "plugins.osv",

  -- Testing (lazy)
  "plugins.neotest",
  "plugins.neotest-gtest",
  "plugins.neotest-golang",
  "plugins.neotest-zig",

  -- Search / AI / GitHub / dotfiles
  "plugins.grug-far",
  "plugins.claudecode",
  "plugins.octo",
  "plugins.diffview",
  "plugins.gitlab-vim",
  "plugins.chezmoi-vim",
  "plugins.chezmoi",

  -- Personal plugins (drook207)
  "plugins.qmake-tools",
  "plugins.qt-assist",
  "plugins.qt-docs",
  "plugins.remote-deploy",
}

local mods = {} ---@type table<string, table> plugin name -> module

local function plugin_name(spec)
  return spec.name or spec.src:gsub("%.git$", ""):match("[^/]+$")
end

local function run_build(name, path)
  local mod = mods[name]
  if not (mod and mod.build) then
    return
  end
  local ok, err = pcall(mod.build, path)
  if not ok then
    vim.notify(("vim.pack: build for %s failed: %s"):format(name, err), vim.log.levels.ERROR)
  end
end

local function run_config(name, mod)
  if not mod.config then
    return
  end
  local ok, err = pcall(mod.config)
  if not ok then
    vim.notify(("vim.pack: config for %q failed: %s"):format(name, tostring(err)), vim.log.levels.ERROR)
  end
end

local function create_commands()
  local function names_complete()
    return vim.tbl_map(function(p)
      return p.spec.name
    end, vim.pack.get())
  end

  vim.api.nvim_create_user_command("PackUpdate", function(opts)
    vim.pack.update(#opts.fargs > 0 and opts.fargs or nil)
  end, { nargs = "*", complete = names_complete, desc = "Update plugins" })

  vim.api.nvim_create_user_command("PackClean", function()
    local unused = vim.tbl_map(
      function(p)
        return p.spec.name
      end,
      vim.tbl_filter(function(p)
        return not p.active
      end, vim.pack.get())
    )
    if #unused == 0 then
      vim.notify("vim.pack: nothing to clean")
      return
    end
    local choice = vim.fn.confirm("Delete unused plugins?\n\n" .. table.concat(unused, "\n"), "&Yes\n&No", 2)
    if choice == 1 then
      vim.pack.del(unused)
      vim.notify("vim.pack: deleted " .. table.concat(unused, ", "))
    end
  end, { desc = "Delete plugins that are not in lua/config/pack.lua" })

  vim.api.nvim_create_user_command("PackBuild", function(opts)
    for _, p in ipairs(vim.pack.get(#opts.fargs > 0 and opts.fargs or nil)) do
      run_build(p.spec.name, p.path)
    end
  end, { nargs = "*", complete = names_complete, desc = "Re-run plugin build hooks" })
end

function M.setup()
  local specs = {}
  local loaded = {} ---@type {name: string, mod: table}[]

  for _, modname in ipairs(M.plugins) do
    local ok, mod = pcall(require, modname)
    if ok and type(mod) == "table" and mod.spec then
      local spec = type(mod.spec) == "string" and { src = mod.spec } or mod.spec
      local name = plugin_name(spec)
      mods[name] = mod
      loaded[#loaded + 1] = { name = modname, mod = mod }
      specs[#specs + 1] = spec
    else
      vim.notify(("vim.pack: could not load plugin module %q: %s"):format(modname, tostring(mod)), vim.log.levels.ERROR)
    end
  end

  -- Build hooks must be registered before vim.pack.add() installs anything.
  vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("UserPackBuild", { clear = true }),
    callback = function(ev)
      local kind = ev.data.kind
      if kind == "install" or kind == "update" then
        run_build(ev.data.spec.name, ev.data.path)
      end
    end,
  })

  if #specs > 0 then
    -- `confirm = false` keeps the first start non-interactive. Installation is
    -- still synchronous, so the first launch can take a while.
    local ok, err = pcall(vim.pack.add, specs, { confirm = false })
    if not ok then
      vim.notify("vim.pack: some plugins failed to install:\n" .. tostring(err), vim.log.levels.ERROR)
    end
  end

  local deferred = {}
  for _, item in ipairs(loaded) do
    if item.mod.lazy then
      deferred[#deferred + 1] = item
    else
      run_config(item.name, item.mod)
    end
  end

  if #deferred > 0 then
    local function run_deferred()
      for _, item in ipairs(deferred) do
        run_config(item.name, item.mod)
      end
      vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
    end
    if vim.v.vim_did_enter == 1 then
      vim.schedule(run_deferred)
    else
      vim.api.nvim_create_autocmd("VimEnter", {
        once = true,
        callback = function()
          vim.schedule(run_deferred)
        end,
      })
    end
  end

  create_commands()
end

return M
