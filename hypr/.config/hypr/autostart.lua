-- Programs started with Hyprland.

hl.on("hyprland.start", function()
  -- Lets apps started by systemd/D-Bus see the Wayland session (fixes slow app launches).
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")

  -- Noctalia: bar, launcher, notifications, wallpaper, lock screen, OSD.
  hl.exec_cmd("noctalia")

  -- Mount USB drives automatically.
  hl.exec_cmd("udiskie --automount --no-notify --no-tray")
end)

-- Night light schedule (see hyprsunset.conf):
-- o.launch_on_start("hyprsunset")
