-- Window rules.
-- https://wiki.hypr.land/configuring/core/rules/

-- Ignore maximize requests from apps.
o.window(".*", { suppress_event = "maximize" })

-- Fix some dragging issues with XWayland.
o.window({
  class = "^$",
  title = "^$",
  xwayland = true,
  float = true,
  fullscreen = false,
  pin = false,
}, { no_focus = true })

-- Tag terminals, so the clipboard keys and SUPER + RETURN can recognize them.
o.window("(Alacritty|kitty|com.mitchellh.ghostty|foot|footclient|org\\.codeberg\\.dnkl\\.foot|wezterm|TUI\\..*)", { tag = "+terminal" })

-- Browsers.
o.window("((google-)?[cC]hrom(e|ium)|[bB]rave-browser|[mM]icrosoft-edge|Vivaldi-stable|helium)", { tag = "+chromium-based-browser" })
o.window("([fF]irefox|zen|librewolf)", { tag = "+firefox-based-browser" })
o.window({ tag = "chromium-based-browser" }, { tile = true })
-- Video web apps may float.
o.window("(^.+-youtube\\.com__.*$|^.+-app\\.zoom\\.us__wc_home.*$)", { tag = "-chromium-based-browser" })

-- Hide "... is sharing your screen" notification windows.
o.window({ title = ".*is sharing.*" }, { workspace = "special silent" })

-- Floating windows: dialogs, viewers, small tools.
o.window({ tag = "floating-window" }, { float = true, center = true, size = { 875, 600 } })
o.window("(TUI.float|org.gnome.NautilusPreviewer|org.gnome.Evince|imv|mpv|org.gnome.Calculator|xdg-desktop-portal-gtk|blueberry.py|org.pulseaudio.pavucontrol|nm-connection-editor)", { tag = "+floating-window" })
o.window({
  class = "(sublime_text|DesktopEditors|org.gnome.Nautilus)",
  title = "^(Open.*Files?|Open [F|f]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to [open|save].*|[C|c]hoose.*)",
}, { tag = "+floating-window" })

-- Noctalia's settings window.
o.window("dev.noctalia.Noctalia", { float = true, size = { 1080, 920 } })

-- Popped-out windows (SUPER + O).
o.window({ tag = "pop" }, { rounding = 8 })

-- Picture-in-picture.
o.window({ title = "(Picture.?in.?[Pp]icture)" }, { tag = "+pip" })
o.window({ tag = "pip" }, {
  float = true,
  pin = true,
  size = { 600, 338 },
  keep_aspect_ratio = true,
  border_size = 0,
  move = { "(monitor_w-window_w-40)", "(monitor_h*0.04)" },
})

-- Light transparency for terminals and the file manager (SUPER + BACKSPACE toggles it per window).
o.window({ tag = "terminal" }, { opacity = "0.985 0.96" })
o.window("org.gnome.Nautilus", { opacity = "0.985 0.96" })

-- Zathura (PDF/manga reader): always open fullscreen.
o.window("org.pwmt.zathura", { fullscreen = true })

-- Lyrics window (SUPER + SHIFT + S): small, floating, top-right, on every workspace.
o.window("TUI.lyrics", {
  float = true,
  pin = true,
  size = { 520, 360 },
  move = { "(monitor_w-window_w-40)", "(monitor_h*0.06)" },
})

-- fum (Spotify TUI) and peaclock run as kitty panels on the layer-shell
-- "bottom" layer (below all windows), not as windows, so no rules apply here.
-- Size/default position live in the fish wrappers ~/.config/fish/functions/{fum,peaclock}.fish;
-- SUPER + ALT + W (bindings.lua) toggles them into draggable/closable windows.
