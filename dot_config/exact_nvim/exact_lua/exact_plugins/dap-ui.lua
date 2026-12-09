return {
  spec = { src = "https://github.com/rcarriga/nvim-dap-ui" },
  lazy = true, -- config runs right after startup (lua/config/pack.lua)
  config = function()
    local dap = require("dap")
    local dapui = require("dapui")
    dapui.setup({})

    dap.listeners.before.attach.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.launch.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui_config = function()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui_config = function()
      dapui.close()
    end
  end,
}
