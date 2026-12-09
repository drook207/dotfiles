-- Linting with nvim-lint. markdownlint-cli2 only reads the config from its
-- working directory, so run it from the directory that contains the config.
local config_names = {
  ".markdownlint-cli2.jsonc",
  ".markdownlint-cli2.yaml",
  ".markdownlint-cli2.cjs",
  ".markdownlint-cli2.mjs",
  ".markdownlint.jsonc",
  ".markdownlint.json",
  ".markdownlint.yaml",
  ".markdownlint.yml",
  ".markdownlint.cjs",
  ".markdownlint.mjs",
}

return {
  spec = { src = "https://github.com/mfussenegger/nvim-lint" },
  config = function()
    local lint = require("lint")

    lint.linters_by_ft = {
      cmake = { "cmake_lint" },
      markdown = { "markdownlint-cli2" },
      dockerfile = { "hadolint" },
      sh = { "shellcheck" },
      go = { "golangcilint" },
    }

    lint.linters["markdownlint-cli2"] = function()
      local linter = vim.deepcopy(require("lint.linters.markdownlint-cli2"))
      local path = vim.api.nvim_buf_get_name(0)
      local config = vim.fs.find(config_names, { upward = true, path = vim.fs.dirname(path) })[1]
      linter.cwd = config and vim.fs.dirname(config) or nil
      return linter
    end

    -- Ignore linters whose executable is not installed instead of letting
    -- nvim-lint error when it tries to look them up.
    local function linter_available(name)
      local linter = lint.linters[name]
      if type(linter) == "function" then
        return true
      end
      if type(linter) ~= "table" then
        return false
      end
      local cmd = linter.cmd
      if type(cmd) == "table" then
        cmd = cmd[1]
      end
      return type(cmd) ~= "string" or vim.fn.executable(cmd) == 1
    end

    -- Linters with stdin = false (cmake-lint, golangci-lint) read the file from
    -- disk. Running them on InsertLeave/BufEnter lints the last saved state
    -- (diagnostics on wrong lines) and, for golangci-lint, the whole package
    -- every time a buffer is entered. Run those only after read/write.
    local function reads_from_disk(name)
      local linter = lint.linters[name]
      return type(linter) == "table" and linter.stdin == false
    end

    local function try_lint(ev)
      local on_disk_event = ev.event == "BufWritePost" or ev.event == "BufReadPost"
      local names = {}
      for _, name in ipairs(lint.linters_by_ft[vim.bo.filetype] or {}) do
        if linter_available(name) and (on_disk_event or not reads_from_disk(name)) then
          names[#names + 1] = name
        end
      end
      if #names > 0 then
        lint.try_lint(names)
      end
    end

    vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "BufEnter", "InsertLeave" }, {
      group = vim.api.nvim_create_augroup("LintOnSave", { clear = true }),
      callback = try_lint,
    })
  end,
}
