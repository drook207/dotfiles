-- LazyVim-style statusline.
-- Cached per buffer (config.util); the statusline asks on every redraw.
local function project_root()
  return require("config.util").root()
end

local function pretty_path()
  return function()
    local path = vim.fn.expand("%:p")
    if path == "" then
      return ""
    end

    local root = project_root()
    local rel = vim.fs.relpath(root, path) or vim.fn.fnamemodify(path, ":~:.")
    if vim.bo.modified then
      rel = rel .. " ●"
    end
    if vim.bo.readonly then
      rel = rel .. " 󰌾"
    end
    return rel
  end
end

-- Project name; hidden when the statusline is narrower than this, so the
-- file path keeps the space instead of both being truncated.
local root_dir_min_width = 100

local function root_dir()
  return {
    function()
      return "󱉭 " .. vim.fs.basename(project_root())
    end,
    cond = function()
      local width = vim.o.laststatus == 3 and vim.o.columns or vim.api.nvim_win_get_width(0)
      return width >= root_dir_min_width
    end,
  }
end

-- Trouble symbols are created lazily so lualine can load before trouble.setup().
local trouble_symbols
local function get_trouble_symbols()
  if trouble_symbols then
    return trouble_symbols
  end
  local ok, trouble = pcall(require, "trouble")
  if not ok or not trouble.statusline then
    return nil
  end
  local ok_symbols, symbols = pcall(trouble.statusline, {
    mode = "symbols",
    groups = {},
    title = false,
    filter = { range = true },
    format = "{kind_icon}{symbol.name:Normal}",
    hl_group = "lualine_c_normal",
  })
  if ok_symbols and symbols then
    trouble_symbols = symbols
  end
  return trouble_symbols
end

return {
  spec = { src = "https://github.com/nvim-lualine/lualine.nvim" },
  config = function()
    local icons = {
      diagnostics = {
        Error = " ",
        Warn = " ",
        Hint = " ",
        Info = " ",
      },
      git = {
        added = " ",
        modified = " ",
        removed = " ",
      },
    }

    local lualine_c = {
      root_dir(),
      {
        "diagnostics",
        symbols = {
          error = icons.diagnostics.Error,
          warn = icons.diagnostics.Warn,
          info = icons.diagnostics.Info,
          hint = icons.diagnostics.Hint,
        },
      },
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      { pretty_path() },
      {
        function(self)
          local symbols = get_trouble_symbols()
          return symbols and symbols.get(self) or ""
        end,
        cond = function()
          local symbols = get_trouble_symbols()
          return symbols ~= nil and vim.b.trouble_lualine ~= false and symbols.has()
        end,
      },
    }

    local lualine_x = {
      -- Spinner while an AI ghost-text request runs (lua/plugins/minuet.lua).
      { require("minuet.lualine"), display_name = "provider" },
      {
        function()
          return "  " .. require("dap").status()
        end,
        cond = function()
          return package.loaded["dap"] ~= nil and require("dap").status() ~= ""
        end,
      },
      {
        function()
          local ok, rd = pcall(require, "remote-deploy")
          return ok and rd.statusline() or ""
        end,
        cond = function()
          local ok, rd = pcall(require, "remote-deploy")
          return ok and rd.statusline() ~= ""
        end,
      },
      {
        "diff",
        symbols = {
          added = icons.git.added,
          modified = icons.git.modified,
          removed = icons.git.removed,
        },
        source = function()
          local gitsigns = vim.b.gitsigns_status_dict
          if gitsigns then
            return {
              added = gitsigns.added,
              modified = gitsigns.changed,
              removed = gitsigns.removed,
            }
          end
        end,
      },
    }

    require("lualine").setup({
      options = {
        theme = "auto",
        globalstatus = vim.o.laststatus == 3,
        disabled_filetypes = {
          statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" },
        },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = lualine_c,
        lualine_x = lualine_x,
        lualine_y = {
          { "progress", separator = " ", padding = { left = 1, right = 0 } },
          { "location", padding = { left = 0, right = 1 } },
        },
        lualine_z = {
          function()
            return " " .. os.date("%R")
          end,
        },
      },
      extensions = { "quickfix", "trouble", "man", "mason", "nvim-dap-ui" },
    })
  end,
}
