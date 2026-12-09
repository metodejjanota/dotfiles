local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.window_background_opacity = 0.65
config.macos_window_background_blur = 100
config.font_size = 19
config.enable_tab_bar = false
config.default_cursor_style = "BlinkingBar"
config.color_scheme = "Tokyo Night"
config.window_decorations = "RESIZE"

config.automatically_reload_config = true
config.window_close_confirmation = "NeverPrompt"
config.enable_kitty_graphics = true

return config
