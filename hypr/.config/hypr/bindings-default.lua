-- Omarchy's default keybindings, ported to plain Arch.
--
-- Same keys as on Omarchy. Where a binding used one of Omarchy's own scripts
-- or its shell, it now calls the matching Noctalia feature (noctalia msg ...)
-- or a plain command. Bindings for Omarchy-only features (dictation, reminders,
-- agents, Herdr, Omawrite, transcoding, screen recording) are not carried over.
--
-- Personal changes go in bindings.lua, which is loaded after this file.
-- See every binding with SUPER + K.

local apps = o.apps
local N = o.noctalia -- "noctalia msg "

-------------------------------------------------------------------------------
-- Applications
-------------------------------------------------------------------------------

o.bind("SUPER + RETURN", "Terminal", o.launch_terminal())
o.bind("SUPER + SHIFT + RETURN", "Browser", apps.browser)
o.bind("SUPER + SHIFT + F", "File manager", apps.file_manager)
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", o.launch_file_manager_cwd())
o.bind("SUPER + SHIFT + B", "Browser", apps.browser)
o.bind("SUPER + SHIFT + ALT + B", "Browser (private)", apps.browser .. " --incognito")
o.bind("SUPER + SHIFT + N", "Editor", o.launch_terminal(apps.editor))
o.bind("SUPER + ALT + RETURN", "Tmux", o.launch_terminal("tmux new-session -A -s main"))

o.bind("SUPER + SHIFT + Q", "Calculator", N .. "panel-toggle launcher /calc")
o.bind("XF86Calculator", "Calculator", N .. "panel-toggle launcher /calc")
o.bind("SUPER + SHIFT + M", "Music", o.launch_or_focus("spotify", "spotify-launcher"))
o.bind("SUPER + SHIFT + O", "Obsidian", { launch = "obsidian", focus = "^obsidian$" })
o.bind("SUPER + SHIFT + SLASH", "Passwords", o.launch_or_focus("1password", "1password"))
o.bind("SUPER + SHIFT + T", "Activity", { tui = "btop" })

-- Web apps
o.bind("SUPER + SHIFT + A", "ChatGPT", { webapp = "https://chatgpt.com" })
o.bind("SUPER + SHIFT + ALT + A", "Grok", { webapp = "https://grok.com" })
o.bind("SUPER + SHIFT + C", "Calendar", { webapp = "https://app.hey.com/calendar/weeks/" })
o.bind("SUPER + SHIFT + E", "Email", { webapp = "https://app.hey.com" })
o.bind("SUPER + SHIFT + ALT + E", "New email", { webapp = "https://app.hey.com/messages/new?display=standalone&new_window=true" })
o.bind("SUPER + SHIFT + Y", "YouTube", { webapp = "https://youtube.com/" })
o.bind("SUPER + SHIFT + ALT + G", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })
o.bind("SUPER + SHIFT + CTRL + G", "Google Messages", { webapp = "https://messages.google.com/web/conversations", focus = true })
o.bind("SUPER + SHIFT + P", "Google Photos", { webapp = "https://photos.google.com/", focus = true })
o.bind("SUPER + SHIFT + S", "Google Maps", { webapp = "https://maps.google.com/", focus = true })
o.bind("SUPER + SHIFT + X", "X", { webapp = "https://x.com/" })
o.bind("SUPER + SHIFT + ALT + X", "X Post", { webapp = "https://x.com/compose/post" })

