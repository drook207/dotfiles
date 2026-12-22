-- Debugging with nvim-dap + codelldb (installed by Mason).
local function get_args(config)
  local args = type(config.args) == "function" and (config.args() or {}) or config.args or {}
  local args_str = type(args) == "table" and table.concat(args, " ") or args
  config = vim.deepcopy(config)
  config.args = function()
    local new_args = vim.fn.expand(vim.fn.input("Run with args: ", args_str))
    return require("dap.utils").splitstr(new_args)
  end
  return config
end

return {
  spec = { src = "https://github.com/mfussenegger/nvim-dap" },
  lazy = true, -- config runs right after startup (lua/config/pack.lua)
  config = function()
    local dap = require("dap")

    -- On Windows, Mason's bin/ only has a .cmd wrapper; start the real program.
    local win = vim.fn.has("win32") == 1
    local mason = vim.fn.stdpath("data") .. "/mason"

    dap.adapters.codelldb = {
      type = "server",
      port = "${port}",
      executable = {
        command = win and mason .. "/packages/codelldb/extension/adapter/codelldb.exe" or mason .. "/bin/codelldb",
        args = { "--port", "${port}" },
        detached = not win,
      },
    }

    local function codelldb_config()
      return {
        {
          name = "Launch file",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
        {
          name = "Attach to process",
          type = "codelldb",
          request = "attach",
          pid = require("dap.utils").pick_process,
          cwd = "${workspaceFolder}",
        },
      }
    end

    dap.configurations.c = codelldb_config()
    dap.configurations.cpp = codelldb_config()
    dap.configurations.rust = codelldb_config()

    vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })

    local map = vim.keymap.set
    map("n", "<leader>dB", function()
      dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
    end, { desc = "Breakpoint condition" })
    map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
    map("n", "<leader>dc", dap.continue, { desc = "Run/continue" })
    map("n", "<leader>da", function()
      dap.continue({ before = get_args })
    end, { desc = "Run with args" })
    map("n", "<leader>dC", dap.run_to_cursor, { desc = "Run to cursor" })
    map("n", "<leader>dg", dap.goto_, { desc = "Go to line (no execute)" })
    map("n", "<leader>di", dap.step_into, { desc = "Step into" })
    map("n", "<leader>dj", dap.down, { desc = "Down" })
    map("n", "<leader>dk", dap.up, { desc = "Up" })
    map("n", "<leader>dl", dap.run_last, { desc = "Run last" })
    map("n", "<leader>do", dap.step_out, { desc = "Step out" })
    map("n", "<leader>dO", dap.step_over, { desc = "Step over" })
    map("n", "<leader>dP", dap.pause, { desc = "Pause" })
    map("n", "<leader>dr", dap.repl.toggle, { desc = "Toggle REPL" })
    map("n", "<leader>ds", dap.session, { desc = "Session" })
    map("n", "<leader>dt", dap.terminate, { desc = "Terminate" })
    map("n", "<leader>dw", function()
      require("dap.ui.widgets").hover()
    end, { desc = "Widgets" })
  end,
}
