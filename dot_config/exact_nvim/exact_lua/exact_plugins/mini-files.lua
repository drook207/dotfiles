-- File explorer: mini.files (Miller columns in floating windows). Files are
-- created, renamed, moved and deleted by editing the listing like text and
-- synchronizing with "=". Finding files is Telescope's job (<leader><leader>).
--
-- In the explorer: h/l out/in, L open and close, = apply edits, q close,
-- g? help, g. toggle dotfiles, <C-s>/<C-v> open in split, gy copy path,
-- gc set cwd. Deleted entries go to mini.files' trash
-- (stdpath("data")/mini.files/trash), not permanently.
--
-- Borders follow 'winborder' (rounded); MiniFilesBorder links FloatBorder,
-- so it gets the accent of lua/config/highlights.lua. mini.files also sends
-- LSP willRename/didRename, so servers can update imports after a rename.
local show_dotfiles = true

local function filter(entry)
  if entry.name == ".git" then
    return false
  end
  return show_dotfiles or not vim.startswith(entry.name, ".")
end

return {
  spec = { src = "https://github.com/nvim-mini/mini.files" },
  config = function()
    local MiniFiles = require("mini.files")
    MiniFiles.setup({
      content = { filter = filter },
      options = {
        permanent_delete = false,
        -- `nvim <dir>` and `:e <dir>` open mini.files instead of the
        -- built-in read-only directory listing.
        use_as_default_explorer = true,
      },
      windows = {
        preview = true,
        width_focus = 30,
        width_nofocus = 15,
        width_preview = 60,
      },
    })

    -- Open the entry under the cursor in a split of the window the explorer
    -- was started from.
    local function split_open(direction)
      return function()
        local entry = MiniFiles.get_fs_entry()
        if not entry or entry.fs_type ~= "file" then
          return
        end
        local target = MiniFiles.get_explorer_state().target_window
        local new_win
        vim.api.nvim_win_call(target, function()
          vim.cmd(direction .. " split")
          new_win = vim.api.nvim_get_current_win()
        end)
        MiniFiles.set_target_window(new_win)
        MiniFiles.go_in({ close_on_file = true })
      end
    end

    vim.api.nvim_create_autocmd("User", {
      group = vim.api.nvim_create_augroup("UserMiniFiles", { clear = true }),
      pattern = "MiniFilesBufferCreate",
      callback = function(ev)
        local buf = ev.data.buf_id
        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
        end
        map("g.", function()
          show_dotfiles = not show_dotfiles
          MiniFiles.refresh({ content = { filter = filter } })
        end, "Toggle dotfiles")
        map("<C-s>", split_open("belowright horizontal"), "Open in horizontal split")
        map("<C-v>", split_open("belowright vertical"), "Open in vertical split")
        map("gy", function()
          local entry = MiniFiles.get_fs_entry()
          if entry then
            vim.fn.setreg(vim.o.clipboard ~= "" and "+" or '"', entry.path)
            vim.notify("Copied " .. entry.path)
          end
        end, "Copy path")
        map("gc", function()
          local entry = MiniFiles.get_fs_entry()
          if entry then
            local dir = entry.fs_type == "directory" and entry.path or vim.fs.dirname(entry.path)
            vim.fn.chdir(dir)
            vim.notify("cwd: " .. dir)
          end
        end, "Set cwd")
      end,
    })

    -- Toggle: a second press closes the explorer.
    local function open(get_path)
      return function()
        if not MiniFiles.close() then
          MiniFiles.open(get_path(), false)
        end
      end
    end
    local function current_file()
      local name = vim.api.nvim_buf_get_name(0)
      if name ~= "" and vim.bo.buftype == "" and vim.uv.fs_stat(name) then
        return name -- opens its directory with the file focused
      end
      return require("config.util").root()
    end
    local function project_root()
      return require("config.util").root()
    end

    local map = vim.keymap.set
    map("n", "<leader>e", open(current_file), { desc = "Explorer (current file)" })
    map("n", "<leader>fe", open(current_file), { desc = "Explorer (current file)" })
    map("n", "<leader>E", open(project_root), { desc = "Explorer (root dir)" })
    map("n", "<leader>fE", open(vim.fn.getcwd), { desc = "Explorer (cwd)" })
  end,
}
