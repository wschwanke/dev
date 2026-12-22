pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.Notifications
import Quickshell.Services.UPower
import Quickshell.Bluetooth

// Central reactive shell state: drawers, launcher, OSD, notifications,
// Wi-Fi/network, brightness, night light, and audio helpers.
Singleton {
    id: root

    // Active top-bar drawer: "", "quick", "calendar", "notifications", "session", "settings", "system", "tools", "clipboard", "shortcuts", "wallpaper"
    property string activeDrawer: ""
    property string settingsTab: "appearance"
    property bool launcherOpen: false
    property bool trayExpanded: false
    property bool doNotDisturb: false
    property bool nightLightActive: false
    property bool clock24h: true
    property bool clockShowSeconds: false
    property int toastTimeoutMs: 5000
    property string weatherText: ""

    // Focus timer state (shown in TopBar while active)
    property bool timerRunning: false
    property int timerRemaining: 1500
    readonly property string timerDisplay: {
        const mins = Math.floor(timerRemaining / 60);
        const secs = timerRemaining % 60;
        return (mins < 10 ? "0" : "") + mins + ":" + (secs < 10 ? "0" : "") + secs;
    }

    // Network telemetry (refreshed via nmcli)
    property bool wifiEnabled: true
    property string networkType: "none"   // "wifi", "ethernet", "none"
    property string networkName: "Disconnected"
    property int wifiSignal: 0
    property var wifiNetworks: []

    // Brightness telemetry (laptop backlights via brightnessctl)
    property bool hasBrightness: false
    property real brightness: 1.0

    // OSD overlay state
    property bool osdVisible: false
    property string osdIcon: "󰕾"
    property string osdLabel: "Volume"
    property real osdValue: 0.0

    // Notification server state
    property var notificationHistory: []
    property var activeToasts: []
    readonly property int unreadCount: notificationHistory.length

    // PipeWire default sink & source (microphone) bindings
    readonly property var audioSink: Pipewire.defaultAudioSink
    readonly property real volume: (audioSink && audioSink.audio) ? audioSink.audio.volume : 0.0
    readonly property bool muted: (audioSink && audioSink.audio) ? audioSink.audio.muted : false

    readonly property var audioSource: Pipewire.defaultAudioSource
    readonly property real micVolume: (audioSource && audioSource.audio) ? audioSource.audio.volume : 0.0
    readonly property bool micMuted: (audioSource && audioSource.audio) ? audioSource.audio.muted : false

    // UPower battery binding
    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery ? battery.isLaptopBattery : false
    readonly property int batteryPercent: battery ? Math.round(battery.percentage * 100) : 100
    readonly property bool batteryCharging: battery ? (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged) : false

    // Bluetooth adapter binding
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: btAdapter ? btAdapter.enabled : false

    PwObjectTracker {
        objects: {
            const list = [];
            if (root.audioSink) list.push(root.audioSink);
            if (root.audioSource) list.push(root.audioSource);
            return list;
        }
    }

    function toggleDrawer(name) {
        launcherOpen = false;
        activeDrawer = (activeDrawer === name) ? "" : name;
        if (activeDrawer === "quick" || activeDrawer === "settings") {
            refreshSystemState();
        }
    }

    function openSettings(tab) {
        launcherOpen = false;
        settingsTab = tab || "appearance";
        activeDrawer = "settings";
        refreshSystemState();
        scanWifi();
    }

    function closeAll() {
        activeDrawer = "";
        launcherOpen = false;
    }

    function toggleLauncher() {
        activeDrawer = "";
        launcherOpen = !launcherOpen;
    }

    function showOsd(icon, label, value) {
        osdIcon = icon;
        osdLabel = label;
        osdValue = Math.max(0, Math.min(1, value));
        osdVisible = true;
        osdHideTimer.restart();
    }

    function setVolume(val) {
        if (!audioSink || !audioSink.audio) return;
        const clamped = Math.max(0.0, Math.min(1.0, val));
        audioSink.audio.volume = clamped;
        if (clamped > 0 && audioSink.audio.muted) {
            audioSink.audio.muted = false;
        }
        showOsd(clamped === 0 ? "󰖁" : (clamped < 0.5 ? "󰖀" : "󰕾"), "Volume", clamped);
    }

    function toggleMute() {
        if (!audioSink || !audioSink.audio) return;
        audioSink.audio.muted = !audioSink.audio.muted;
        showOsd(audioSink.audio.muted ? "󰖁" : "󰕾", audioSink.audio.muted ? "Muted" : "Volume", audioSink.audio.muted ? 0 : audioSink.audio.volume);
    }

    function setMicVolume(val) {
        if (!audioSource || !audioSource.audio) return;
        const clamped = Math.max(0.0, Math.min(1.0, val));
        audioSource.audio.volume = clamped;
        if (clamped > 0 && audioSource.audio.muted) {
            audioSource.audio.muted = false;
        }
    }

    function toggleMicMute() {
        if (!audioSource || !audioSource.audio) return;
        audioSource.audio.muted = !audioSource.audio.muted;
    }

    function refreshWeather() {
        weatherProc.running = true;
    }

    function setBrightness(val) {
        if (!hasBrightness) return;
        const clamped = Math.max(0.05, Math.min(1.0, val));
        brightness = clamped;
        const pct = Math.round(clamped * 100);
        brightnessSetProc.command = ["brightnessctl", "set", pct + "%"];
        brightnessSetProc.running = true;
        showOsd("󰃠", "Brightness", clamped);
    }

    function toggleWifi() {
        const next = wifiEnabled ? "off" : "on";
        wifiToggleProc.command = ["nmcli", "radio", "wifi", next];
        wifiToggleProc.running = true;
    }

    function connectWifi(ssid) {
        wifiConnectProc.command = ["nmcli", "device", "wifi", "connect", ssid];
        wifiConnectProc.running = true;
    }

    function scanWifi() {
        wifiScanProc.running = true;
    }

    function toggleBluetooth() {
        if (btAdapter) {
            btAdapter.enabled = !btAdapter.enabled;
        }
    }

    function toggleNightLight() {
        if (nightLightActive) {
            nightLightProc.command = ["pkill", "-x", "hyprsunset"];
            nightLightActive = false;
        } else {
            nightLightProc.command = ["sh", "-c", "nohup hyprsunset -t 4500 >/dev/null 2>&1 &"];
            nightLightActive = true;
        }
        nightLightProc.running = true;
    }

    function runDetached(cmd) {
        detachedProc.command = ["sh", "-c", cmd];
        detachedProc.running = true;
    }

    function copyToClipboard(text) {
        copyProc.command = ["wl-copy", text];
        copyProc.running = true;
        showOsd("󰅍", "Copied", 1.0);
    }

    function startTimer(seconds) {
        timerRemaining = seconds;
        timerRunning = true;
    }

    function toggleTimer() {
        if (timerRemaining <= 0) timerRemaining = 1500;
        timerRunning = !timerRunning;
    }

    function resetTimer() {
        timerRunning = false;
        timerRemaining = 1500;
    }

    function dismissNotification(id) {
        notificationHistory = notificationHistory.filter(n => n.id !== id);
        activeToasts = activeToasts.filter(n => n.id !== id);
    }

    function clearNotifications() {
        notificationHistory = [];
        activeToasts = [];
    }

    function refreshSystemState() {
        netStatusProc.running = true;
        brightnessReadProc.running = true;
        nightLightCheckProc.running = true;
    }

    Component.onCompleted: {
        refreshSystemState();
        refreshWeather();
    }

    Timer {
        interval: 1800000
        running: true
        repeat: true
        onTriggered: root.refreshWeather()
    }

    Timer {
        id: osdHideTimer
        interval: 1800
        onTriggered: root.osdVisible = false
    }

    Timer {
        interval: 1000
        running: root.timerRunning
        repeat: true
        onTriggered: {
            if (root.timerRemaining > 1) {
                root.timerRemaining -= 1;
            } else {
                root.timerRemaining = 0;
                root.timerRunning = false;
                root.runDetached("notify-send 'Focus timer' 'Time is up!'");
            }
        }
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: root.refreshSystemState()
    }

    // Desktop Notification Server
    NotificationServer {
        id: notifServer
        bodySupported: true
        actionsSupported: true
        keepOnReload: false

        onNotification: (n) => {
            const item = {
                id: n.id,
                appName: n.appName || "System",
                summary: n.summary || "",
                body: n.body || "",
                time: Qt.formatTime(new Date(), "HH:mm"),
                ref: n
            };
            root.notificationHistory = [item].concat(root.notificationHistory).slice(0, 30);
            if (!root.doNotDisturb) {
                root.activeToasts = [item].concat(root.activeToasts).slice(0, 4);
                toastExpireTimer.restart();
            }
        }
    }

    Timer {
        id: toastExpireTimer
        interval: root.toastTimeoutMs
        onTriggered: {
            if (root.activeToasts.length > 0) {
                root.activeToasts = root.activeToasts.slice(0, -1);
                if (root.activeToasts.length > 0) restart();
            }
        }
    }

    // External command runners
    Process {
        id: netStatusProc
        command: ["sh", "-c", "wifi=$(nmcli radio wifi 2>/dev/null || echo disabled); active=$(nmcli -t -f TYPE,STATE,CONNECTION device 2>/dev/null | grep ':connected:' | head -n1); printf '%s|%s\n' \"$wifi\" \"$active\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim();
                const parts = line.split("|");
                root.wifiEnabled = (parts[0] === "enabled");
                const active = parts[1] || "";
                if (active.length > 0) {
                    const f = active.split(":");
                    root.networkType = (f[0] === "ethernet") ? "ethernet" : "wifi";
                    root.networkName = f.slice(2).join(":") || "Connected";
                } else {
                    root.networkType = "none";
                    root.networkName = root.wifiEnabled ? "Disconnected" : "Off";
                }
            }
        }
    }

    Process {
        id: wifiScanProc
        command: ["sh", "-c", "nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list 2>/dev/null | head -n 12"]
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {};
                const list = [];
                for (const raw of text.trim().split("\n")) {
                    if (!raw) continue;
                    const parts = raw.split(":");
                    if (parts.length < 4) continue;
                    const ssid = parts.slice(3).join(":").trim();
                    if (!ssid || seen[ssid]) continue;
                    seen[ssid] = true;
                    list.push({
                        inUse: parts[0] === "*",
                        signal: parseInt(parts[1] || "0", 10),
                        secured: (parts[2] || "").length > 0,
                        ssid: ssid
                    });
                }
                root.wifiNetworks = list;
            }
        }
    }

    Process {
        id: wifiToggleProc
        onExited: netStatusProc.running = true
    }

    Process {
        id: wifiConnectProc
        onExited: {
            netStatusProc.running = true;
            wifiScanProc.running = true;
        }
    }

    Process {
        id: brightnessReadProc
        command: ["sh", "-c", "cur=$(brightnessctl g 2>/dev/null) && max=$(brightnessctl m 2>/dev/null) && echo \"$cur $max\" || echo ''"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/);
                if (parts.length === 2 && parseInt(parts[1], 10) > 0) {
                    root.hasBrightness = true;
                    root.brightness = parseInt(parts[0], 10) / parseInt(parts[1], 10);
                } else {
                    root.hasBrightness = false;
                }
            }
        }
    }

    Process { id: brightnessSetProc }
    Process { id: nightLightProc }
    Process { id: detachedProc }
    Process { id: copyProc }

    Process {
        id: nightLightCheckProc
        command: ["pgrep", "-x", "hyprsunset"]
        onExited: (code) => { root.nightLightActive = (code === 0); }
    }

    Process {
        id: weatherProc
        command: ["sh", "-c", "curl -fsS --max-time 4 'https://wttr.in/?format=%t' 2>/dev/null | tr -d '+' || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                const w = text.trim();
                if (w.length > 0 && w.length <= 10 && w.indexOf("Unknown") === -1) {
                    root.weatherText = w;
                }
            }
        }
    }
}
