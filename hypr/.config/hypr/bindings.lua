-- Your personal keybindings. Loaded after bindings-default.lua.
--
-- Add a new binding:
--   o.bind("SUPER + SHIFT + R", "SSH", "kitty -e ssh your-server")
-- Replace an existing one (removes whatever was on that key first):
--   o.rebind("SUPER + SPACE", "Launcher", "noctalia msg panel-toggle launcher")
-- Remove one:
--   o.unbind("SUPER + SHIFT + B")

-- Universal select line: Home, then Shift+End, sent to the focused app.
local function send_key_at(delay, mods, key, state)
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = state }))
  end, { timeout = delay, type = "oneshot" })
end

o.bind("SUPER + Z", "Universal select line", function()
  hl.dispatch(hl.dsp.send_key_state({ mods = "", key = "Home", state = "down" }))
  send_key_at(50, "", "Home", "up")
  send_key_at(100, "SHIFT", "End", "down")
  send_key_at(150, "SHIFT", "End", "up")
end)

-- Media controls on plain F6/F7/F8.
o.bind("F6", "Previous track", o.noctalia .. "media previous", { locked = true })
o.bind("F7", "Play/pause", o.noctalia .. "media toggle", { locked = true })
o.bind("F8", "Next track", o.noctalia .. "media next", { locked = true })

-- Blackboard web app
o.rebind("SUPER + SHIFT + B", "Blackboard", { webapp = "https://virtualcampus.euc.ac.cy/ultra/course" })

-- GitHub web app (was: Signal)
o.rebind("SUPER + SHIFT + G", "GitHub", { webapp = "https://github.com/", focus = true })

-- Lutris
o.bind("SUPER + SHIFT + L", "Lutris", { launch = "lutris" })

-- Rofi launcher (Noctalia's launcher is still on SUPER + ALT + SPACE)

