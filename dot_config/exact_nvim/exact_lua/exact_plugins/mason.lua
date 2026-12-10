-- Mason manages the external LSP servers, formatters, linters and debug
-- adapters. It adds its bin directory to PATH during setup (init.lua does it
-- earlier as well, so built-in LSP can find the servers before the UI is
-- opened).
--
-- Everything in `ensure_installed` is installed automatically in the
-- background when missing (new machine via chezmoi, after a Mason reset).
local ensure_installed = {
  -- LSP servers (lsp/*.lua)
  "bash-language-server",
  "clangd",
  "docker-compose-language-service",
  "dockerfile-language-server",
  "gopls",
  "json-lsp",
  "lua-language-server",
  "marksman",
  "neocmakelsp",
  "qmlls",
  "taplo",
  "yaml-language-server",
  "zls",
  -- Formatters (lua/plugins/conform.lua)
  "cmakelang", -- cmake-format + cmake-lint
  "gofumpt",
  "goimports",
  "prettier",
  "shfmt",
  "stylua",
  -- Linters (lua/plugins/nvim-lint.lua)
  "golangci-lint",
  "hadolint",
  "markdownlint-cli2",
  "shellcheck",
  -- Debug adapters
  "codelldb",
  "delve",
}

-- clang-format: a system install (distro package, matching the team's
-- version) wins; Mason only provides it on machines without one.
if vim.fn.executable("clang-format") == 0 then
  table.insert(ensure_installed, "clang-format")
end

local function install_missing()
  local registry = require("mason-registry")
  registry.refresh(function()
    for _, name in ipairs(ensure_installed) do
      local ok, pkg = pcall(registry.get_package, name)
      if not ok then
        vim.notify("mason: unknown package " .. name, vim.log.levels.WARN)
      elseif not pkg:is_installed() and not pkg:is_installing() then
        vim.notify("mason: installing " .. name)
        pkg:install({}, function(success)
          vim.schedule(function()
            vim.notify(
              ("mason: %s %s"):format(name, success and "installed" or "failed to install"),
              success and vim.log.levels.INFO or vim.log.levels.ERROR
            )
          end)
        end)
      end
    end
  end)
end

return {
  spec = { src = "https://github.com/mason-org/mason.nvim" },
  config = function()
    require("mason").setup({
      ui = { border = "rounded" },
    })
    -- Off the startup path; refresh() only hits the network when the
    -- registry is outdated.
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      once = true,
      callback = install_missing,
    })
    vim.api.nvim_create_user_command("MasonInstallAll", install_missing, { desc = "Install missing Mason tools" })
  end,
}
