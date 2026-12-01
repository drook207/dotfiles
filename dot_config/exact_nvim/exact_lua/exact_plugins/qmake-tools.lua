-- https://github.com/drook207/qmake-tools.nvim
-- local checkout instead: spec = { src = "https://github.com/drook207/qmake-tools.nvim", name = "qmake-tools.nvim" }
return {
  spec = { src = "https://github.com/drook207/qmake-tools.nvim" },
  config = function()
    require("qmake-tools").setup({})

    local map = vim.keymap.set
    -- Core workflow
    map("n", "<leader>Qg", "<cmd>QMakeGenerate<cr>", { desc = "Generate" })
    map("n", "<leader>Qb", "<cmd>QMakeBuild<cr>", { desc = "Build" })
    map("n", "<leader>QB", "<cmd>QMakeRebuild<cr>", { desc = "Clean + build" })
    map("n", "<leader>Qr", "<cmd>QMakeRun<cr>", { desc = "Run target" })
    map("n", "<leader>Qc", "<cmd>QMakeClean<cr>", { desc = "Clean" })
    map("n", "<leader>Ql", "<cmd>QMakeRunArgs<cr>", { desc = "Set launch args" })

    -- qmake arguments
    map("n", "<leader>Qae", "<cmd>QMakeArgs<cr>", { desc = "Edit qmake args" })
    map("n", "<leader>Qaa", ":QMakeArgsAdd ", { desc = "Add qmake arg" })
    map("n", "<leader>Qax", "<cmd>QMakeArgs!<cr>", { desc = "Clear qmake args" })

    -- Selection menus
    map("n", "<leader>Qst", "<cmd>QMakeSelectBuildType<cr>", { desc = "Select build type" })
    map("n", "<leader>Qsl", "<cmd>QMakeSelectTarget<cr>", { desc = "Select launch target" })
    map("n", "<leader>Qsp", "<cmd>QMakeSelectProject<cr>", { desc = "Select .pro file" })
    map("n", "<leader>Qsk", "<cmd>QMakeSelectKit<cr>", { desc = "Select kit" })
    map("n", "<leader>Qsc", "<cmd>QMakeSelectConfig<cr>", { desc = "Select config" })

    -- Configurations
    map("n", "<leader>QCn", "<cmd>QMakeConfigNew<cr>", { desc = "New config" })
    map("n", "<leader>QCs", "<cmd>QMakeSelectConfig<cr>", { desc = "Select config" })
    map("n", "<leader>QCr", "<cmd>QMakeConfigRename<cr>", { desc = "Rename config" })
    map("n", "<leader>QCd", "<cmd>QMakeConfigDelete<cr>", { desc = "Delete config" })

    -- Kits
    map("n", "<leader>QKl", "<cmd>QMakeKits<cr>", { desc = "List kits" })
    map("n", "<leader>QKs", "<cmd>QMakeKits!<cr>", { desc = "Rescan kits" })
    map("n", "<leader>QKa", "<cmd>QMakeKitAdd<cr>", { desc = "Add kit" })
    map("n", "<leader>QKr", "<cmd>QMakeKitRemove<cr>", { desc = "Remove kit" })

    -- Build type shortcuts
    map("n", "<leader>Qtd", "<cmd>QMakeSelectBuildType Debug<cr>", { desc = "Debug" })
    map("n", "<leader>Qtr", "<cmd>QMakeSelectBuildType Release<cr>", { desc = "Release" })

    -- Windows / process
    map("n", "<leader>Qe", "<cmd>QMakeToggleExecutor<cr>", { desc = "Toggle executor" })
    map("n", "<leader>Qoe", "<cmd>QMakeOpenExecutor<cr>", { desc = "Open executor" })
    map("n", "<leader>Qoq", "<cmd>botright copen<cr>", { desc = "Open quickfix" })
    map("n", "<leader>Qxe", "<cmd>QMakeCloseExecutor<cr>", { desc = "Close executor" })
    map("n", "<leader>Qxq", "<cmd>cclose<cr>", { desc = "Close quickfix" })
    map("n", "<leader>QX", "<cmd>QMakeStop<cr>", { desc = "Stop build" })

    -- Misc
    map("n", "<leader>Qi", "<cmd>QMakeInfo<cr>", { desc = "Info" })
    map("n", "<leader>QS", "<cmd>checkhealth qmake-tools<cr>", { desc = "Health check" })
  end,
}
