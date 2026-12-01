-- Formatting with conform.nvim. cmake-format/cmake-lint read the nearest
-- .cmake-format.* file upward from the buffer, like the previous config.
local config_names = {
  ".cmake-format",
  ".cmake-format.py",
  ".cmake-format.json",
  ".cmake-format.yaml",
  "cmake-format.py",
  "cmake-format.json",
  "cmake-format.yaml",
}

local function find_config(bufnr)
  local path = vim.api.nvim_buf_get_name(bufnr)
  return vim.fs.find(config_names, { upward = true, path = vim.fs.dirname(path) })[1]
end

return {
  spec = { src = "https://github.com/stevearc/conform.nvim" },
  config = function()
    require("conform").setup({
      formatters_by_ft = {
        lua = { "stylua" },
        c = { "clang_format" },
        cpp = { "clang_format" },
        cmake = { "cmake_format" },
        json = { "prettier" },
        jsonc = { "prettier" },
        markdown = { "prettier" },
        yaml = { "prettier" },
        go = { "gofumpt", "goimports" },
        sh = { "shfmt" },
      },
      formatters = {
        cmake_format = {
          args = function(_, ctx)
            local config = find_config(ctx.buf)
            -- "=" form: --config-files takes several values and would swallow "-".
            return config and { "--config-files=" .. config, "-" } or { "-" }
          end,
          cwd = function(_, ctx)
            local config = find_config(ctx.buf)
            return config and vim.fs.dirname(config) or nil
          end,
        },
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },
    })

    vim.keymap.set({ "n", "x" }, "<leader>cf", function()
      require("conform").format({ async = true, lsp_format = "fallback" })
    end, { desc = "Format buffer" })
  end,
}
