return {
  cmd = { "yaml-language-server", "--stdio" },
  filetypes = { "yaml", "yaml.docker-compose", "yaml.gitlab" },
  root_markers = { ".git" },
  capabilities = {
    textDocument = {
      foldingRange = {
        dynamicRegistration = false,
        lineFoldingOnly = true,
      },
    },
  },
  settings = {
    redhat = { telemetry = { enabled = false } },
    yaml = {
      keyOrdering = false,
      format = { enable = true },
      validate = true,
      schemaStore = { enable = false, url = "" },
    },
  },
  before_init = function(_, config)
    local ok, schemastore = pcall(require, "schemastore")
    if not ok then
      return
    end
    config.settings = config.settings or {}
    config.settings.yaml = config.settings.yaml or {}
    config.settings.yaml.schemas = vim.tbl_deep_extend(
      "force",
      config.settings.yaml.schemas or {},
      schemastore.yaml.schemas()
    )
  end,
}
