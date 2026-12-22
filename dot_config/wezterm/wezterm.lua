-- WezTerm on Windows: a plain window around herdr, like ghostty on Linux.
--
-- * Starts herdr (native Windows build). Tabs, panes, workspaces and the status
--   line are herdr's; its config is %APPDATA%\herdr\config.toml.
-- * WezTerm's default keys are off, so every herdr key reaches herdr.
-- * Ctrl+Shift+O starts something else: the Linux herdr in WSL, or a shell
--   without herdr. WezTerm's tab bar only shows up with a second tab.
--
-- A %USERPROFILE%\.wezterm.lua would win over this file.

local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()

---------------------------------------------------------------------------
-- Colors: Kanagawa Paper Ink (same as ghostty/themes/kanagawa-paper-ink)
---------------------------------------------------------------------------
local bg, fg = "#1F1F28", "#DCD7BA"
local accent, dark, surface0, surface1, muted = "#c4b28a", "#1a1a22", "#2a2a37", "#363646", "#727169"

config.color_schemes = {
  ["Kanagawa Paper Ink"] = {
    background = bg,
    foreground = fg,
    cursor_bg = accent,
    cursor_fg = bg,
    cursor_border = accent,
    selection_bg = surface1,
    selection_fg = "#9e9b93",
    compose_cursor = "#b6927b",
    ansi = { "#393836", "#c4746e", "#699469", "#c4b28a", "#435965", "#a292a3", "#8ea49e", "#C8C093" },
    brights = { "#aca9a4", "#cc928e", "#72a072", "#d4c196", "#698a9b", "#b4a7b5", "#96ada7", "#d5cd9d" },
    tab_bar = {
      background = dark,
      active_tab = { fg_color = accent, bg_color = surface1 },
      inactive_tab = { fg_color = muted, bg_color = dark },
      inactive_tab_hover = { fg_color = "#8ea49e", bg_color = surface0 },
      new_tab = { fg_color = muted, bg_color = dark },
      new_tab_hover = { fg_color = "#8ea49e", bg_color = surface0 },
    },
  },
}
config.color_scheme = "Kanagawa Paper Ink"
config.command_palette_bg_color = dark
config.command_palette_fg_color = fg

---------------------------------------------------------------------------
-- Font and window (same as ghostty/config)
---------------------------------------------------------------------------
config.font = wezterm.font_with_fallback({
  { family = "JetBrainsMono Nerd Font", weight = "Regular" },
  "Segoe UI Emoji",
})
config.font_size = 13
-- Nerd Font icons at full width, like Ghostty
config.allow_square_glyphs_to_overflow_width = "WhenFollowedBySpace"

