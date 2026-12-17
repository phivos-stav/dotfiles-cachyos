-- Programs started with Hyprland.

hl.on("hyprland.start", function()
  -- Lets apps started by systemd/D-Bus see the Wayland session (fixes slow app launches).
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")

  -- Desktop shell (bar, launcher, notifications, wallpaper, lock, OSD).
  -- Pick which one in lib.lua (o.shell).
  if o.shell == "caelestia" and o.desktop == "socat" then
    hl.exec_cmd("qs -c socat -d")
  elseif o.shell == "caelestia" then
    -- caelestia-pokemon first: rebuilds ~/.config/quickshell/caelestia (stock shell + a random
    -- theme-coloured gen 1-3 Pokemon under the dashboard media player) from the current package.
    hl.exec_cmd("sh -c 'caelestia-pokemon; caelestia shell -d'")
  else
    hl.exec_cmd("noctalia")
  end

  -- Mount USB drives automatically.
  hl.exec_cmd("udiskie --automount --no-notify --no-tray")
end)

-- Night light schedule (see hyprsunset.conf):
-- o.launch_on_start("hyprsunset")
