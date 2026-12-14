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
-- fg they take the border colour, which can be unreadable on the label, so
-- they get dark or light text, whichever contrasts more with the label.
M.label_titles = { "TelescopeTitle", "TelescopePromptTitle", "TelescopeResultsTitle", "TelescopePreviewTitle" }

local function get(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

--- Relative luminance (0..1) of a 0xRRGGBB colour.
local function luminance(rgb)
  local function ch(v)
    v = v / 255
    return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
  end
  local r, g, b = math.floor(rgb / 0x10000) % 256, math.floor(rgb / 0x100) % 256, rgb % 256
  return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b)
end

--- WCAG contrast ratio of two colours.
local function contrast(a, b)
  local la, lb = luminance(a), luminance(b)
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
end

--- Accent colour of floating window borders and titles: kanagawa-paper's
--- dragonBlue, taken from the palette so theme updates that recolour
--- FloatTitle (5.2.0 made it yellow) do not change it. Other colour
--- schemes: their FloatTitle colour.
function M.accent()
  if (vim.g.colors_name or ""):match("^kanagawa%-paper") then
    local ok, palette = pcall(require, "kanagawa-paper.palette")
    if ok and type(palette) == "table" and palette.dragonBlue then
      return palette.dragonBlue
    end
  end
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
  local dark = get("CursorLine").bg or get("StatusLine").bg or 0x000000
  local light = get("Normal").fg or 0xffffff
  for _, name in ipairs(M.label_titles) do
    local hl = vim.api.nvim_get_hl(0, { name = name })
    if not hl.link and hl.bg and (not hl.fg or hl.fg == dark or hl.fg == light) then
      -- Whichever of dark/light text contrasts more with the label.
      hl.fg = contrast(dark, hl.bg) >= contrast(light, hl.bg) and dark or light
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
