-- Keybindings. The shortcut sheet (Super+/) is built from the descriptions here, written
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
  run(keys, "Apps: " .. description, cmd)
end

-- Focus the app's window if it has one, otherwise launch it. `class` is lowercase text found in
-- the window class.
local function sole_app(keys, description, class, cmd)
  hl.bind(keys, function()
    for _, window in ipairs(hl.get_windows()) do
      if window.class:lower():find(class, 1, true) then
        hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
        return
      end
    end
    hl.exec_cmd(cmd)
  end, { description = "Apps: " .. description })
end

-- Quickshell surfaces
shell(mod .. " + Space", "App launcher", "launcher toggle")
shell(mod .. " + comma", "Settings", "shell openSettings appearance")
shell(mod .. " + N", "Notifications", "shell toggleNotifications")
shell(mod .. " + SHIFT + V", "Clipboard history", "shell toggleClipboard")
shell(mod .. " + W", "Wallpaper picker", "shell toggleWallpaper")
shell(mod .. " + Tab", "Workspace overview", "shell toggleOverview")
shell(mod .. " + SHIFT + S", "Capture bar", "shell toggleCapture")
shell(mod .. " + slash", "Shortcut sheet", "shell toggleShortcuts")
shell(mod .. " + Escape", "Session menu", "shell toggleSession")

-- Applications: Super+Shift+letter, on the same keys as Omarchy where it has the app.
sole_app(mod .. " + Return", "Herdr (or terminal)", "herdr-app", "xtm-terminal")
app(mod .. " + ALT + Return", "Terminal (Ghostty)", terminal)
app(mod .. " + SHIFT + Return", "Browser (Helium)", browser)
app(mod .. " + SHIFT + B", "Browser (Helium)", browser)
app(mod .. " + SHIFT + ALT + B", "Browser (Zen)", browser_alt)
app(mod .. " + SHIFT + F", "Files (Yazi)", terminal .. " -e yazi")
app(mod .. " + SHIFT + T", "System monitor", terminal .. " -e btop")
sole_app(mod .. " + SHIFT + slash", "1Password", "password", "uwsm app -- 1password")
sole_app(mod .. " + SHIFT + D", "Discord", "discord", "uwsm app -- discord-canary")
run(mod .. " + CTRL + L", "Hollow Shell: Lock screen", "pidof hyprlock || hyprlock")

-- Screenshots & color picker
run("Print", "Capture: Copy region", 'grim -g "$(slurp)" - | wl-copy')
run("SHIFT + Print", "Capture: Copy full screen", "grim - | wl-copy")
run(mod .. " + SHIFT + C", "Capture: Color picker", "hyprpicker -a")

-- Window management
hl.bind(mod .. " + Q", hl.dsp.window.close(), { description = "Windows & Workspaces: Close window" })
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }), { description = "Windows & Workspaces: Toggle floating" })
hl.bind(
  mod .. " + F11",
  hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }),
  { description = "Windows & Workspaces: Fullscreen" }
)
hl.bind(mod .. " + CTRL + J", hl.dsp.layout("togglesplit"), { description = "Windows & Workspaces: Toggle split" })

-- Focus (vim + arrow keys) and move windows (vim keys)
for _, bind in ipairs({ { "H", "left" }, { "J", "down" }, { "K", "up" }, { "L", "right" } }) do
  local key, direction = bind[1], bind[2]
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }), { description = "Windows & Workspaces: Move focus" })
  hl.bind(mod .. " + " .. direction, hl.dsp.focus({ direction = direction }))
  hl.bind(
    mod .. " + SHIFT + " .. key,
    hl.dsp.window.move({ direction = direction }),
    { description = "Windows & Workspaces: Move window" }
  )
end

-- Workspaces 1..10 (10 is on the 0 key)
for ws = 1, 10 do
  local key = ws % 10
  hl.bind(
    mod .. " + " .. key,
    hl.dsp.focus({ workspace = ws }),
    { description = "Windows & Workspaces: Switch workspace" }
  )
  hl.bind(
    mod .. " + SHIFT + " .. key,
    hl.dsp.window.move({ workspace = ws }),
    { description = "Windows & Workspaces: Send to workspace" }
  )
end

-- Mouse bindings
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Windows & Workspaces: Drag window" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Windows & Workspaces: Resize window" })

-- Media & brightness keys (route through Quickshell OSD with direct fallback)
local function media(key, cmd, repeating)
  hl.bind(key, hl.dsp.exec_cmd(cmd), { locked = true, repeating = repeating })
end

media("XF86AudioRaiseVolume", "qs ipc call shell volumeUp || wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+", true)
media("XF86AudioLowerVolume", "qs ipc call shell volumeDown || wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", true)
media("XF86AudioMute", "qs ipc call shell volumeMute || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", false)
media("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", false)
media("XF86MonBrightnessUp", "qs ipc call shell brightnessUp || brightnessctl -c backlight set 5%+", true)
media("XF86MonBrightnessDown", "qs ipc call shell brightnessDown || brightnessctl -c backlight set 5%-", true)
