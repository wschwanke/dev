pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Shared Everforest Hollow design system & live JSON palette loader.
// Watches ~/.config/theme/current.json for instant updates across the shell,
// and exposes helpers that call `xtm-theme-apply` to propagate changes system-wide.
Singleton {
    id: root

    readonly property string themePath: Quickshell.env("HOME") + "/.config/theme/current.json"
    readonly property string themeApplyBin: Quickshell.env("HOME") + "/.local/bin/xtm-theme-apply"

    // Metadata & layout flags
    property string name: "everforest"
    property string displayName: "Everforest Dark"
    property string mode: "dark"
    property bool hollowFrame: true
    property string wallpaper: ""
    property var availablePresets: ["everforest", "everforest-light", "gruvbox-material", "catppuccin-mocha"]

    // Core Everforest Hollow color tokens
    property color bgDim: "#232a2e"          // --surface-dim (top bar, hollow bezel, drawer ground)
    property color bg: "#2d353b"             // --surface (bg0)
    property color bgAlt: "#343f44"          // --surface-raised (bg1, inactive controls)
    property color surface: "#3d484d"        // --surface-overlay (bg2, hover surfaces)
    property color surfaceHigh: "#475258"    // --bg3 (slider rails, elevated pills)
    property color border: "#4f585e"         // --hairline (bg4)
    property color borderControl: "#859289"  // --border-control (grey1)
    property color borderActive: "#a7c080"   // active outline
    property color selection: "#543a48"      // --bg_visual
    property color fg: "#d3c6aa"             // --text
    property color fgMuted: "#9da9a0"        // --text-muted
    property color fgSubtle: "#7a8478"       // --grey0
    property color accent: "#a7c080"         // --accent
    property color accentAlt: "#7fbbb3"      // secondary accent
    property color accentFg: "#232a2e"       // --on-accent

    property color red: "#e67e80"
    property color orange: "#e69875"
    property color yellow: "#dbbc7f"
    property color green: "#a7c080"
    property color aqua: "#83c092"
    property color blue: "#7fbbb3"
    property color purple: "#d699b6"

    // Hollow design metrics & motion constants
    readonly property int barHeight: 32
    readonly property int frameWidth: 10
    readonly property int radiusSm: 4
    readonly property int radiusMd: 6
    readonly property int radiusLg: 10
    readonly property int space1: 4
    readonly property int space2: 8
    readonly property int space3: 12
    readonly property int space4: 16
    readonly property int panelWidth: 360
    readonly property int launcherWidth: 560
    readonly property int osdWidth: 240

    readonly property int animFast: 120
    readonly property int animMedium: 180
    readonly property int animSlow: 240

    readonly property string fontSans: "Noto Sans"
    readonly property string fontMono: "SauceCodePro Nerd Font Mono"

    property var rawData: ({})

    function loadFromText(raw) {
        if (!raw || raw.trim().length === 0) return;
        try {
            const data = JSON.parse(raw);
            root.rawData = data;
            if (data.name) root.name = data.name;
            if (data.displayName) root.displayName = data.displayName;
            if (data.mode) root.mode = data.mode;
            if (typeof data.hollowFrame === "boolean") root.hollowFrame = data.hollowFrame;
            if (typeof data.wallpaper === "string") root.wallpaper = data.wallpaper;

            const c = data.colors || {};
            if (c.bg_dim) root.bgDim = c.bg_dim;
            if (c.bg) root.bg = c.bg;
            if (c.bg_alt) root.bgAlt = c.bg_alt;
            if (c.surface) root.surface = c.surface;
            if (c.surface_high) root.surfaceHigh = c.surface_high;
            if (c.border) root.border = c.border;
            if (c.border_control) root.borderControl = c.border_control;
            if (c.border_active) root.borderActive = c.border_active;
            if (c.selection) root.selection = c.selection;
            if (c.fg) root.fg = c.fg;
            if (c.fg_muted) root.fgMuted = c.fg_muted;
            if (c.fg_subtle) root.fgSubtle = c.fg_subtle;
            if (c.accent) root.accent = c.accent;
            if (c.accent_alt) root.accentAlt = c.accent_alt;
            if (c.on_accent) root.accentFg = c.on_accent;
            if (c.red) root.red = c.red;
            if (c.orange) root.orange = c.orange;
            if (c.yellow) root.yellow = c.yellow;
            if (c.green) root.green = c.green;
            if (c.aqua) root.aqua = c.aqua;
            if (c.blue) root.blue = c.blue;
            if (c.purple) root.purple = c.purple;
        } catch (err) {
            console.warn("Theme.qml: failed to parse current.json:", err);
        }
    }

    function applyPreset(presetName) {
        applyProc.command = [root.themeApplyBin, presetName];
        applyProc.running = true;
    }

    function updateCurrentJson(mutator) {
        // Clone current rawData, mutate it, write via python atomically, and run xtm-theme-apply --reload
        const next = JSON.parse(JSON.stringify(root.rawData || {}));
        if (!next.colors) next.colors = {};
        mutator(next);
        const payload = JSON.stringify(next, null, 2) + "\n";
        writeAndReloadProc.command = [
            "python3", "-c",
            "import pathlib, sys; p = pathlib.Path(sys.argv[1]); p.parent.mkdir(parents=True, exist_ok=True); t = p.with_suffix('.tmp'); t.write_text(sys.argv[2], encoding='utf-8'); t.replace(p)",
            root.themePath,
            payload
        ];
        writeAndReloadProc.running = true;
    }

    function setAccent(hexColor) {
        root.accent = hexColor;
        root.borderActive = hexColor;
        updateCurrentJson(data => {
            data.colors.accent = hexColor;
            data.colors.border_active = hexColor;
        });
    }

    function setHollowFrame(enabled) {
        root.hollowFrame = enabled;
        updateCurrentJson(data => {
            data.hollowFrame = enabled;
        });
    }

    function setWallpaper(path) {
        root.wallpaper = path;
        updateCurrentJson(data => {
            data.wallpaper = path;
        });
    }

    function refreshPresets() {
        listPresetsProc.running = true;
    }

    Component.onCompleted: refreshPresets()

    FileView {
        id: themeFile
        path: root.themePath
        watchChanges: true
        onLoaded: root.loadFromText(text())
        onFileChanged: reload()
    }

    Process {
        id: applyProc
        onExited: themeFile.reload()
    }

    Process {
        id: writeAndReloadProc
        onExited: (code) => {
            if (code === 0) {
                reloadProc.running = true;
            }
        }
    }

    Process {
        id: reloadProc
        command: [root.themeApplyBin, "--reload"]
        onExited: themeFile.reload()
    }

    Process {
        id: listPresetsProc
        command: [root.themeApplyBin, "--list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n").map(s => s.trim()).filter(s => s.length > 0);
                if (lines.length > 0) root.availablePresets = lines;
            }
        }
    }
}
