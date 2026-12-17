-- Classic global workspaces (1-10 shared across all monitors), with
-- workspace 1 on the Samsung and workspace 2 on the Lenovo.
-- The SUPER + 1..0 bindings are in bindings-default.lua.

local SAMSUNG = "desc:Samsung Electric Company Odyssey G5 HK2Y404787"
local LENOVO = "desc:Lenovo Group Limited LEN T27i-10 V5MY5537"

hl.workspace_rule({ workspace = "1", monitor = SAMSUNG, default = true })
hl.workspace_rule({ workspace = "2", monitor = LENOVO, default = true })

-- Laptop panel: tighter outer gaps than the global 15/20 (in hyprland-gui.lua),
-- which waste too much of the small 1536x864 logical screen.
hl.workspace_rule({ workspace = "m[eDP-1]", gaps_out = 5 })
