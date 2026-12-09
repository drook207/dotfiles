return {
  spec = { src = "https://github.com/nvim-mini/mini.icons" },
  config = function()
    local icons = require("mini.icons")
    icons.setup()
    -- Plugins that require("nvim-web-devicons") get mini.icons instead (the
    -- real nvim-web-devicons plugin is not installed).
    icons.mock_nvim_web_devicons()
  end,
}
