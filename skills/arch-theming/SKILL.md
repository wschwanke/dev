---
name: arch-theming
description: Add or change color themes in the dev repo's arch setup - theme presets in arch/themes, color tokens, app templates and xtm-theme-apply. Use when asked to add a theme or palette, change a theme color, add a color token, or make another app follow the theme on the Arch desktop. Not for Omarchy themes.
---

# Theming

| Path | Role |
|---|---|
| `arch/themes/<name>.json` | Presets |
| `arch/themes/templates/*.tmpl` | One template per app |
| `arch/bin/xtm-theme-apply` | Renders templates and reloads apps |
| `~/.config/theme/current.json` | Active theme: a copy of a preset plus the user's own accent, wallpaper and frame choices |
| `~/.config/theme/generated/` | Output. Never edit |

Quickshell reads `current.json` directly through `Theme.qml`. Other apps use rendered templates.

## Add a preset

1. Copy the closest `arch/themes/*.json` to `<name>.json`.
2. Set `name` to the file name, then `displayName`, `mode` (`dark` or `light`), `nvimTheme` and `doomTheme`.
3. Keep every key in `colors` and `ansi`. Use 6-digit hex.
4. `nvimTheme` must match a `cond` in `arch/stow/nvim/.config/nvim/lua/config/themes.lua`, and `doomTheme` must name an installed Doom Emacs theme (add its package in `arch/stow/doom/.config/doom/packages.el` if needed).
5. Leave `wallpaper` as `""` to use the generated one.

The settings and `--list` pick up the new file without registration.

### Color roles

| Token | Used for |
|---|---|
| `bg_dim` | Bar, frame, drawers |
| `bg` | Terminal background |
| `bg_alt` | Controls at rest |
| `surface` | Hover |
| `surface_high` | Slider rails |
| `border`, `border_control`, `border_active` | Hairlines, control outlines, active window |
| `fg`, `fg_muted`, `fg_subtle` | Text, secondary text, disabled text |
| `accent`, `on_accent` | Selected fill, and text on it |

Check that `fg` and `fg_muted` read well on `bg_dim` and `bg_alt`, and `on_accent` on `accent`.

## Change a preset's colors

`--reload` renders `current.json`, not the preset. Run `xtm-theme-apply <name>` to load an edited preset. That replaces the user's accent, wallpaper and frame choices, so say so first.

## Add a color token

1. Add it to `colors` in every preset.
2. Add a property with a default to `Theme.qml`, and a line for it in `loadFromText`.
3. Use it in templates as `{{colors.<token>}}`.

An existing `current.json` lacks the new token, so `--reload` fails with `Unknown token` until a preset is applied again. `install.sh` runs `--reload`, so existing installs hit this too.

## Theme another app

1. Add `arch/themes/templates/<app>.<ext>.tmpl`.
2. Add it to `outputs` in `xtm-theme-apply`. A template missing from `outputs` is never rendered.
3. Write to `gen_dir` and include that file from the app's stowed config. Write straight to the app's config path only if it can't include files.
4. If the app can reload its config, add that to `reload_running_apps`.

| Placeholder | Gives |
|---|---|
| `{{colors.accent}}` | `#a7c080` |
| `{{colors.accent.hex}}` | `a7c080` |
| `{{colors.accent.rgb}}` | `167, 192, 128` |
| `{{ansi.0}}` | `#343f44` |
| `{{mode}}` | `dark` |

JSON booleans render as `True` and `False`.

## Check

Render every preset without touching the live theme:

```bash
out="$(mktemp -d)"
for t in $(arch/bin/xtm-theme-apply --list); do
  arch/bin/xtm-theme-apply --no-reload --config-home "$out/$t" "$t" || break
done
arch/test/check.sh
```

Read the rendered file for any template you changed.
