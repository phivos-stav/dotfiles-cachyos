-- Your default programs. Change these if you use something else;
-- every keybinding that opens an app reads from here.

return {
  terminal       = "kitty",
  browser        = "chromium",
  -- Web apps (SUPER + SHIFT + G, Blackboard, ...) open in an app window.
  -- Needs a Chromium-based browser: chromium, google-chrome-stable, brave, vivaldi...
  webapp_browser = "chromium",
  file_manager   = "nautilus --new-window",
  editor         = "nvim", -- opened inside the terminal
  launcher       = "rofi -show drun",
}
