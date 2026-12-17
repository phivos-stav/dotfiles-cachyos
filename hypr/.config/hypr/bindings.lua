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

-- Gmail web app (was: Music/Spotify)
o.rebind("SUPER + SHIFT + M", "Gmail", { webapp = "https://mail.google.com/", focus = true })

-- Anker Launcher (was: Lutris)
o.rebind("SUPER + SHIFT + L", "Anker Launcher", {
	launch = "gtk-launch anker-launcher",
	focus = "anker-launcher",
})

-- Rofi launcher (Noctalia's launcher is still on SUPER + ALT + SPACE)

-- Synced Spotify lyrics (sptlrx) in a floating terminal; press again to close it.
-- (Replaces Google Maps on this key.)
o.rebind("SUPER + SHIFT + S", "Lyrics", function()
	for _, window in ipairs(hl.get_windows() or {}) do
		if (window.class or "") == "TUI.lyrics" then
			hl.dispatch(hl.dsp.window.close({ window = window }))
			return
		end
	end
	hl.exec_cmd(o.apps.terminal .. " --class TUI.lyrics -e sptlrx --player mpris")
end)

-- Print Screen substitute for external keyboards without a PRINT key.
-- (Replaces "Pseudo window" on this key.)
o.rebind("SUPER + P", "Screenshot", o.noctalia .. "screenshot-region")

-- Desktop widgets (fum, peaclock): SUPER + ALT + W toggles drag/close edit mode.
-- Logic lives in desktop-widgets.lua.
o.bind("SUPER + ALT + W", "Edit desktop widgets", require("desktop-widgets").toggle)

-- Wallpaper picker (same as SUPER + CTRL + W)
o.bind("SUPER + SHIFT + W", "Wallpaper picker", o.noctalia .. "panel-toggle wallpaper")

-- SUPER + SHIFT + LEFT/RIGHT: swap with the neighbouring window as before, but if the
-- window is already at the edge of its monitor and the monitor on that side is
-- empty, move the window over to it instead.
local function xy(v)
	if type(v) ~= "table" then
		return 0, 0
	end
	return v.x or v[1] or 0, v.y or v[2] or 0
end

local function swap_or_move(dir)
	return function()
		local win = hl.get_active_window()
		local cur = win and win.monitor
		if not win or not cur or not win.workspace then
			hl.dispatch(hl.dsp.window.swap({ direction = dir }))
			return
		end
		local wx, _ = xy(win.at)
		local ww, _ = xy(win.size)

		-- Is there another tiled window on this workspace further in that direction?
		for _, other in ipairs(hl.get_windows({ workspace = win.workspace.id }) or {}) do
			if other.address ~= win.address and not other.floating and other.mapped ~= false then
				local ox, _ = xy(other.at)
				local ow, _ = xy(other.size)
				local center = ox + ow / 2
				if (dir == "l" and center < wx) or (dir == "r" and center > wx + ww) then
					hl.dispatch(hl.dsp.window.swap({ direction = dir }))
					return
				end
			end
		end

		-- Nearest monitor on that side.
		local target, best = nil, math.huge
		for _, m in ipairs(hl.get_monitors() or {}) do
			if m.name ~= cur.name and m.enabled ~= false then
				local d = (dir == "l") and (cur.x - m.x) or (m.x - cur.x)
				if d > 0 and d < best then
					target, best = m, d
				end
			end
		end

		local ws = target and target.active_workspace
		if ws and (ws.windows or 0) == 0 then
			hl.dispatch(hl.dsp.window.move({ workspace = ws.id }))
		else
			hl.dispatch(hl.dsp.window.swap({ direction = dir }))
		end
	end
end

o.rebind("SUPER + SHIFT + LEFT", "Swap window left (or move to empty monitor)", swap_or_move("l"))
o.rebind("SUPER + SHIFT + RIGHT", "Swap window right (or move to empty monitor)", swap_or_move("r"))
