-- Small helper library, exposed as the global `o`, for writing bindings and
-- rules (o.bind, o.rebind, o.window, o.launch_on_start).

local apps = require("apps")

o = {}

o.apps = apps
o.home = os.getenv("HOME") or "~"
o.bin = o.home .. "/.local/bin/"   -- helper scripts installed by install.sh
o.noctalia = "noctalia msg "       -- Noctalia IPC prefix

-- Which desktop shell to run: "caelestia" or "noctalia".
-- Change it, then log out and back in. caelestia.lua holds the Caelestia binds.
o.shell = "caelestia"
-- With o.shell = "caelestia": which Quickshell desktop to start at login.
-- "socat" = the Dynamic Island shell in ~/.config/quickshell/socat, "caelestia" = Caelestia's own.
-- Keybinds follow whichever one is running (~/.local/bin/shell-do), so either works.
o.desktop = "socat"
o.lock_cmd = o.shell == "caelestia" and (o.bin .. "shell-do lock") or (o.noctalia .. "session lock")

function o.quote(value)
  return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

-------------------------------------------------------------------------------
-- Windows
-------------------------------------------------------------------------------

function o.window(match, rules)
  rules.match = rules.match or {}
  if type(match) == "string" then
    rules.match.class = match
  else
    for key, value in pairs(match) do
      rules.match[key] = value
    end
  end
  return hl.window_rule(rules)
end

function o.has_tag(window, wanted)
  if not window then return false end
  for _, tag in ipairs(window.tags or {}) do
    -- Dynamic tags carry a trailing "*".
    if tag:gsub("%*$", "") == wanted then
      return true
    end
  end
  return false
end

function o.active_window_is_terminal()
  return o.has_tag(hl.get_active_window(), "terminal")
end

-- Focus the first window whose class contains `needle` (plain text, case-
-- insensitive). Returns true when one was found.
function o.focus_window_with_class(needle)
  needle = needle:lower()
  for _, window in ipairs(hl.get_windows() or {}) do
    local class = (window.class or ""):lower()
    if class:find(needle, 1, true) then
      hl.dispatch(hl.dsp.focus({ window = window }))
      return true
    end
  end
  return false
end

-------------------------------------------------------------------------------
-- Launching
-------------------------------------------------------------------------------

-- A command that starts in the working directory of the focused terminal
-- (as SUPER + RETURN does), or in $HOME otherwise.
local function in_terminal_cwd(command)
  local window = hl.get_active_window()
  if window and window.pid and o.has_tag(window, "terminal") then
    return string.format(
      'd=$(readlink "/proc/$(pgrep -P %d | tail -n1)/cwd" 2>/dev/null); cd "${d:-$HOME}"; exec %s',
      window.pid, command)
  end
  return 'cd "$HOME"; exec ' .. command
end

function o.launch_terminal(command)
  return function()
    local cmd = apps.terminal
    if command then cmd = cmd .. " -e " .. command end
    hl.exec_cmd(in_terminal_cwd(cmd))
  end
end

function o.launch_file_manager_cwd()
  return function()
    hl.exec_cmd(in_terminal_cwd(apps.file_manager .. " ."))
  end
end

-- Run `command`, or focus its window if one whose class contains `class` exists.
function o.launch_or_focus(class, command)
  return function()
    if not o.focus_window_with_class(class) then
      hl.exec_cmd(command)
    end
  end
end

function o.webapp_command(url)
  return apps.webapp_browser .. " --app=" .. o.quote(url)
end

-- Open a URL as a web app. With focus = true an already-open window for the
-- same site is focused instead of opening a second one.
function o.webapp(url, focus)
  if not focus then
    return o.webapp_command(url)
  end
  -- Chromium names app windows after the host, e.g. chrome-github.com__-Default.
  local host = url:match("^%a+://([^/?#]+)") or url
  return o.launch_or_focus(host, o.webapp_command(url))
end

function o.launch_on_start(command)
  hl.on("hyprland.start", function()
    hl.exec_cmd(command)
  end)
end

-------------------------------------------------------------------------------
-- Binding
-------------------------------------------------------------------------------

-- Turn the action shorthands into something hl.bind accepts:
--   "some command"                    run a shell command
--   function() ... end                run Lua
--   { webapp = url, focus = bool }    open a web app
--   { launch = cmd, focus = class }   launch (or focus) an app
--   { tui = cmd }                     run a command in the terminal
--   hl.dsp.*(...)                     a Hyprland dispatcher
local function to_dispatcher(action)
  local kind = type(action)
  if kind == "string" then
    return hl.dsp.exec_cmd(action)
  elseif kind == "table" and getmetatable(action) == nil then
    if action.webapp then
      return to_dispatcher(o.webapp(action.webapp, action.focus))
    elseif action.launch and action.focus then
      local class = type(action.focus) == "string" and action.focus:gsub("[%^%$]", "") or action.launch
      return o.launch_or_focus(class, action.launch)
    elseif action.launch then
      return hl.dsp.exec_cmd(action.launch)
    elseif action.tui then
      return o.launch_terminal(action.tui)
    end
    error("o.bind: unknown action table")
  end
  return action
end

-- Every binding made through o.bind, for the SUPER + K cheat sheet.
o.bindings = {}

local function forget(keys)
  for i = #o.bindings, 1, -1 do
    if o.bindings[i].keys == keys then table.remove(o.bindings, i) end
  end
end

function o.bind(keys, description, action, options)
  if description then
    forget(keys)
    table.insert(o.bindings, { keys = keys, description = description })
  end
  local opts = {}
  for key, value in pairs(options or {}) do
    opts[key] = value
  end
  if description then
    opts.description = description
  end
  return hl.bind(keys, to_dispatcher(action), opts)
end

-- Replace whatever is bound to `keys`.
function o.rebind(keys, description, action, options)
  o.unbind(keys)
  return o.bind(keys, description, action, options)
end

-- Remove whatever is bound to `keys`.
function o.unbind(keys)
  forget(keys)
  hl.unbind(keys)
end

-- Write "keys<TAB>description" lines for the keybinding cheat sheet.
function o.write_keybindings()
  local dir = (os.getenv("XDG_CACHE_HOME") or (o.home .. "/.cache"))
  local file = io.open(dir .. "/hypr-keybindings.tsv", "w")
  if not file then return end
  for _, b in ipairs(o.bindings) do
    file:write(b.keys, "\t", b.description, "\n")
  end
  file:close()
end

-- Press a key chord in the focused window (used by the universal clipboard
-- bindings). The down/up split avoids stuck synthetic keys.
function o.send_shortcut_once(mods, key)
  return function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end
end

return o