config.front_end = "WebGpu"
config.webgpu_power_preference = "HighPerformance"
config.max_fps = 120
-- Fully opaque: at 0.98 Windows lets the windows behind shine through as
-- faint rectangles (Hyprland blurs them, Windows doesn't). For see-through,
-- use e.g. 0.85 with win32_system_backdrop = "Acrylic" (blurred).
config.window_background_opacity = 1.0
config.window_padding = { left = 14, right = 14, top = 14, bottom = 14 }
-- No title bar; Ctrl+Shift+drag moves the window
config.window_decorations = "RESIZE"
config.window_close_confirmation = "NeverPrompt" -- herdr keeps the session
config.adjust_window_size_when_changing_font_size = false
config.initial_cols = 160
config.initial_rows = 45
config.audible_bell = "Disabled"
config.default_cursor_style = "SteadyBlock"
config.hide_mouse_cursor_when_typing = true

config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.tab_max_width = 32

-- US ANSI layout: no AltGr, so both Alt keys act as Alt
config.send_composed_key_when_right_alt_is_pressed = false
config.send_composed_key_when_left_alt_is_pressed = false

---------------------------------------------------------------------------
-- Programs: herdr by default, PowerShell if it isn't installed
---------------------------------------------------------------------------
local function installed(exe)
  local ok, success = pcall(wezterm.run_child_process, { "where.exe", exe })
  return ok and success
end

local powershell = { installed("pwsh.exe") and "pwsh.exe" or "powershell.exe", "-NoLogo" }
config.default_prog = installed("herdr.exe") and { "herdr.exe" } or powershell
config.default_cwd = wezterm.home_dir
-- Close with herdr (e.g. prefix+d), but stay open to show an error
config.exit_behavior = "CloseOnCleanExit"

local wsl_domains = wezterm.default_wsl_domains()
local wsl
for _, dom in ipairs(wsl_domains) do
  dom.default_cwd = "~"
  if not wsl or (dom.name:lower():find("fedora") and not wsl:lower():find("fedora")) then
    wsl = dom.name
  end
end
config.wsl_domains = wsl_domains

config.launch_menu = {
  { label = "PowerShell (without herdr)", args = powershell, domain = { DomainName = "local" } },
}
if wsl then
  -- For working mostly in WSL: herdr's Linux build sees agents running there
  table.insert(config.launch_menu, 1, {
    label = "herdr in WSL",
    args = { "bash", "-lc", 'export PATH="$HOME/.local/bin:$PATH"; exec herdr' },
    domain = { DomainName = wsl },
  })
  table.insert(config.launch_menu, { label = "WSL (without herdr)", domain = { DomainName = wsl } })
end

---------------------------------------------------------------------------
-- Keys
---------------------------------------------------------------------------
config.disable_default_key_bindings = true

-- Send a key with exactly these modifiers. Windows programs get a Win32 input
-- record (understood by ConPTY), programs in a WSL tab the sequence that
-- ghostty sends on Linux.
local SHIFT, ALT = 16, 2 -- dwControlKeyState
local function send(vk, scan, state, linux)
  local press = ("\x1b[%d;%d;%d;1;%d;1_"):format(vk, scan, vk, state)
  local release = ("\x1b[%d;%d;%d;0;%d;1_"):format(vk, scan, vk, state)
  return wezterm.action_callback(function(window, pane)
    local in_wsl = pane:get_domain_name():sub(1, 4) == "WSL:"
    window:perform_action(act.SendString(in_wsl and linux or press .. release), pane)
  end)
end

config.keys = {
  { key = "Insert", mods = "SHIFT", action = act.PasteFrom("Clipboard") },
  { key = "Insert", mods = "CTRL", action = act.CopyTo("Clipboard") },
  { key = "v", mods = "CTRL|SHIFT", action = act.PasteFrom("Clipboard") },
  { key = "c", mods = "CTRL|SHIFT", action = act.CopyTo("Clipboard") },

  -- Shift+Enter (new line in Claude Code etc.) and Alt+Shift+Enter (herdr split)
  { key = "Enter", mods = "SHIFT", action = send(13, 28, SHIFT, "\x1b[13;2u") },
  { key = "Enter", mods = "ALT|SHIFT", action = send(13, 28, ALT + SHIFT, "\x1b[13;4u") },

  -- Whim owns Alt+Enter and Alt+1..9 globally: type them with Ctrl added, herdr
  -- gets Alt+Enter / Alt+1..9, so its keys stay the same as on Linux
  { key = "Enter", mods = "CTRL|ALT", action = send(13, 28, ALT, "\x1b\r") },

  -- WezTerm itself
  { key = "o", mods = "CTRL|SHIFT", action = act.ShowLauncherArgs({ flags = "FUZZY|LAUNCH_MENU_ITEMS" }) },
  { key = "p", mods = "CTRL|SHIFT", action = act.ActivateCommandPalette },
  { key = "w", mods = "CTRL|SHIFT", action = act.CloseCurrentTab({ confirm = false }) },
  { key = "Tab", mods = "CTRL", action = act.ActivateTabRelative(1) },
  { key = "Tab", mods = "CTRL|SHIFT", action = act.ActivateTabRelative(-1) },
  { key = "=", mods = "CTRL", action = act.IncreaseFontSize },
  { key = "-", mods = "CTRL", action = act.DecreaseFontSize },
  { key = "0", mods = "CTRL", action = act.ResetFontSize },
}
for i = 1, 9 do
  table.insert(config.keys, { key = tostring(i), mods = "CTRL|ALT", action = send(48 + i, 1 + i, ALT, "\x1b" .. i) })
end

return config
