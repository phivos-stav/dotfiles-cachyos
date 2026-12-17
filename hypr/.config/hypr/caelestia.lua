-- Caelestia shell keybindings. Loaded after bindings.lua only when
-- o.shell == "caelestia" (set in lib.lua). Each line replaces a Noctalia
-- binding with the closest Caelestia equivalent; keys stay the same.
--
-- See every shell command with:  caelestia shell -s
-- Run one by hand:               caelestia shell drawers toggle launcher

local C = "caelestia shell "
-- Shell actions go through shell-do, which sends them to whichever shell is running
-- (the socat Quickshell when `qs -c socat` is up, otherwise Caelestia).
local D = o.bin .. "shell-do "
local repeat_opts = { locked = true, repeating = true }
local media_opts = { locked = true }

-- Volume / brightness: change it directly; Caelestia's OSD pops up on its own.
local vol = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ "
o.rebind("XF86AudioRaiseVolume", "Volume up", vol .. "5%+", repeat_opts)
o.rebind("XF86AudioLowerVolume", "Volume down", vol .. "5%-", repeat_opts)
o.rebind("ALT + XF86AudioRaiseVolume", "Volume up precise", vol .. "1%+", repeat_opts)
o.rebind("ALT + XF86AudioLowerVolume", "Volume down precise", vol .. "1%-", repeat_opts)
o.rebind("XF86AudioMute", "Mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", media_opts)
o.rebind("XF86AudioMicMute", "Mute microphone", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", media_opts)

o.rebind("XF86MonBrightnessUp", "Brightness up", D .. "brightness -e4 -n2 set 5%+", repeat_opts)
o.rebind("XF86MonBrightnessDown", "Brightness down", D .. "brightness -e4 -n2 set 5%-", repeat_opts)
o.rebind("SHIFT + XF86MonBrightnessUp", "Brightness maximum", D .. "brightness set 100%", repeat_opts)
o.rebind("SHIFT + XF86MonBrightnessDown", "Brightness minimum", D .. "brightness -n2 set 1%", repeat_opts)
o.rebind("ALT + XF86MonBrightnessUp", "Brightness up precise", D .. "brightness -n2 set 1%+", repeat_opts)
o.rebind("ALT + XF86MonBrightnessDown", "Brightness down precise", D .. "brightness -n2 set 1%-", repeat_opts)

-- Media
for _, b in ipairs({
  { "XF86AudioNext", "Next track", "next" },
  { "ALT + XF86AudioPlay", "Next track", "next" },
  { "XF86AudioPause", "Pause", "playPause" },
  { "XF86AudioPlay", "Play", "playPause" },
  { "XF86AudioPrev", "Previous track", "previous" },
  { "ALT + SHIFT + XF86AudioPlay", "Previous track", "previous" },
  { "F6", "Previous track", "previous" },
  { "F7", "Play/pause", "playPause" },
  { "F8", "Next track", "next" },
}) do
  o.rebind(b[1], b[2], D .. b[3], media_opts)
end
o.unbind("SHIFT + XF86AudioPlay")
o.unbind("SHIFT + XF86AudioPause")
o.rebind("SHIFT + XF86AudioMute", "Switch audio output", D .. "cycle-output", media_opts)

-- Launcher, menus, panels
local launcher = D .. "launcher"
o.rebind("SUPER + SPACE", "Apps", launcher)
o.rebind("SUPER + SHIFT + code:201", "App launcher", launcher)
o.rebind("SUPER + SHIFT + Q", "Calculator (type >calc)", launcher)
o.rebind("XF86Calculator", "Calculator (type >calc)", launcher)
o.rebind("SUPER + CTRL + E", "Emojis", "caelestia emoji -p")
o.rebind("SUPER + CTRL + V", "Clipboard manager", D .. "clipboard")
o.rebind("SUPER + ESCAPE", "Power menu", D .. "power")
o.rebind("XF86PowerOff", "Power menu", D .. "power", { locked = true })
o.rebind("SUPER + SHIFT + SPACE", "Toggle bar", D .. "bar")
o.rebind("SUPER + CTRL + S", "Caelestia settings", D .. "settings")

local dashboard = D .. "dashboard"
local utilities = D .. "utilities"
o.rebind("SUPER + CTRL + O", "Quick settings", utilities)
o.rebind("SUPER + CTRL + A", "Audio", utilities)
o.rebind("SUPER + CTRL + B", "Bluetooth", utilities)
o.rebind("SUPER + CTRL + N", "Network", utilities)
o.rebind("SUPER + CTRL + D", "Display", utilities)
o.rebind("SUPER + CTRL + P", "Power", utilities)
o.rebind("SUPER + CTRL + H", "Dashboard (system)", dashboard)
o.rebind("SUPER + CTRL + ALT + D", "Dashboard (calendar)", dashboard)
o.rebind("SUPER + CTRL + ALT + W", "Dashboard (weather)", dashboard)
o.rebind("SUPER + CTRL + ALT + B", "Dashboard (battery)", dashboard)

-- Wallpaper picker (thumbnails); Caelestia recolours everything from it.
local pick = D .. "wallpaper"
o.rebind("SUPER + CTRL + SPACE", "Wallpaper picker", pick)
o.rebind("SUPER + CTRL + W", "Wallpaper picker", pick)
o.rebind("SUPER + SHIFT + W", "Wallpaper picker", pick)
o.rebind("SUPER + CTRL + ALT + SPACE", "Random wallpaper", D .. "random-wallpaper")

-- Notifications
o.unbind("SUPER + comma")
o.rebind("SUPER + SHIFT + comma", "Dismiss all notifications", D .. "notif-clear")
o.rebind("SUPER + ALT + comma", "Dismiss notifications", D .. "notif-clear")
o.rebind("SUPER + CTRL + comma", "Notification center", D .. "sidebar")
o.rebind("SUPER + SHIFT + ALT + comma", "Notification center", D .. "sidebar")
o.rebind("SUPER + CTRL + ALT + comma", "Toggle do not disturb", D .. "dnd")

-- Focus timer (socat Pomodoro: 25/5, Do Not Disturb while focusing) and Odyssey resolution
o.rebind("SUPER + CTRL + ALT + P", "Pomodoro start/stop", D .. "pomodoro")
o.rebind("SUPER + CTRL + ALT + SHIFT + P", "Pomodoro skip to next block", D .. "pomodoro-skip")
o.rebind("SUPER + CTRL + ALT + R", "Odyssey 1080p/1440p", D .. "resolution")

-- Lock / idle
o.rebind("SUPER + CTRL + L", "Lock system", o.lock_cmd)
o.rebind("SUPER + CTRL + I", "Toggle locking on idle (caffeine)", D .. "caffeine")

-- Screenshots (copied to clipboard + saved to ~/Pictures/Screenshots)
o.rebind("PRINT", "Screenshot", D .. "screenshot")
o.rebind("SUPER + CTRL + ALT + C", "Screenshot", D .. "screenshot")
o.rebind("SUPER + P", "Screenshot", D .. "screenshot")
o.rebind("SUPER + CTRL + C", "Screenshot window", D .. "screenshot-window")
o.rebind("SHIFT + PRINT", "Screenshot (whole screen)", D .. "screenshot-full")
