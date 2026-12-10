-- Snacks with the modules LazyVim enables by default, plus `input`
-- (vim.ui.input). Telescope stays the picker (and handles vim.ui.select via
-- telescope-ui-select), neo-tree the explorer.
local function project_root()
  return require("config.util").root()
end

local function git_root()
  return require("config.util").git_root()
end

-- Navigate out of a split terminal, but keep <C-h/j/k/l> inside a float.
local function term_nav(dir)
  return function(self)
    return self:is_floating() and ("<c-" .. dir .. ">")
      or vim.schedule(function()
        vim.cmd.wincmd(dir)
      end)
  end
end

return {
  spec = { src = "https://github.com/folke/snacks.nvim" },
  config = function()
    require("snacks").setup({
      -- LazyVim defaults
      indent = { enabled = true },
      notifier = { enabled = true },
      scope = {
        enabled = true,
        -- Snacks' scope textobjects can fail with "Invalid cursor line: out
        -- of range" on edge cases. mini.ai already provides ai/ii, so only
        -- keep the scope highlighting and the [i/]i jumps.
        keys = {
          textobject = {
            ii = false,
            ai = false,
          },
        },
      },
      words = { enabled = true },
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      scratch = { enabled = true },
      statuscolumn = { enabled = false },

      -- Keep the user's previous preference (no scrolling animations).
      scroll = { enabled = false },

      -- Telescope/neo-tree already cover these.
      picker = { enabled = false },
      explorer = { enabled = false },
      -- vim.ui.input (rename prompts, plugin inputs); replaces dressing.nvim.
      input = { enabled = true },

      -- Floating terminal, with LazyVim's navigation/hide keys.
      terminal = {
        win = {
          position = "float",
          keys = {
            nav_h = { "<C-h>", term_nav("h"), desc = "Go to left window", expr = true, mode = "t" },
            nav_j = { "<C-j>", term_nav("j"), desc = "Go to lower window", expr = true, mode = "t" },
            nav_k = { "<C-k>", term_nav("k"), desc = "Go to upper window", expr = true, mode = "t" },
            nav_l = { "<C-l>", term_nav("l"), desc = "Go to right window", expr = true, mode = "t" },
            hide_slash = { "<C-/>", "hide", desc = "Hide terminal", mode = "t" },
            hide_underscore = { "<C-_>", "hide", desc = "which_key_ignore", mode = "t" },
          },
        },
      },

      -- LazyVim-style dashboard with Telescope actions.
      dashboard = {
        enabled = true,
        preset = {
          header = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]],
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua require('telescope.builtin').find_files()" },
            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = " ", key = "g", desc = "Find Text", action = ":lua require('telescope.builtin').live_grep()" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua require('telescope.builtin').oldfiles()" },
            { icon = "󰙅 ", key = "p", desc = "Projects", action = ":lua require('config.projects').pick()" },
            { icon = " ", key = "s", desc = "Restore Session", action = ":lua require('persistence').load()" },
            {
              icon = " ",
              key = "c",
              desc = "Config",
              action = ":lua require('telescope.builtin').find_files({ cwd = vim.fn.stdpath('config') })",
            },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        -- The default "startup" section needs lazy.nvim's stats module.
        -- Replace it with a vim.pack-aware plugin counter.
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          function()
            return {
              align = "center",
              text = {
                { "⚡ Neovim loaded ", hl = "footer" },
                { tostring(#vim.pack.get()) .. " plugins", hl = "special" },
              },
            }
          end,
        },
      },
    })

    local map = vim.keymap.set

    -- Floating terminal / lazygit look. NormalFloat is transparent
    -- (plugin/after/transparency.lua) and the theme's FloatBorder is almost
    -- the background colour, so the float gets its own highlights: a slightly
    -- lighter background (the theme's CursorLine bg) and a border/title in the
    -- theme's FloatTitle colour. Recomputed on :colorscheme.
    local function term_highlights()
      local function get(name)
        return vim.api.nvim_get_hl(0, { name = name, link = false })
      end
      local bg = get("CursorLine").bg or get("StatusLine").bg
      local accent = get("FloatTitle").fg or get("Function").fg
      vim.api.nvim_set_hl(0, "SnacksTermFloat", { fg = get("Normal").fg, bg = bg })
      vim.api.nvim_set_hl(0, "SnacksTermBorder", { fg = accent, bg = bg })
      vim.api.nvim_set_hl(0, "SnacksTermTitle", { fg = accent, bg = bg, bold = true })
    end
    term_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("UserSnacksTermHl", { clear = true }),
      callback = term_highlights,
    })

    local function float_win(title)
      return {
        position = "float",
        border = "rounded",
        title = " " .. (title or "Terminal") .. " ",
        title_pos = "center",
        wo = {
          winhighlight = "Normal:SnacksTermFloat,NormalNC:SnacksTermFloat,FloatBorder:SnacksTermBorder,FloatTitle:SnacksTermTitle",
        },
      }
    end

    -- `get_cwd` is called on every keypress, so the directory follows the
    -- current buffer / cwd instead of being fixed at startup.
    local function floatterm(get_cwd)
      return function()
        Snacks.terminal(nil, { cwd = get_cwd(), win = float_win() })
      end
    end

    -- Floating terminal (LazyVim's <leader>ft / <leader>fT).
    map("n", "<leader>ft", floatterm(project_root), { desc = "Terminal (root dir)" })
    map("n", "<leader>fT", floatterm(vim.fn.getcwd), { desc = "Terminal (cwd)" })
    map({ "n", "t" }, "<C-/>", function()
      Snacks.terminal.focus(nil, { cwd = project_root(), win = float_win() })
    end, { desc = "Toggle floating terminal" })
    map({ "n", "t" }, "<C-_>", function()
      Snacks.terminal.focus(nil, { cwd = project_root(), win = float_win() })
    end, { desc = "which_key_ignore" })

    -- Lazygit (LazyVim-style: <leader>gg for the git root, gG for cwd).
    if vim.fn.executable("lazygit") == 1 then
      map("n", "<leader>gg", function()
        Snacks.lazygit({ cwd = git_root(), win = float_win("Lazygit") })
      end, { desc = "Lazygit (root dir)" })
      map("n", "<leader>gG", function()
        Snacks.lazygit({ cwd = vim.fn.getcwd(), win = float_win("Lazygit") })
      end, { desc = "Lazygit (cwd)" })
    end

    -- Jump between LSP references of the word under the cursor (Snacks.words).
    map({ "n", "t" }, "]]", function()
      Snacks.words.jump(vim.v.count1)
    end, { desc = "Next reference" })
    map({ "n", "t" }, "[[", function()
      Snacks.words.jump(-vim.v.count1)
    end, { desc = "Previous reference" })

    -- Snacks notifications / scratch buffers (LazyVim util integration).
    map("n", "<leader>n", function()
      if Snacks.config.picker and Snacks.config.picker.enabled then
        Snacks.picker.notifications()
      else
        Snacks.notifier.show_history()
      end
    end, { desc = "Notification history" })
    map("n", "<leader>un", function()
      Snacks.notifier.hide()
    end, { desc = "Dismiss all notifications" })
    map("n", "<leader>.", function()
      Snacks.scratch()
    end, { desc = "Toggle scratch buffer" })
    map("n", "<leader>S", function()
      Snacks.scratch.select()
    end, { desc = "Select scratch buffer" })
  end,
}
