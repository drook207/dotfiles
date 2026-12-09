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

-- Format-on-save only runs for these filetypes when the project has its own
-- formatter config. Without one, clang-format (LLVM style), prettier, stylua
-- and shfmt impose their default style, and a single :w in a foreign repo
-- reformats the whole file. Manual formatting (<leader>cf) always works.
-- Filetypes not listed here (go, LSP fallback, …) always format on save.
local required_config = {
  c = { ".clang-format", "_clang-format" },
  cpp = { ".clang-format", "_clang-format" },
  cmake = config_names,
  lua = { "stylua.toml", ".stylua.toml" },
  sh = { ".editorconfig" },
}
local prettier_config = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.yaml",
  ".prettierrc.yml",
  ".prettierrc.json5",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  ".prettierrc.toml",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
}
for _, ft in ipairs({ "json", "jsonc", "markdown", "yaml" }) do
  required_config[ft] = prettier_config
end

local function project_allows_format(bufnr)
  local names = required_config[vim.bo[bufnr].filetype]
  if not names then
    return true
  end
  local path = vim.api.nvim_buf_get_name(bufnr)
  return path ~= "" and vim.fs.find(names, { upward = true, path = vim.fs.dirname(path) })[1] ~= nil
end

--- vim.b.autoformat (buffer) overrides vim.g.autoformat (global, default on).
local function autoformat_enabled(bufnr)
  local b = vim.b[bufnr].autoformat
  if b ~= nil then
    return b
  end
  return vim.g.autoformat ~= false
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
        go = { "goimports", "gofumpt" },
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
      -- cmake-format is a Python tool; its startup alone can exceed 500 ms,
      -- which showed up as format timeouts in CMake files.
      format_on_save = function(bufnr)
        if not autoformat_enabled(bufnr) or not project_allows_format(bufnr) then
          return nil
        end
        local slow = { cmake = 3000 }
        return { timeout_ms = slow[vim.bo[bufnr].filetype] or 500, lsp_format = "fallback" }
      end,
    })

    vim.keymap.set({ "n", "x" }, "<leader>cf", function()
      require("conform").format({ async = true, lsp_format = "fallback" })
    end, { desc = "Format buffer" })
    -- <leader>uf / <leader>uF toggles: lua/config/toggles.lua
  end,
}
