return {
  spec = { src = "https://github.com/Civitasv/cmake-tools.nvim" },
  config = function()
    require("cmake-tools").setup({})

    local map = vim.keymap.set
    map("n", "<leader>Cg", "<cmd>CMakeGenerate<cr>", { desc = "Generate" })
    map("n", "<leader>CG", "<cmd>CMakeGenerate!<cr>", { desc = "Clean + generate" })
    map("n", "<leader>Cb", "<cmd>CMakeBuild<cr>", { desc = "Build" })
    map("n", "<leader>CB", "<cmd>CMakeBuild!<cr>", { desc = "Clean + build" })
    map("n", "<leader>Cr", "<cmd>CMakeRun<cr>", { desc = "Run target" })
    map("n", "<leader>Cd", "<cmd>CMakeDebug<cr>", { desc = "Debug (DAP)" })
    map("n", "<leader>Cc", "<cmd>CMakeClean<cr>", { desc = "Clean" })
    map("n", "<leader>Ci", "<cmd>CMakeInstall<cr>", { desc = "Install" })
    map("n", "<leader>Ct", "<cmd>CMakeRunTest<cr>", { desc = "Run tests (ctest)" })
    map("n", "<leader>Cl", "<cmd>CMakeLaunchArgs<cr>", { desc = "Set launch args" })

    map("n", "<leader>Cfb", "<cmd>CMakeBuildCurrentFile<cr>", { desc = "Build current file" })
    map("n", "<leader>Cfr", "<cmd>CMakeRunCurrentFile<cr>", { desc = "Run current file" })
    map("n", "<leader>Cfd", "<cmd>CMakeDebugCurrentFile<cr>", { desc = "Debug current file" })

    map("n", "<leader>Cst", "<cmd>CMakeSelectBuildType<cr>", { desc = "Select build type" })
    map("n", "<leader>Csb", "<cmd>CMakeSelectBuildTarget<cr>", { desc = "Select build target" })
    map("n", "<leader>Csl", "<cmd>CMakeSelectLaunchTarget<cr>", { desc = "Select launch target" })
    map("n", "<leader>Csk", "<cmd>CMakeSelectKit<cr>", { desc = "Select kit" })
    map("n", "<leader>Csw", "<cmd>CMakeSelectCwd<cr>", { desc = "Select CWD" })
    map("n", "<leader>Csd", "<cmd>CMakeSelectBuildDir<cr>", { desc = "Select build dir" })

    map("n", "<leader>Cpc", "<cmd>CMakeSelectConfigurePreset<cr>", { desc = "Preset: configure" })
    map("n", "<leader>Cpb", "<cmd>CMakeSelectBuildPreset<cr>", { desc = "Preset: build" })
    map("n", "<leader>Cpt", "<cmd>CMakeSelectTestPreset<cr>", { desc = "Preset: test" })

    map("n", "<leader>Cqb", "<cmd>CMakeQuickBuild<cr>", { desc = "Quick build" })
    map("n", "<leader>Cqr", "<cmd>CMakeQuickRun<cr>", { desc = "Quick run" })
    map("n", "<leader>Cqd", "<cmd>CMakeQuickDebug<cr>", { desc = "Quick debug" })
    map("n", "<leader>Cqs", "<cmd>CMakeQuickStart<cr>", { desc = "Quick start project" })

    map("n", "<leader>Coe", "<cmd>CMakeOpenExecutor<cr>", { desc = "Open executor" })
    map("n", "<leader>Cor", "<cmd>CMakeOpenRunner<cr>", { desc = "Open runner" })
    map("n", "<leader>Coc", "<cmd>CMakeOpenCache<cr>", { desc = "Open CMakeCache.txt" })
    map("n", "<leader>Cxe", "<cmd>CMakeCloseExecutor<cr>", { desc = "Close executor" })
    map("n", "<leader>Cxr", "<cmd>CMakeCloseRunner<cr>", { desc = "Close runner" })
    map("n", "<leader>CXe", "<cmd>CMakeStopExecutor<cr>", { desc = "Stop executor" })
    map("n", "<leader>CXr", "<cmd>CMakeStopRunner<cr>", { desc = "Stop runner" })

    map("n", "<leader>CT", "<cmd>CMakeShowTargetFiles<cr>", { desc = "Show target files" })
    map("n", "<leader>CS", "<cmd>CMakeSettings<cr>", { desc = "Settings" })
  end,
}
