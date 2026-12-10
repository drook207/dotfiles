-- Visible borders for all floating windows. The theme draws borders in
-- almost the background colour (#363646 in kanagawa-paper-ink), so every
-- border group gets the theme's FloatTitle colour as foreground and the
-- background of the window it frames (transparent where
-- plugin/after/transparency.lua cleared it). Groups that link to
-- FloatBorder (LSP hover, diagnostics, snacks input, neo-tree popups, blink
-- docs/signature, telescope results/preview, …) follow it automatically.
-- The floating terminal/lazygit have their own groups (lua/plugins/snacks.lua).
local M = {}

--- border group -> group of the window body it takes the background from
M.border_groups = {
  FloatBorder = "NormalFloat",
  PmenuBorder = "Pmenu",
  BlinkCmpMenuBorder = "BlinkCmpMenu",
  WhichKeyBorder = "WhichKeyNormal",
  DapUIFloatBorder = "NormalFloat",
  TelescopeBorder = "TelescopeNormal",
  TelescopePromptBorder = "TelescopePromptNormal",
  TelescopeResultsBorder = "TelescopeResultsNormal",
  TelescopePreviewBorder = "TelescopePreviewNormal",
}

-- Titles drawn as coloured labels (bg, but no fg of their own). Without an
-- fg they take the border colour, which is unreadable on the label (the
-- prompt title's bg is the accent itself), so they get a dark fg.
M.label_titles = { "TelescopeTitle", "TelescopePromptTitle", "TelescopeResultsTitle", "TelescopePreviewTitle" }

local function get(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

--- Accent colour of floating window borders and titles.
function M.accent()
  return get("FloatTitle").fg or get("Function").fg
end

function M.apply()
  local accent = M.accent()
  for name, body in pairs(M.border_groups) do
    local link = vim.api.nvim_get_hl(0, { name = name }).link
    if link ~= "FloatBorder" then
      vim.api.nvim_set_hl(0, name, { fg = accent, bg = get(body).bg })
    end
  end
  local dark = get("CursorLine").bg or get("StatusLine").bg
  for _, name in ipairs(M.label_titles) do
    local hl = vim.api.nvim_get_hl(0, { name = name })
    if not hl.link and hl.bg and not hl.fg then
      hl.fg = dark
      hl.bold = true
      vim.api.nvim_set_hl(0, name, hl)
    end
  end
end

function M.setup()
  M.apply()
  local group = vim.api.nvim_create_augroup("UserBorderHl", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = M.apply })
  -- Again after plugin/after/transparency.lua (cleared backgrounds) and
  -- for plugins that define their groups only when loaded lazily.
  vim.api.nvim_create_autocmd("User", { group = group, pattern = "VeryLazy", once = true, callback = M.apply })
end

return M
