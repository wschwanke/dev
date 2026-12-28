-- Hyprland configuration (Lua; Hyprland 0.57+ no longer reads hyprland.conf).
-- API reference: https://wiki.hypr.land/configuring/ and /usr/share/hypr/stubs/hl.meta.lua

local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")

-- Generated files live outside this repo and may not exist yet, so a missing one is skipped.
--   hypr/hardware.lua             machine-specific GPU env, written by modules/20-hardware.sh
--   theme/generated/hyprland.lua  theme colors, written by xtm-theme-apply
--   hypr/host.lua                 link to hosts/<hostname>/hypr.lua, made by modules/95-stow.sh
local function require_generated(module)
  local file = io.open(module .. ".lua", "r")
  if file then
    file:close()
    require(module)
  end
end

require("envs")
require_generated(config_home .. "/hypr/hardware")
require("monitors")
require("input")
require("looknfeel")
require("bindings")
require("autostart")
require_generated(config_home .. "/theme/generated/hyprland")
require_generated(config_home .. "/hypr/host")
