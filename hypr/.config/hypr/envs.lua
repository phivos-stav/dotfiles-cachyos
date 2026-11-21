-- Environment variables (Omarchy's defaults, minus its own paths).

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Noctalia-Cursor")
hl.env("HYPRCURSOR_THEME", "Noctalia-Cursor")

-- Prefer Wayland everywhere.
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")
hl.env("XDG_SESSION_TYPE", "wayland")

-- Screen sharing (Meet, Discord, ...).
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Make ~/.local/bin (theme-set, theme-menu, ...) reachable from keybindings.
local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
local localbin = o.home .. "/.local/bin"
if not (":" .. path .. ":"):find(":" .. localbin .. ":", 1, true) then
  hl.env("PATH", localbin .. ":" .. path)
end

hl.config({
  xwayland = {
    force_zero_scaling = true,
  },
  ecosystem = {
    no_update_news = true,
    no_donation_nag = true,
  },
})
