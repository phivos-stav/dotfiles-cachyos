-- Keyboard, mouse and touchpad.
-- https://wiki.hypr.land/configuring/core/config-options/#input

hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_model = "",
    -- Caps Lock acts as Escape. Real Caps Lock: press both Shifts.
    kb_options = "caps:escape,shift:both_capslock_cancel",
    kb_rules = "",

    -- To type Greek too, switching with Left Alt + Right Alt (or SUPER + I):
    -- kb_layout = "us,gr",
    -- kb_options = "caps:escape,shift:both_capslock_cancel,grp:alts_toggle",

    follow_mouse = 1,
    sensitivity = 0,

    repeat_rate = 40,
    repeat_delay = 250,
    numlock_by_default = true,

    touchpad = {
      natural_scroll = false, -- turned on in hyprland-gui.lua
      clickfinger_behavior = true,
      scroll_factor = 0.4,
    },
  },

  misc = {
    key_press_enables_dpms = true,
    mouse_move_enables_dpms = true,
  },
})

-- Touchpad scroll speed per terminal.
o.window("(Alacritty|kitty)", { scroll_touchpad = 1.5 })
o.window("(foot|footclient)", { scroll_touchpad = 2.0 })
o.window("com.mitchellh.ghostty", { scroll_touchpad = 0.2 })

-- Three-finger swipe to change workspace.
-- hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
