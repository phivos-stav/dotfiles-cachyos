-- Programs started with Hyprland.

hl.on("hyprland.start", function()
  -- Lets apps started by systemd/D-Bus see the Wayland session (fixes slow app launches).
  hl.exec_cmd("dbus-update-activation-environment --systemd --all")

  -- Desktop shell: the socat Quickshell (launcher, notifications, wallpaper, lock, OSD).
  hl.exec_cmd("qs -c socat -d")

  -- Mount USB drives automatically.
  hl.exec_cmd("udiskie --automount --no-notify --no-tray")
end)

-- Night light schedule (see hyprsunset.conf):
-- o.launch_on_start("hyprsunset")