-------------------------------------------------------------------------------
-- Volume, brightness, media (shown with Noctalia's on-screen display)
-------------------------------------------------------------------------------

local media_opts = { locked = true }
local repeat_opts = { locked = true, repeating = true }
local kbd = "brightnessctl --device='*::kbd_backlight' "

o.bind("XF86AudioRaiseVolume", "Volume up", N .. "volume-up", repeat_opts)
o.bind("XF86AudioLowerVolume", "Volume down", N .. "volume-down", repeat_opts)
o.bind("XF86AudioMute", "Mute", N .. "volume-mute", media_opts)
o.bind("XF86AudioMicMute", "Mute microphone", N .. "mic-mute", media_opts)
o.bind("ALT + XF86AudioRaiseVolume", "Volume up precise", N .. "volume-up 1", repeat_opts)
o.bind("ALT + XF86AudioLowerVolume", "Volume down precise", N .. "volume-down 1", repeat_opts)

o.bind("XF86MonBrightnessUp", "Brightness up", N .. "brightness-up", repeat_opts)
o.bind("XF86MonBrightnessDown", "Brightness down", N .. "brightness-down", repeat_opts)
o.bind("SHIFT + XF86MonBrightnessUp", "Brightness maximum", N .. "brightness-set 100", repeat_opts)
o.bind("SHIFT + XF86MonBrightnessDown", "Brightness minimum", N .. "brightness-set 1", repeat_opts)
o.bind("ALT + XF86MonBrightnessUp", "Brightness up precise", N .. "brightness-up * 1%", repeat_opts)
o.bind("ALT + XF86MonBrightnessDown", "Brightness down precise", N .. "brightness-down * 1%", repeat_opts)

o.bind("XF86KbdBrightnessUp", "Keyboard brightness up", kbd .. "set 33%+", repeat_opts)
o.bind("XF86KbdBrightnessDown", "Keyboard brightness down", kbd .. "set 33%-", repeat_opts)
o.bind("CTRL + XF86MonBrightnessUp", "Keyboard brightness up", kbd .. "set 33%+", repeat_opts)
o.bind("CTRL + XF86MonBrightnessDown", "Keyboard brightness down", kbd .. "set 33%-", repeat_opts)

o.bind("XF86AudioNext", "Next track", N .. "media next", media_opts)
o.bind("ALT + XF86AudioPlay", "Next track", N .. "media next", media_opts)
o.bind("XF86AudioPause", "Pause", N .. "media toggle", media_opts)
o.bind("XF86AudioPlay", "Play", N .. "media toggle", media_opts)
o.bind("XF86AudioPrev", "Previous track", N .. "media previous", media_opts)
o.bind("ALT + SHIFT + XF86AudioPlay", "Previous track", N .. "media previous", media_opts)
o.bind("SHIFT + XF86AudioPlay", "Switch media source", N .. "media next-player", media_opts)
o.bind("SHIFT + XF86AudioPause", "Switch media source", N .. "media next-player", media_opts)
o.bind("SHIFT + XF86AudioMute", "Switch audio output", N .. "panel-toggle control-center audio", media_opts)
o.bind("XF86Eject", "Eject media", "eject", media_opts)

-------------------------------------------------------------------------------
-- Universal clipboard: SUPER + C/V/X work in every app, terminals included
-------------------------------------------------------------------------------

local function universal(default_mods, default_key, terminal_mods, terminal_key)
  return function()
    if o.active_window_is_terminal() then
      o.send_shortcut_once(terminal_mods, terminal_key)()
    else
      o.send_shortcut_once(default_mods, default_key)()
    end
  end
end

o.bind("SUPER + A", "Select all", o.send_shortcut_once("CTRL", "A"))
o.bind("SUPER + C", "Universal copy", universal("CTRL", "C", "CTRL SHIFT", "C"))
o.bind("SUPER + V", "Universal paste", universal("CTRL", "V", "CTRL SHIFT", "V"))
o.bind("SUPER + X", "Universal cut", o.send_shortcut_once("CTRL", "X"))
o.bind("SUPER + CTRL + V", "Clipboard manager", N .. "panel-toggle clipboard")

-------------------------------------------------------------------------------
-- Windows
-------------------------------------------------------------------------------

o.bind("SUPER + W", "Close window", hl.dsp.window.close())
o.bind("SUPER + Q", "Close window", hl.dsp.window.close())
o.bind("CTRL + ALT + DELETE", "Close all windows", function()
  for _, window in ipairs(hl.get_windows() or {}) do
    hl.dispatch(hl.dsp.window.close({ window = window }))
  end
end)

o.bind("SUPER + J", "Toggle window split", hl.dsp.layout("togglesplit"))
o.bind("SUPER + P", "Pseudo window", hl.dsp.window.pseudo())
o.bind("SUPER + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
o.bind("SUPER + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
o.bind("SUPER + CTRL + F", "Tiled full screen",
  hl.dsp.window.fullscreen_state({ internal = 0, client = 2, action = "toggle" }))
o.bind("SUPER + ALT + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))

-- Pop a window out: float it, centre it, keep it on top across workspaces.
o.bind("SUPER + O", "Pop window out (float & pin)", function()
  local window = hl.get_active_window()
  if not window then return end
  if window.pinned then
    hl.dispatch(hl.dsp.window.pin({ window = window }))
    hl.dispatch(hl.dsp.window.float({ window = window, action = "toggle" }))
    hl.dispatch(hl.dsp.window.tag({ window = window, tag = "-pop" }))
  else
    if not window.floating then
      hl.dispatch(hl.dsp.window.float({ window = window, action = "toggle" }))
    end
    hl.dispatch(hl.dsp.window.resize({ window = window, x = 1300, y = 900 }))
    hl.dispatch(hl.dsp.window.center({ window = window }))
    hl.dispatch(hl.dsp.window.pin({ window = window }))
    hl.dispatch(hl.dsp.window.alter_zorder({ window = window, mode = "top" }))
    hl.dispatch(hl.dsp.window.tag({ window = window, tag = "+pop" }))
  end
end)

-- Cycle the tiling layout: dwindle -> master -> scrolling.
local layouts = { "dwindle", "master", "scrolling" }
local function cycle_layout(step)
  return function()
    local current = hl.get_config("general.layout") or "dwindle"
    local index = 1
    for i, name in ipairs(layouts) do
      if name == current then index = i end
    end
    local next_layout = layouts[(index - 1 + step) % #layouts + 1]
    hl.config({ general = { layout = next_layout } })
    hl.exec_cmd(N .. "notification-show " .. o.quote("Layout: " .. next_layout))
  end
end
o.bind("SUPER + L", "Cycle workspace layout", cycle_layout(1))
o.bind("SUPER + ALT + L", "Cycle workspace layout back", cycle_layout(-1))

o.bind("SUPER + LEFT", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.bind("SUPER + RIGHT", "Focus on right window", hl.dsp.focus({ direction = "r" }))
o.bind("SUPER + UP", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.bind("SUPER + DOWN", "Focus on below window", hl.dsp.focus({ direction = "d" }))

o.bind("SUPER + SHIFT + LEFT", "Swap window to the left", hl.dsp.window.swap({ direction = "l" }))
o.bind("SUPER + SHIFT + RIGHT", "Swap window to the right", hl.dsp.window.swap({ direction = "r" }))
o.bind("SUPER + SHIFT + UP", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("SUPER + SHIFT + DOWN", "Swap window down", hl.dsp.window.swap({ direction = "d" }))

-- ALT + TAB cycles windows and raises the one it lands on.
o.bind("ALT + TAB", "Focus on next window", function()
  hl.dispatch(hl.dsp.window.cycle_next())
  hl.dispatch(hl.dsp.window.bring_to_top())
end)
o.bind("ALT + SHIFT + TAB", "Focus on previous window", function()
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "bottom" }))
  hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
end)

o.bind("CTRL + ALT + TAB", "Focus on next monitor", hl.dsp.focus({ monitor = "+1" }))
o.bind("CTRL + ALT + SHIFT + TAB", "Focus on previous monitor", hl.dsp.focus({ monitor = "-1" }))

-- Resize with SUPER + minus / equals (code:20 / code:21).
local function resize(x, y)
  return hl.dsp.window.resize({ x = x, y = y, relative = true })
end
o.bind("SUPER + code:20", "Expand window left", resize(-100, 0))
o.bind("SUPER + code:21", "Shrink window left", resize(100, 0))
o.bind("SUPER + SHIFT + code:20", "Shrink window up", resize(0, -100))
o.bind("SUPER + SHIFT + code:21", "Expand window down", resize(0, 100))
o.bind("SUPER + ALT + code:20", "Expand window left a little", resize(-25, 0))
o.bind("SUPER + ALT + code:21", "Shrink window left a little", resize(25, 0))
o.bind("SUPER + SHIFT + ALT + code:20", "Shrink window up a little", resize(0, -25))
o.bind("SUPER + SHIFT + ALT + code:21", "Expand window down a little", resize(0, 25))
o.bind("SUPER + CTRL + code:20", "Expand window left a lot", resize(-300, 0))
o.bind("SUPER + CTRL + code:21", "Shrink window left a lot", resize(300, 0))
o.bind("SUPER + CTRL + SHIFT + code:20", "Shrink window up a lot", resize(0, -300))
o.bind("SUPER + CTRL + SHIFT + code:21", "Expand window down a lot", resize(0, 300))

o.bind("SUPER + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })
o.bind("SUPER + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

-- Groups (tabbed windows)
o.bind("SUPER + G", "Toggle window grouping", hl.dsp.group.toggle())
o.bind("SUPER + ALT + G", "Move active window out of group", hl.dsp.window.move({ out_of_group = true }))
o.bind("SUPER + ALT + LEFT", "Move window to group on left", hl.dsp.window.move({ into_group = "l" }))
o.bind("SUPER + ALT + RIGHT", "Move window to group on right", hl.dsp.window.move({ into_group = "r" }))
o.bind("SUPER + ALT + UP", "Move window to group on top", hl.dsp.window.move({ into_group = "u" }))
o.bind("SUPER + ALT + DOWN", "Move window to group on bottom", hl.dsp.window.move({ into_group = "d" }))
o.bind("SUPER + ALT + TAB", "Next window in group", hl.dsp.group.next())
o.bind("SUPER + ALT + SHIFT + TAB", "Previous window in group", hl.dsp.group.prev())
o.bind("SUPER + CTRL + LEFT", "Move grouped window focus left", hl.dsp.group.prev())
o.bind("SUPER + CTRL + RIGHT", "Move grouped window focus right", hl.dsp.group.next())
o.bind("SUPER + ALT + mouse_down", "Next window in group", hl.dsp.group.next())
o.bind("SUPER + ALT + mouse_up", "Previous window in group", hl.dsp.group.prev())
for index = 1, 5 do
  o.bind("SUPER + ALT + code:" .. tostring(index + 9), "Switch to group window " .. index,
    hl.dsp.group.active({ index = index }))
end

-- Transparency and gaps
o.bind("SUPER + BACKSPACE", "Toggle transparency on a window",
  hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))

local saved_gaps = nil
o.bind("SUPER + SHIFT + BACKSPACE", "Toggle window gaps", function()
  if saved_gaps then
    hl.config({ general = saved_gaps })
    saved_gaps = nil
  else
    saved_gaps = {
      gaps_in = hl.get_config("general.gaps_in"),
      gaps_out = hl.get_config("general.gaps_out"),
    }
    hl.config({ general = { gaps_in = 0, gaps_out = 0 } })
  end
end)

o.bind("SUPER + CTRL + Z", "Zoom in", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = zoom + 1 } })
end)
o.bind("SUPER + CTRL + ALT + Z", "Reset zoom", function()
  hl.config({ cursor = { zoom_factor = 1 } })
end)

-------------------------------------------------------------------------------
-- Workspaces (classic: 1-10 shared across all monitors)
-------------------------------------------------------------------------------

for workspace = 1, 10 do
  local key = "code:" .. tostring(workspace + 9) -- the number row, 1..0
  local id = tostring(workspace)
  o.bind("SUPER + " .. key, "Switch to workspace " .. workspace, hl.dsp.focus({ workspace = id }))
  o.bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. workspace,
    hl.dsp.window.move({ workspace = id, follow = true }))
  o.bind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. workspace,
    hl.dsp.window.move({ workspace = id, follow = false }))
end

o.bind("SUPER + TAB", "Next workspace", hl.dsp.focus({ workspace = "m+1" }))
o.bind("SUPER + SHIFT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "m-1" }))
o.bind("SUPER + CTRL + TAB", "Former workspace", hl.dsp.focus({ workspace = "previous_per_monitor" }))
o.bind("SUPER + mouse_down", "Scroll active workspace forward", hl.dsp.focus({ workspace = "m+1" }))
o.bind("SUPER + mouse_up", "Scroll active workspace backward", hl.dsp.focus({ workspace = "m-1" }))

for _, dir in ipairs({ { "LEFT", "l", "left" }, { "RIGHT", "r", "right" }, { "UP", "u", "up" }, { "DOWN", "d", "down" } }) do
  o.bind("SUPER + SHIFT + ALT + " .. dir[1], "Move workspace to " .. dir[3] .. " monitor",
    hl.dsp.workspace.move({ monitor = dir[2] }))
  o.bind("SUPER + SHIFT + CTRL + " .. dir[1], "Move window to " .. dir[3] .. " monitor",
    hl.dsp.window.move({ monitor = dir[2] }))
end

-- Scratchpad, Quake console, minimized windows
o.bind("SUPER + S", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
o.bind("SUPER + ALT + S", "Move window to scratchpad",
  hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

o.bind("SUPER + grave", "Toggle Quake console", function()
  hl.dispatch(hl.dsp.workspace.toggle_special("qconsole"))
  -- Open a terminal in it the first time.
  local ws = hl.get_workspace("special:qconsole")
  if not ws or ws.is_empty then
    hl.exec_cmd(apps.terminal, { workspace = "special:qconsole silent" })
  end
end)
o.bind("SUPER + SHIFT + grave", "Move window to Quake console",
  hl.dsp.window.move({ workspace = "special:qconsole", follow = false }))

o.bind("SUPER + M", "Minimize window",
  hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
o.bind("SUPER + ALT + M", "Show minimized windows", hl.dsp.workspace.toggle_special("minimized"))

-------------------------------------------------------------------------------
-- Menus and panels (Omarchy menu -> Noctalia)
-------------------------------------------------------------------------------

o.bind("SUPER + SPACE", "Apps", N .. "panel-toggle launcher")
o.bind("SUPER + SHIFT + code:201", "App launcher", N .. "panel-toggle launcher")
o.bind("SUPER + CTRL + E", "Emojis", N .. "panel-toggle launcher /emo")
o.bind("SUPER + ESCAPE", "Power menu", N .. "panel-toggle session")
o.bind("XF86PowerOff", "Power menu", N .. "panel-toggle session", { locked = true })
o.bind("SUPER + CTRL + O", "Quick settings", N .. "panel-toggle control-center")
o.bind("SUPER + CTRL + H", "Hardware info", N .. "panel-toggle control-center system")
o.bind("SUPER + K", "Keybindings", o.bin .. "keybindings")
o.bind("SUPER + SHIFT + SPACE", "Toggle top bar", N .. "bar-toggle")
o.bind("SUPER + CTRL + SPACE", "Background switcher", N .. "panel-toggle wallpaper")
o.bind("SUPER + CTRL + W", "Background switcher", N .. "panel-toggle wallpaper")
o.bind("SUPER + SHIFT + CTRL + SPACE", "Theme menu", o.bin .. "theme-menu")
o.bind("SUPER + CTRL + T", "Theme menu", o.bin .. "theme-menu")
o.bind("SUPER + CTRL + S", "Noctalia settings", N .. "settings-toggle")

o.bind("SUPER + CTRL + A", "Audio", N .. "panel-toggle control-center audio")
o.bind("SUPER + CTRL + B", "Bluetooth", N .. "panel-toggle control-center bluetooth")
o.bind("SUPER + CTRL + D", "Display", N .. "panel-toggle control-center monitor")
o.bind("SUPER + CTRL + ALT + D", "Calendar", N .. "panel-toggle control-center calendar")
o.bind("SUPER + CTRL + N", "Network", N .. "panel-toggle control-center network")
o.bind("SUPER + CTRL + P", "Power", N .. "panel-toggle control-center power")
o.bind("SUPER + CTRL + ALT + W", "Weather", N .. "panel-toggle control-center weather")

-- Notifications
o.bind("SUPER + comma", "Open last notification", N .. "notification-invoke-latest")
o.bind("SUPER + SHIFT + comma", "Dismiss all notifications", N .. "notification-clear-active")
o.bind("SUPER + ALT + comma", "Dismiss notifications", N .. "notification-clear-active")
o.bind("SUPER + CTRL + comma", "Notification center", N .. "panel-toggle control-center notifications")
o.bind("SUPER + SHIFT + ALT + comma", "Notification history", N .. "panel-toggle control-center notifications")
o.bind("SUPER + CTRL + ALT + comma", "Toggle do not disturb", N .. "notification-dnd-toggle")

o.bind("SUPER + CTRL + ALT + T", "Show time", "notify-send -u low \"$(date +'%A %H:%M  —  %d %B %Y')\"")
o.bind("SUPER + CTRL + ALT + B", "Show battery remaining", N .. "panel-toggle control-center power")

-------------------------------------------------------------------------------
-- System
-------------------------------------------------------------------------------

o.bind("SUPER + CTRL + L", "Lock system", N .. "session lock")
o.bind("SUPER + CTRL + I", "Toggle locking on idle (caffeine)", N .. "caffeine-toggle")
o.bind("SUPER + I", "Switch keyboard layout", "hyprctl switchxkblayout all next")
o.bind("SUPER + SHIFT + I", "Switch keyboard layout back", "hyprctl switchxkblayout all prev")

o.bind("SUPER + CTRL + Delete", "Toggle laptop display", function()
  local laptop = hl.get_monitor("eDP-1")
  hl.monitor({ output = "eDP-1", mode = "preferred", position = "5890x0", scale = 1.25,
    disabled = laptop ~= nil and laptop.enabled == true })
end)

-- Lock when the lid closes, unless docked to external monitors (then keep working).
-- logind handles suspend: it suspends undocked and ignores the lid when docked.
o.bind("switch:on:Lid Switch", nil, function()
  for _, m in ipairs(hl.get_monitors()) do
    if m.name ~= "eDP-1" then return end -- an external monitor is connected
  end
  hl.dispatch(hl.dsp.exec_cmd(N .. "session lock"))
end, { locked = true })

-------------------------------------------------------------------------------
-- Screenshots and capture
-------------------------------------------------------------------------------

o.bind("PRINT", "Screenshot", N .. "screenshot-region")
o.bind("SUPER + CTRL + ALT + C", "Screenshot", N .. "screenshot-region")
o.bind("SHIFT + PRINT", "Screenshot (whole screen)", N .. "screenshot-fullscreen")
o.bind("SUPER + CTRL + C", "Screenshot window", N .. "screenshot-window")
o.bind("SUPER + PRINT", "Color picker", "pkill hyprpicker || hyprpicker -a")
o.bind("SUPER + CTRL + PRINT", "Extract text (OCR) from screenshot",
  [[grim -g "$(slurp)" - | tesseract - - 2>/dev/null | wl-copy && notify-send -u low "Text copied to clipboard"]])
