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
      go = { "golangci-lint" },
    }

    lint.linters["markdownlint-cli2"] = function()
      local linter = vim.deepcopy(require("lint.linters.markdownlint-cli2"))
      local path = vim.api.nvim_buf_get_name(0)
      local config = vim.fs.find(config_names, { upward = true, path = vim.fs.dirname(path) })[1]
      linter.cwd = config and vim.fs.dirname(config) or nil
      return linter
    end

    vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter", "InsertLeave" }, {
      group = vim.api.nvim_create_augroup("LintOnSave", { clear = true }),
      callback = function()
        require("lint").try_lint()
      end,
    })
  end,
}
