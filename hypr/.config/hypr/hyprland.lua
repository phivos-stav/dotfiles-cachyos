-- Hyprland config for plain Arch, migrated from Omarchy.
-- https://wiki.hypr.land/configuring/
--
-- Layout of this folder:
--   apps.lua              your default terminal, browser, editor, launcher
--   lib.lua               small helpers (the `o.*` functions)
--   envs.lua              environment variables
--   looknfeel.lua         gaps, borders, animations (Omarchy's defaults)
--   input.lua             keyboard, mouse, touchpad
--   windows.lua           window rules
--   bindings-default.lua  Omarchy's default keybindings, ported
--   bindings.lua          your personal keybindings (loaded last, so they win)
--   monitors.lua          monitor layout
--   workspaces.lua        workspace rules
--   autostart.lua         programs started with Hyprland
--   hyprland-gui.lua      settings saved by HyprMod
--   noctalia.lua          colors written by Noctalia (don't edit)

require("lib")

require("envs")
require("looknfeel")
require("input")
require("windows")
require("monitors")
require("workspaces")
require("autostart")

require("bindings-default")
require("bindings")
require("desktop-doubleclick")

-- HyprMod managed settings
require("hyprland-gui")

-- Cheat sheet for SUPER + K.
o.write_keybindings()

-- Border and group colors from the current Noctalia palette (noctalia.lua is
-- rewritten by Noctalia whenever the theme changes). Kept last so the theme
-- wins over the colors in looknfeel.lua.
-- For Noctalia Color templates
require("noctalia").apply_theme()

-- Berserk glowing borders (built from the Noctalia colors above).
require("berserk")
