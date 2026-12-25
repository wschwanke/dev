-- Keybindings (keep drawers/ShortcutSheet.qml in sync)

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
  run(keys, description .. " (Quickshell)", "qs ipc call " .. call)
end

-- Quickshell surfaces
shell(mod .. " + Space", "App launcher", "launcher toggle")
shell(mod .. " + comma", "Settings", "shell openSettings appearance")
shell(mod .. " + SHIFT + N", "Notifications", "shell toggleNotifications")
shell(mod .. " + SHIFT + V", "Clipboard history", "shell toggleClipboard")
shell(mod .. " + W", "Wallpaper picker", "shell toggleWallpaper")
shell(mod .. " + Tab", "Workspace overview", "shell toggleOverview")
shell(mod .. " + SHIFT + S", "Screenshot capture bar", "shell toggleCapture")
shell(mod .. " + SHIFT + slash", "Shortcut cheat sheet", "shell toggleShortcuts")
shell(mod .. " + Escape", "Session menu", "shell toggleSession")

-- Core applications
run(mod .. " + Return", "Terminal", terminal)
run(mod .. " + F", "File browser (Yazi)", terminal .. " -e yazi")
run(mod .. " + B", "Browser (Helium)", browser)
run(mod .. " + SHIFT + B", "Browser (Zen)", browser_alt)
run(mod .. " + N", "Editor (Neovim)", terminal .. " -e nvim")
run(mod .. " + T", "System monitor (btop)", terminal .. " -e btop")
run(mod .. " + slash", "1Password", "uwsm app -- 1password")
run(mod .. " + CTRL + L", "Lock screen", "pidof hyprlock || hyprlock")

-- Screenshots & color picker
run("Print", "Screenshot region to clipboard", 'grim -g "$(slurp)" - | wl-copy')
run("SHIFT + Print", "Screenshot full screen to clipboard", "grim - | wl-copy")
run(mod .. " + SHIFT + C", "Color picker", "hyprpicker -a")

-- Window management
hl.bind(mod .. " + Q", hl.dsp.window.close(), { description = "Close window" })
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(
  mod .. " + F11",
  hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }),
  { description = "Fullscreen" }
)
hl.bind(mod .. " + CTRL + J", hl.dsp.layout("togglesplit"), { description = "Toggle split direction" })

-- Focus (vim + arrow keys) and move windows (vim keys)
local directions = { H = "left", J = "down", K = "up", L = "right" }
for key, direction in pairs(directions) do
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
  hl.bind(mod .. " + " .. direction, hl.dsp.focus({ direction = direction }))
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
end

-- Workspaces 1..10 (10 is on the 0 key)
for ws = 1, 10 do
  local key = ws % 10
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = ws }))
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }))
end

-- Mouse bindings
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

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
