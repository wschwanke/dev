---
name: arch-hyprland
description: Change the Hyprland config in the dev repo's arch setup - key bindings, window rules, monitors, input, gaps, animations, environment variables, autostart and per-machine overrides, all in Lua. Use when asked to add or change a shortcut, window rule, monitor layout, gesture or startup program for the Arch desktop. Not for the Omarchy config in ~/.config/hypr.
---

# Hyprland config

Root: `arch/stow/hypr/.config/hypr`. Lua only. Hyprland 0.57+ ignores `hyprland.conf`.

| Change | File |
|---|---|
| Key bindings | `bindings.lua` |
| Keyboard, mouse, touchpad, gestures | `input.lua` |
| Gaps, rounding, blur, animations, layout | `looknfeel.lua` |
| Environment variables | `envs.lua` |
| Startup | `autostart.lua` |
| Border and shadow colors | `arch/themes/templates/hyprland.lua.tmpl` (`arch-theming` skill) |
| One machine's monitors, workspaces, overrides | `arch/hosts/<hostname>/hypr.lua` |
| GPU variables | `arch/modules/20-hardware.sh`, which writes `hardware.lua` |

Load order: `envs`, `hardware`, `monitors`, `input`, `looknfeel`, `bindings`, `autostart`, theme, `host`. Later files win.

Hyprlock, hypridle and hyprpaper still use `.conf` files.

## API

- Look up names in `/usr/share/hypr/stubs/hl.meta.lua` before using them. Old `hyprland.conf` syntax and most web examples don't apply.
- Calls in use: `hl.config`, `hl.bind`, `hl.dsp.*`, `hl.env`, `hl.monitor`, `hl.window_rule`, `hl.workspace_rule`, `hl.gesture`, `hl.curve`, `hl.animation`, `hl.on`, `hl.exec_cmd`.

## Key bindings

| Helper | For |
|---|---|
| `app(keys, name, cmd)` | Launch an app |
| `sole_app(keys, name, class, cmd)` | Focus the app's window, or launch it. `class` matches any part of the window class, ignoring case |
| `shell(keys, name, call)` | Quickshell IPC, such as `"shell toggleTools"` |
| `run(keys, "Group: Label", cmd)` | Any other command |
| `media(key, cmd, repeating)` | Media keys, which also work on the lock screen |
| `hl.bind(keys, dispatcher, opts)` | Window and workspace actions |

```lua
app(mod .. " + SHIFT + M", "Music", "uwsm app -- spotify")
shell(mod .. " + T", "Tools", "shell toggleTools")
```

- Search `bindings.lua` and `arch/hosts/*/hypr.lua` for the keys first.
- Launch graphical apps through `uwsm app --`.
- Apps go on `Super+Shift+letter`, on Omarchy's key where it has one.
- The shortcut sheet is built from descriptions written as `Group: Label`. Binds sharing a description become one row. Binds without one are hidden.
- A new Quickshell surface needs its IPC function first (`arch-quickshell` skill).

## Window rules

```lua
hl.window_rule({ match = { class = "com.mitchellh.ghostty" }, scroll_touchpad = 0.2 })
```

Get the class from `hyprctl clients`.

## Environment variables

`hl.env` reaches apps started by Hyprland. Quickshell and the other systemd services only get variables listed in `session_env` in `autostart.lua`, so add the name there if a service needs it. Log out and back in to apply.

## Startup programs

Long-running helpers are systemd user services:

1. Add `arch/stow/systemd/.config/systemd/user/<name>.service`. Copy `udiskie.service`.
2. Add `Wants=<name>.service` to `xtm-desktop.target`.
3. Add it to the desktop service list in `arch/bin/xtm-doctor` and `arch/test/vm/check-desktop.sh`. Skip the VM test if it needs hardware the VM lacks.

## Per-machine settings

Copy `arch/hosts/example/hypr.lua` to `arch/hosts/<hostname>/hypr.lua`. Get output names from `hyprctl monitors`. Keep machine-specific outputs out of `monitors.lua`.

## Check

```bash
arch/test/check.sh
```

- Runs `Hyprland --verify-config` on the shared config and every host folder.
- On a running install of this setup: `hyprctl reload && hyprctl configerrors`
- New files need `cd arch && ./install.sh --only=stow`. Edits to existing files are live.
- Update the key list in `arch/README.md` when a binding changes.
