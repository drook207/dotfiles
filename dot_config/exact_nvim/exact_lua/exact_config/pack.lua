-- Tiny vim.pack loader.
--
-- Every file in lua/plugins/ describes exactly one plugin:
--
--   return {
--     spec = { src = "https://github.com/owner/repo", version = "main" },
--     config = function() ... end,
--   }
--
-- All specs are added first (so dependencies are on the runtimepath), then the
-- config functions run in the order below. vim.pack does not lazy-load, which
-- keeps the startup path simple and predictable.
local M = {}

-- Order matters only for config functions; all plugins are added first.
M.plugins = {
  -- Dependencies / small helper plugins
  "plugins.plenary",
  "plugins.nui",
  "plugins.devicons",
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
  "plugins.neo-tree",

  -- Editing
  "plugins.mini-ai",
  "plugins.mini-pairs",
  "plugins.mini-surround",
  "plugins.comment",
  "plugins.flash",
  "plugins.yanky",
  "plugins.dial",
  "plugins.treesitter",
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
  "plugins.dressing",
  "plugins.inc-rename",
  "plugins.render-markdown",

  -- Tooling
  "plugins.mason",
  "plugins.cmake-tools",
  "plugins.clangd-extensions",

  -- Debugging
  "plugins.dap",
  "plugins.dap-ui",
  "plugins.dap-virtual-text",
  "plugins.osv",

  -- Testing
  "plugins.neotest",
  "plugins.neotest-gtest",
  "plugins.neotest-golang",
  "plugins.neotest-zig",

  -- Projects / search / AI / GitHub / dotfiles
  "plugins.project",
  "plugins.grug-far",
  "plugins.claudecode",
  "plugins.litee",
  "plugins.gh",
  "plugins.chezmoi-vim",
  "plugins.chezmoi",

  -- Personal plugins (drook207)
  "plugins.qmake-tools",
  "plugins.qt-assist",
  "plugins.qt-docs",
  "plugins.remote-deploy",
}

function M.setup()
  local mods = {}
  local specs = {}

  for _, name in ipairs(M.plugins) do
    local ok, mod = pcall(require, name)
    if ok and type(mod) == "table" and mod.spec then
      mods[name] = mod
      local spec = mod.spec
      if type(spec) == "string" then
        spec = { src = spec }
      end
      specs[#specs + 1] = spec
    else
      vim.notify(("vim.pack: could not load plugin module %q: %s"):format(name, tostring(mod)), vim.log.levels.ERROR)
    end
  end

  if #specs > 0 then
    -- `confirm = false` keeps the first start non-interactive. Installation is
    -- still synchronous, so the first launch can take a while.
    local ok, err = pcall(vim.pack.add, specs, { confirm = false })
    if not ok then
      vim.notify("vim.pack: some plugins failed to install:\n" .. tostring(err), vim.log.levels.ERROR)
    end
  end

  for _, name in ipairs(M.plugins) do
    local mod = mods[name]
    if mod and mod.config then
      local ok, err = pcall(mod.config)
      if not ok then
        vim.notify(("vim.pack: config for %q failed: %s"):format(name, tostring(err)), vim.log.levels.ERROR)
      end
    end
  end
end

return M
