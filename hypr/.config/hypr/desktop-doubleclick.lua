-- Double-click the bare desktop (wallpaper) to open Noctalia's wallpaper switcher.
--
-- Hyprland has no "clicked the background" event, so this listens to every
-- left click without consuming it (apps still receive their clicks) and only
-- reacts when the cursor is over nothing but the wallpaper: no window, bar,
-- desktop widget or open Noctalia panel. Two such clicks within WINDOW_MS and
-- MAX_DIST px of each other count as a double-click.

local WINDOW_MS = 400
local MAX_DIST = 12
-- Wallpaper picker: Caelestia (rofi picker) or Noctalia, per o.shell in lib.lua.
local ACTION = o.shell == "caelestia" and (o.bin .. "shell-do wallpaper") or "noctalia msg panel-toggle wallpaper"

local function xy(v)
  if type(v) ~= "table" then return nil end
  return v.x or v[1], v.y or v[2]
end

local function inside(px, py, x, y, w, h)
  return x and w and px >= x and py >= y and px < x + w and py < y + h
end

local function over_bare_desktop(px, py)
  for _, win in ipairs(hl.get_windows({ mapped = true })) do
    -- win.visible is true even for windows on hidden workspaces (e.g. a
    -- closed scratchpad), so also require the workspace itself be shown.
    local ws = win.workspace
    if win.visible and not win.hidden and ws and ws.visible then
      local x, y = xy(win.at)
      local w, h = xy(win.size)
      if inside(px, py, x, y, w, h) then return false end
    end
  end
  -- Anything above the background layer (bar, widgets, panels, launcher).
  for _, l in ipairs(hl.get_layers()) do
    if l.layer and l.layer >= 1 and l.mapped ~= false
        and inside(px, py, l.x, l.y, l.w, l.h) then
      return false
    end
  end
  return true
end

local pending = nil -- {x, y} of the first click while the window is open

hl.bind("mouse:272", function()
  local pos = hl.get_cursor_pos()
  if not pos then return end
  local px, py = pos.x, pos.y

  if not over_bare_desktop(px, py) then
    pending = nil
    return
  end

  if pending and math.abs(px - pending.x) <= MAX_DIST
      and math.abs(py - pending.y) <= MAX_DIST then
    pending = nil
    hl.exec_cmd(ACTION)
    return
  end

  local this = { x = px, y = py }
  pending = this
  hl.timer(function()
    if pending == this then pending = nil end
  end, { timeout = WINDOW_MS, type = "oneshot" })
end, { non_consuming = true, description = "Double-click desktop: wallpaper switcher" })
