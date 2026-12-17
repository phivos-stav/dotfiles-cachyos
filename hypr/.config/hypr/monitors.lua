-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local gdk_scale = 1
local monitor_scale = 1

hl.env("GDK_SCALE", tostring(gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = monitor_scale })

-- Desk layout, left to right: Samsung, Lenovo, laptop, TV.
-- Externals are matched by description because their DP-N names change between docks.
--
-- The Samsung runs at 1440p or 1080p; `samsung-res` (~/.local/bin) writes the
-- choice to ~/.local/state/hypr/samsung-mode and reloads Hyprland. Everything to
-- its right is positioned from its logical width (pixels / scale) so the
-- monitors never overlap or leave gaps.
local SAMSUNG_MODES = {
	["1440"] = { mode = "2560x1440@59.95", w = 2560, scale = 1 }, -- this link only offers 60 Hz at 1440p
	["1080"] = { mode = "1920x1080@120", w = 1920, scale = 1 }, -- 165 Hz exceeds the dock's shared DP bandwidth
}

local function samsung_choice()
	local state = (os.getenv("XDG_STATE_HOME") or (o.home .. "/.local/state")) .. "/hypr/samsung-mode"
	local f = io.open(state, "r")
	local v = f and f:read("*l")
	if f then f:close() end
	return SAMSUNG_MODES[v] and v or "1440"
end

local samsung = SAMSUNG_MODES[samsung_choice()]
local x = 0
local function place(width, scale)
	local pos = string.format("%dx0", x)
	x = x + math.floor(width / scale + 0.5)
	return pos
end

hl.monitor({
	output = "desc:Samsung Electric Company Odyssey G5 HK2Y404787",
	mode = samsung.mode,
	position = place(samsung.w, samsung.scale),
	scale = samsung.scale,
})
hl.monitor({
	output = "desc:Lenovo Group Limited LEN T27i-10 V5MY5537",
	mode = "1920x1080@60",
	position = place(1920, 1),
	scale = 1,
})
-- Shared with the SUPER + CTRL + Delete binding in bindings-default.lua.
o.laptop_position = place(1920, 1.25)
-- LG TV (4K over HDMI): scale 2.4 -> 1600x900 logical, readable from the couch.
hl.monitor({
	output = "desc:LG Electronics LG TV SSCR2 0x01010101",
	mode = "preferred",
	position = place(0, 1),
	scale = 2.4,
})

-- Laptop panel: on by default, off when two external monitors are connected.
local LAPTOP = "eDP-1"

local function external_count(ignore)
	local n = 0
	for _, m in ipairs(hl.get_monitors()) do
		if m.name ~= LAPTOP and m.name ~= ignore then
			n = n + 1
		end
	end
	return n
end

local function update_laptop(ignore)
	hl.monitor({
		output = LAPTOP,
		mode = "preferred",
		position = o.laptop_position,
		scale = 1.25,
		disabled = external_count(ignore) >= 2,
	})
end

update_laptop() -- applies on startup and on every config reload

hl.on("hyprland.start", function()
	update_laptop()
end)

hl.on("monitor.added", function(m)
	if m.name ~= LAPTOP then
		update_laptop()
	end
end)

hl.on("monitor.removed", function(m)
	if m.name ~= LAPTOP then
		update_laptop(m.name)
	end
end)

-- Configure a specific monitor.
-- hl.monitor({ output = "DP-2", mode = "2560x1440@144", position = "0x0", scale = 1 })

-- Portrait/rotated secondary monitor (transform: 1 = 90°, 3 = 270°).
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, transform = 1 })
