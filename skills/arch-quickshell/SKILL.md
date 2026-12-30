---
name: arch-quickshell
description: Add or change Quickshell UI in arch/stow/quickshell of the dev repo - top bar buttons, drawers, settings tabs, quick settings tiles, reusable components, IPC calls and shell state. Use when asked for a new widget, drawer, bar icon, toggle, slider or panel in the Arch desktop shell. Not for the Omarchy shell.
---

# Quickshell components

Root: `arch/stow/quickshell/.config/quickshell`

| Path | Holds |
|---|---|
| `shell.qml` | Every surface, plus `IpcHandler` functions |
| `ShellState.qml` | Shared state, services, processes, actions |
| `Theme.qml` | Colors, spacing, radii, fonts, animation times |
| `TopBar.qml` | Bar: left, center and right rows |
| `drawers/` | One file per drawer, built on `HollowDrawer` |
| `components/` | Reusable controls |

## Reuse first

| Need | Use |
|---|---|
| Bar icon or small text button | `BarButton`: `active`, `clicked`, `rightClicked`, `scrolled(deltaY)` |
| On/off tile | `QuickTile`: `icon`, `title`, `subtitle`, `active` |
| 0-1 slider | `HollowSlider`: `label`, `value`, `muted`, `moved(v)`, `labelClicked` |
| Panel | `HollowDrawer`: `open`, `alignment`, `drawerWidth`, `drawerHeight`, `marginTop` |
| Volume-style popup | `ShellState.showOsd(icon, label, value)` |

## Rules

- Colors, spacing, radii, fonts and durations come from `Theme`. No hex values.
- Text on `Theme.accent` uses `Theme.accentFg`.
- Icons are Nerd Font glyphs in `Theme.fontMono`. Labels use `Theme.fontSans`.
- State used by more than one file goes in `ShellState`. State used by one drawer stays in it.
- Prefer a Quickshell service (`UPower`, `Pipewire`, `Networking`, `Bluetooth`, `Mpris`) over polling a command.
- Hide hardware-specific UI with a `ShellState` flag, as `hasBattery` and `hasBrightness` do.
- Launch apps with `ShellState.launch([...])`. Run one-off shell commands with `ShellState.runDetached(cmd)`.
- Pass user text to `Process.command` as its own array item, never inside an `sh -c` string.
- `Hyprland.dispatch` takes Lua: `Hyprland.dispatch("hl.dsp.focus({ workspace = 3 })")`.
- A new command-line dependency goes in `arch/packages/desktop.txt`.

## Add a drawer

1. Create `drawers/<Name>Drawer.qml`:

```qml
import QtQuick
import QtQuick.Layouts
import ".."
import "../components"

HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "example"
    alignment: "right"
    drawerWidth: Theme.panelWidth
    drawerHeight: body.implicitHeight + Theme.space4 * 2

    ColumnLayout {
        id: body
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.space3

        Text {
            text: "Example"
            font.family: Theme.fontSans
            font.pixelSize: 16
            font.weight: Font.DemiBold
            color: Theme.fg
        }
    }
}
```

2. Add `<Name>Drawer {}` to the drawer list in `shell.qml`.
3. Add to the `shell` `IpcHandler`: `function toggleExample(): void { ShellState.toggleDrawer("example"); }`
4. Open it from a `BarButton` in `TopBar.qml`, a key binding (`arch-hyprland` skill), or both.
5. If it needs fresh network, brightness or night light data on open, add its name to the `refreshSystemState()` condition in `toggleDrawer`.

`marginTop: 0` attaches the drawer to the bar. A value of 44-52 makes it a floating panel. Cap long content with `Math.min(...)` and make it scroll.

## Add a bar button

```qml
BarButton {
    active: ShellState.activeDrawer === "example"
    onClicked: ShellState.toggleDrawer("example")

    Text {
        text: "󰄱"
        font.family: Theme.fontMono
        font.pixelSize: 14
        color: Theme.fg
    }
}
```

`BarButton` sizes itself from its first child, so wrap several items in one `Row`.

## Add a settings tab

In `drawers/SettingsDrawer.qml`:

1. Add an entry to the tab model. Its `id` is the tab name.
2. Add a `ColumnLayout` with `visible: ShellState.settingsTab === "<id>"`.
3. Link to it with `ShellState.openSettings("<id>")`.

## Add a component

- `components/` and `drawers/` need no registration. The directory import finds new files.
- A new file in the root directory needs a line in `qmldir`.
- Components import `".."` for `Theme` and `ShellState`.
- Expose properties and signals. Leave `ShellState` calls to the caller.

## Check

```bash
/usr/lib/qt6/bin/qmllint <changed files>
quickshell -p arch/stow/quickshell/.config/quickshell
```

- `qmllint` prints `unqualified` warnings for existing code. Syntax errors and unknown types are the ones to fix.
- `arch/test/check.sh` does not check QML.
- The preview needs a running Hyprland session and shows a second bar if a shell is already running.
- New files reach `~/.config` only after `cd arch && ./install.sh --only=stow`. Edits to existing files are live.
- Logs: `journalctl --user -u quickshell`
- Update the drawer or key list in `arch/README.md`.
