-- Berserk borders: the focused window bleeds like the Brand of Sacrifice.
-- A crimson -> dried blood -> black gradient on the focused
-- window. Unfocused windows get dull iron grey.
--
-- Colors come from the current Noctalia palette (noctalia.lua), so the border
-- follows your theme when you switch wallpapers. Loaded after
-- require("noctalia").apply_theme() in hyprland.lua so it wins over it.
-- Remove that require("berserk") line to go back to the plain theme borders.

local palette = require("noctalia").colors

-- "rgb(c3003c)" -> r, g, b
local function rgb(color)
  local hex = color:match("%x%x%x%x%x%x")
  return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

-- Scale a color's brightness by `factor` and give it alpha `a` (0-255).
local function rgba(color, factor, a)
  local r, g, b = rgb(color)
  local function scale(v) return math.min(255, math.floor(v * factor + 0.5)) end
  return string.format("rgba(%02x%02x%02x%02x)", scale(r), scale(g), scale(b), a)
end

local blood = palette.primary

local active_border = {
  colors = {
    rgba(blood, 1.0, 0xff),  -- fresh blood
    rgba(blood, 0.45, 0xff), -- dried blood
    rgba(blood, 0.12, 0xff), -- near black
    rgba(blood, 1.0, 0xff),
  },
  angle = 45,
}
local inactive_border = "rgba(2a2a2acc)" -- dull iron

hl.config({
  general = {
    border_size = 3,
    col = {
      active_border = active_border,
      inactive_border = inactive_border,
    },
  },
  group = {
    col = {
      border_active = active_border,
      border_inactive = inactive_border,
    },
  },
})

-- Keep the gradient still (no rotation).
hl.animation({ leaf = "borderangle", enabled = false })
