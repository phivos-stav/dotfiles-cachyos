-- Desktop widgets (fum, peaclock): kitty panels on the layer-shell "bottom"
-- layer, below all windows (see ~/.config/fish/functions/{fum,peaclock}.fish).
-- Layer surfaces can't be dragged or closed like windows, so SUPER + ALT + W
-- toggles an edit mode: the widgets turn into normal floating windows (drag
-- with SUPER + mouse, close with SUPER + W); press it again to send them back
-- behind everything at their new spot. Positions are saved per widget in
-- ~/.local/state/desktop-widgets/. With no widget running, it starts both.
local widgets = {
  { class = "TUI.fum", name = "fum", cmd = "fum" },
  { class = "TUI.peaclock", name = "peaclock", cmd = "peaclock --config-dir ~/.config/peaclock" },
}
local widget_dir = o.home .. "/.local/state/desktop-widgets/"
-- Layer position minus kitty panel margins (the bar pushes panels down).
local widget_offset = { x = 0, y = 34 }

local function widget_xy(v)
  if type(v) ~= "table" then return 0, 0 end
  return v.x or v[1] or 0, v.y or v[2] or 0
end

local function widget_read_margins(name)
  local f = io.open(widget_dir .. name, "r")
  if not f then return nil end
  local left, top = f:read("*a"):match("(%-?%d+)%s+(%-?%d+)")
  f:close()
  if left then return tonumber(left), tonumber(top) end
end

local function widget_write_margins(name, left, top)
  os.execute("mkdir -p " .. o.quote(widget_dir))
  local f = io.open(widget_dir .. name, "w")
  if f then
    f:write(string.format("%d %d\n", left, top))
    f:close()
  end
end

local function widget_launch_panel(w)
  hl.exec_cmd("fish -c " .. o.quote(w.name))
end

local M = {}

function M.toggle()
  -- Edit mode on? Save each floating widget's position and turn it back into a panel.
  local editing = false
  for _, w in ipairs(widgets) do
    for _, win in ipairs(hl.get_windows({ class = w.class }) or {}) do
      editing = true
      local wx, wy = widget_xy(win.at)
      local mx, my = 0, 0
      if win.monitor then mx, my = win.monitor.x or 0, win.monitor.y or 0 end
      widget_write_margins(w.name, wx - mx - widget_offset.x, wy - my - widget_offset.y)
      hl.dispatch(hl.dsp.window.close({ window = win }))
      hl.timer(function() widget_launch_panel(w) end, { timeout = 300, type = "oneshot" })
    end
  end
  if editing then return end

  -- Otherwise turn every running widget panel into a floating window in place.
  local found = false
  for _, w in ipairs(widgets) do
    for _, layer in ipairs(hl.get_layers({ namespace = w.class }) or {}) do
      found = true
      local mon = layer.monitor
      local mx, my = 0, 0
      if mon then mx, my = mon.x or 0, mon.y or 0 end
      local rx, ry = layer.x - mx, layer.y - my
      local left, top = widget_read_margins(w.name)
      if left then widget_offset = { x = rx - left, y = ry - top } end
      hl.exec_cmd("kill " .. layer.pid)
      local rules = { float = true, size = layer.w .. " " .. layer.h, move = rx .. " " .. ry }
      if mon and mon.name then rules.monitor = mon.name end
      hl.exec_cmd("kitty --class " .. w.class .. " " .. w.cmd, rules)
    end
  end

  -- Nothing running at all: start both widgets.
  if not found then
    for _, w in ipairs(widgets) do widget_launch_panel(w) end
  end
end

return M
