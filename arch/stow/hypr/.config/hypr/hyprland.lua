local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")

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
