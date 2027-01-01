pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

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
    property color bgDim: "#232a2e"
    property color bg: "#2d353b"
    property color bgAlt: "#343f44"
    property color surface: "#3d484d"
    property color surfaceHigh: "#475258"
    property color border: "#4f585e"
    property color borderControl: "#859289"
    property color borderActive: "#a7c080"
    property color selection: "#543a48"
    property color fg: "#d3c6aa"
    property color fgMuted: "#9da9a0"
    property color fgSubtle: "#7a8478"
    property color accent: "#a7c080"
    property color accentAlt: "#7fbbb3"
    property color accentFg: "#232a2e"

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
    property bool writePending: false

    function colorToHex(c) {
        const s = String(c);
        if (/^#[0-9a-fA-F]{6}$/.test(s)) return s.toLowerCase();
        if (/^#[0-9a-fA-F]{8}$/.test(s)) return ("#" + s.slice(3)).toLowerCase();
        const r = Math.round(c.r * 255).toString(16).padStart(2, "0");
        const g = Math.round(c.g * 255).toString(16).padStart(2, "0");
        const b = Math.round(c.b * 255).toString(16).padStart(2, "0");
        return ("#" + r + g + b).toLowerCase();
    }

    function relLuminance(hex) {
        const h = hex.replace("#", "");
        const chans = [0, 2, 4].map(i => {
            const v = parseInt(h.slice(i, i + 2), 16) / 255;
            return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        });
        return 0.2126 * chans[0] + 0.7152 * chans[1] + 0.0722 * chans[2];
    }

    function pickOnAccent(accentHex) {
        const lumA = relLuminance(accentHex);
        const darkCand = colorToHex(root.mode === "light" ? root.fg : root.bgDim);
        const lightCand = colorToHex(root.mode === "light" ? root.bg : root.fg);
        const contrast = (hex) => {
            const l = relLuminance(hex);
            return (Math.max(lumA, l) + 0.05) / (Math.min(lumA, l) + 0.05);
        };
        return contrast(lightCand) >= contrast(darkCand) ? lightCand : darkCand;
    }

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

    function flushCurrentJson() {
        const payload = JSON.stringify(root.rawData, null, 2) + "\n";
        writeAndReloadProc.command = [
            "python3", "-c",
            "import json, pathlib, sys\n" +
            "p = pathlib.Path(sys.argv[1])\n" +
            "patch = json.loads(sys.argv[2])\n" +
            "if not patch.get('ansi'):\n" +
            "  src = p.parent / 'source' / ((patch.get('name') or 'everforest') + '.json')\n" +
            "  base = json.loads(src.read_text(encoding='utf-8')) if src.is_file() else {}\n" +
            "  base_colors = base.get('colors', {})\n" +
            "  base_colors.update(patch.get('colors', {}))\n" +
            "  base.update(patch)\n" +
            "  base['colors'] = base_colors\n" +
            "  patch = base\n" +
            "p.parent.mkdir(parents=True, exist_ok=True)\n" +
            "t = p.with_suffix('.tmp')\n" +
            "t.write_text(json.dumps(patch, indent=2) + '\\n', encoding='utf-8')\n" +
            "t.replace(p)\n",
            root.themePath,
            payload
        ];
        writeAndReloadProc.running = true;
    }

    function updateCurrentJson(mutator) {
        const next = JSON.parse(JSON.stringify(root.rawData || {}));
        if (!next.colors) next.colors = {};
        mutator(next);
        root.rawData = next;
        if (writeAndReloadProc.running || reloadProc.running) {
            root.writePending = true;
            return;
        }
        flushCurrentJson();
    }

    function setAccent(colorValue) {
        const hexColor = colorToHex(colorValue);
        const onAccent = pickOnAccent(hexColor);
        root.accent = hexColor;
        root.borderActive = hexColor;
        root.accentFg = onAccent;
        updateCurrentJson(data => {
            data.colors.accent = hexColor;
            data.colors.border_active = hexColor;
            data.colors.on_accent = onAccent;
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
            } else if (root.writePending) {
                root.writePending = false;
                root.flushCurrentJson();
            }
        }
    }

    Process {
        id: reloadProc
        command: [root.themeApplyBin, "--reload"]
        onExited: {
            if (root.writePending) {
                root.writePending = false;
                root.flushCurrentJson();
            } else {
                themeFile.reload();
            }
        }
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
