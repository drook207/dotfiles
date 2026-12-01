return {
  spec = { src = "https://github.com/nvim-mini/mini.icons" },
  config = function()
    local icons = require("mini.icons")
    icons.setup()
    -- Let plugins that still use nvim-web-devicons pick up mini.icons.
    icons.mock_nvim_web_devicons()
  end,
}
