-- https://github.com/drook207/remote-deploy.nvim
-- Prefix for all keybinds. <leader>r is used by refactoring, <leader>d by DAP,
-- therefore <leader>R ("Remote").
local P = "<leader>R"

return {
  spec = { src = "https://github.com/drook207/remote-deploy.nvim" },
  config = function()
    require("remote-deploy").setup({
      -- Devices (in addition to the ones created with :RemoteDeviceAdd).
      devices = {
        -- { name = "rpi", host = "192.168.1.50", user = "root" },
        -- Yocto SDK with a custom gdb setup (like "Additional Startup Commands" in Qt Creator):
        -- {
        --   name = "potara", host = "192.168.10.20", user = "root",
        --   gdb = "/opt/potara/1.3.0/sysroots/x86_64-pokysdk-linux/usr/bin/aarch64-ttcontrol-linux/aarch64-ttcontrol-linux-gdb",
        --   gdb_init_files = { "~/.config/gdb/potara-remote.gdb" },
        --   gdb_env = { MATCH_BUILD_DIR = "${build_dir}" },
        --   env = { QT_QPA_PLATFORM = "eglfs" },
        -- },
      },
      -- default_device = "rpi",
      backend = "auto", -- "auto" | "cmake" | "qmake"
      debugger = {
        adapter = "gdb", -- GDB >= 14; otherwise "cppdbg"
        -- init_files = { "~/.config/gdb/common.gdb" }, -- for all devices
        -- init_commands = { "set print pretty on" },
      },
    })

    local map = vim.keymap.set
    -- Deploy / run / debug (capital letter = without prior build)
    map("n", P .. "d", "<cmd>RemoteDeploy<cr>", { desc = "Deploy (build + install + rsync)" })
    map("n", P .. "D", "<cmd>RemoteDeploy!<cr>", { desc = "Deploy without build" })
    map("n", P .. "r", "<cmd>RemoteRun<cr>", { desc = "Deploy + start on device" })
    map("n", P .. "R", "<cmd>RemoteRun!<cr>", { desc = "Start without build" })
    map("n", P .. "b", "<cmd>RemoteDebug<cr>", { desc = "Deploy + remote debug" })
    map("n", P .. "B", "<cmd>RemoteDebug!<cr>", { desc = "Remote debug without build" })
    map("n", P .. "l", "<cmd>RemoteDebugLast<cr>", { desc = "Debug again (without deploy)" })
    map("n", P .. "s", "<cmd>RemoteStop<cr>", { desc = "Stop (deploy/program/gdbserver)" })
    -- Devices
    map("n", P .. "g", "<cmd>RemoteDevice<cr>", { desc = "Select device" })
    map("n", P .. "a", "<cmd>RemoteDeviceAdd<cr>", { desc = "Add device" })
    map("n", P .. "x", "<cmd>RemoteDeviceRemove<cr>", { desc = "Remove device" })
    map("n", P .. "e", ":RemoteDeviceSet ", { desc = "Set device field …" })
    map("n", P .. "t", "<cmd>RemoteDeviceTest<cr>", { desc = "Test device" })
    map("n", P .. "k", "<cmd>RemoteCopyId<cr>", { desc = "Copy SSH key" })
    map("n", P .. "h", "<cmd>RemoteShell<cr>", { desc = "Shell on device" })
    -- Info / output
    map("n", P .. "i", "<cmd>RemoteInfo<cr>", { desc = "Info" })
    map("n", P .. "o", "<cmd>RemoteOutput<cr>", { desc = "Toggle output window" })
  end,
}
