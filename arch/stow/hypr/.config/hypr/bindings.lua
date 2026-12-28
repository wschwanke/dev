-- Keybindings. The shortcut sheet (Super+Shift+/) is built from the descriptions here, written
-- as "Group: Label". Binds that share a description become one row; ones without are left out.

local mod = "SUPER"
local terminal = "uwsm app -- ghostty"
local browser = "uwsm app -- helium-browser"
local browser_alt = "uwsm app -- zen-browser"

local function run(keys, description, cmd, opts)
  opts = opts or {}
  opts.description = description
  hl.bind(keys, hl.dsp.exec_cmd(cmd), opts)
end

local function shell(keys, description, call)
  run(keys, "Hollow Shell: " .. description, "qs ipc call " .. call)
end

local function app(keys, description, cmd)
  run(keys, "Windows & Apps: " .. description, cmd)
end

-- Quickshell surfaces
shell(mod .. " + Space", "App launcher", "launcher toggle")
shell(mod .. " + comma", "Settings", "shell openSettings appearance")
shell(mod .. " + SHIFT + N", "Notifications", "shell toggleNotifications")
shell(mod .. " + SHIFT + V", "Clipboard history", "shell toggleClipboard")
shell(mod .. " + W", "Wallpaper picker", "shell toggleWallpaper")
shell(mod .. " + Tab", "Workspace overview", "shell toggleOverview")
shell(mod .. " + SHIFT + S", "Capture bar", "shell toggleCapture")
shell(mod .. " + SHIFT + slash", "Shortcut sheet", "shell toggleShortcuts")
shell(mod .. " + Escape", "Session menu", "shell toggleSession")

-- Core applications
app(mod .. " + Return", "Terminal", terminal)
app(mod .. " + F", "Files (Yazi)", terminal .. " -e yazi")
app(mod .. " + B", "Browser (Helium)", browser)
app(mod .. " + SHIFT + B", "Browser (Zen)", browser_alt)
app(mod .. " + N", "Editor (Neovim)", terminal .. " -e nvim")
app(mod .. " + T", "System monitor", terminal .. " -e btop")
app(mod .. " + slash", "1Password", "uwsm app -- 1password")
run(mod .. " + CTRL + L", "Hollow Shell: Lock screen", "pidof hyprlock || hyprlock")

-- Screenshots & color picker
run("Print", "Capture: Copy region", 'grim -g "$(slurp)" - | wl-copy')
run("SHIFT + Print", "Capture: Copy full screen", "grim - | wl-copy")
run(mod .. " + SHIFT + C", "Capture: Color picker", "hyprpicker -a")

-- Window management
hl.bind(mod .. " + Q", hl.dsp.window.close(), { description = "Windows & Apps: Close window" })
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }), { description = "Windows & Apps: Toggle floating" })
hl.bind(
  mod .. " + F11",
  hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }),
  { description = "Windows & Apps: Fullscreen" }
)
hl.bind(mod .. " + CTRL + J", hl.dsp.layout("togglesplit"), { description = "Windows & Apps: Toggle split" })

-- Focus (vim + arrow keys) and move windows (vim keys)
for _, bind in ipairs({ { "H", "left" }, { "J", "down" }, { "K", "up" }, { "L", "right" } }) do
  local key, direction = bind[1], bind[2]
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }), { description = "Workspaces & Focus: Move focus" })
  hl.bind(mod .. " + " .. direction, hl.dsp.focus({ direction = direction }))
  hl.bind(
    mod .. " + SHIFT + " .. key,
    hl.dsp.window.move({ direction = direction }),
    { description = "Workspaces & Focus: Move window" }
  )
end

-- Workspaces 1..10 (10 is on the 0 key)
for ws = 1, 10 do
  local key = ws % 10
  hl.bind(
    mod .. " + " .. key,
    hl.dsp.focus({ workspace = ws }),
    { description = "Workspaces & Focus: Switch workspace" }
  )
  hl.bind(
    mod .. " + SHIFT + " .. key,
    hl.dsp.window.move({ workspace = ws }),
    { description = "Workspaces & Focus: Send to workspace" }
  )
end

-- Mouse bindings
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Workspaces & Focus: Drag window" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Workspaces & Focus: Resize window" })

-- Media & brightness keys (route through Quickshell OSD with direct fallback)
local function media(key, cmd, repeating)
  hl.bind(key, hl.dsp.exec_cmd(cmd), { locked = true, repeating = repeating })
end

media("XF86AudioRaiseVolume", "qs ipc call shell volumeUp || wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+", true)
media("XF86AudioLowerVolume", "qs ipc call shell volumeDown || wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", true)
media("XF86AudioMute", "qs ipc call shell volumeMute || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", false)
media("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", false)
media("XF86MonBrightnessUp", "qs ipc call shell brightnessUp || brightnessctl set 5%+", true)
media("XF86MonBrightnessDown", "qs ipc call shell brightnessDown || brightnessctl set 5%-", true)
