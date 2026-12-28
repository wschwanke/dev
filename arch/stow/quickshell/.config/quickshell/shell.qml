import QtQuick
import Quickshell
import Quickshell.Io
import "drawers"

// Everforest Hollow Quickshell entrypoint.
// Live-themed via ~/.config/theme/current.json (Theme.qml).
ShellRoot {
    id: root

    // Per-monitor Hollow top bar + optional 10px hollow bezel frame
    Variants {
        model: Quickshell.screens

        Scope {
            required property var modelData
            TopBar { screen: modelData }
            HollowFrame { screen: modelData }
        }
    }

    // Shell drawers & overlays
    QuickSettingsDrawer {}
    CalendarDrawer {}
    NotificationsDrawer {}
    SystemDrawer {}
    ToolsDrawer {}
    ClipboardDrawer {}
    ShortcutSheet {}
    WallpaperDrawer {}
    OverviewDrawer {}
    CaptureDrawer {}
    SessionDrawer {}
    SettingsDrawer {}
    NotificationToasts {}
    Launcher {}
    OsdPopup {}
    PolkitOverlay {}

    // IPC handlers for Hyprland keybindings (`qs ipc call ...`)
    IpcHandler {
        target: "launcher"
        function toggle(): void { ShellState.toggleLauncher(); }
    }

    IpcHandler {
        target: "shell"
        function toggleQuickSettings(): void { ShellState.toggleDrawer("quick"); }
        function toggleCalendar(): void { ShellState.toggleDrawer("calendar"); }
        function toggleNotifications(): void { ShellState.toggleDrawer("notifications"); }
        function toggleSystem(): void { ShellState.toggleDrawer("system"); }
        function toggleTools(): void { ShellState.toggleDrawer("tools"); }
        function toggleClipboard(): void { ShellState.toggleDrawer("clipboard"); }
        function toggleShortcuts(): void { ShellState.toggleDrawer("shortcuts"); }
        function toggleWallpaper(): void { ShellState.toggleDrawer("wallpaper"); }
        function toggleOverview(): void { ShellState.toggleDrawer("overview"); }
        function toggleCapture(): void { ShellState.toggleDrawer("capture"); }
        function toggleSession(): void { ShellState.toggleDrawer("session"); }
        function openSettings(tab: string): void { ShellState.openSettings(tab || "appearance"); }
        function recordingChanged(active: bool): void { ShellState.setRecording(active); }
        function closeAll(): void { ShellState.closeAll(); }
        function volumeUp(): void { ShellState.setVolume(ShellState.volume + 0.05); }
        function volumeDown(): void { ShellState.setVolume(ShellState.volume - 0.05); }
        function volumeMute(): void { ShellState.toggleMute(); }
        function brightnessUp(): void { ShellState.setBrightness(ShellState.brightness + 0.05); }
        function brightnessDown(): void { ShellState.setBrightness(ShellState.brightness - 0.05); }
    }
}
