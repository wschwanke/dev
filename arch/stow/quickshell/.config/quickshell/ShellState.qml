pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.Notifications
import Quickshell.Services.UPower
import Quickshell.Bluetooth
import Quickshell.Networking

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
    readonly property string timerDisplay: formatClock(timerRemaining)

    // Screen recording (bin/xtm-record, which reports back through the shell IPC handler)
    property bool recording: false
    property int recordingSeconds: 0
    readonly property string recordingDisplay: formatClock(recordingSeconds)

    // Network telemetry (refreshed via nmcli)
    property bool wifiEnabled: true
    property string networkType: "none"   // "wifi", "ethernet", "none"
    property string networkName: "Disconnected"
    property int wifiSignal: 0

    // Wi-Fi networks & connecting (native NetworkManager backend; scans while Settings > Network is open)
    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNetworks: {
        if (!wifiDevice) return [];
        return wifiDevice.networks.values
            .filter(n => n.name.length > 0)
            .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
            .slice(0, 12);
    }
    property QtObject wifiTarget: null    // network being connected to
    property bool wifiPasswordNeeded: false
    property string wifiMessage: ""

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

    function formatClock(seconds) {
        const mins = Math.floor(seconds / 60);
        const secs = seconds % 60;
        return (mins < 10 ? "0" : "") + mins + ":" + (secs < 10 ? "0" : "") + secs;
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
        brightnessSetProc.command = ["brightnessctl", "-c", "backlight", "set", pct + "%"];
        brightnessSetProc.running = true;
        showOsd("󰃠", "Brightness", clamped);
    }

    function toggleWifi() {
        const next = wifiEnabled ? "off" : "on";
        wifiToggleProc.command = ["nmcli", "radio", "wifi", next];
        wifiToggleProc.running = true;
    }

    function wifiIsOpen(network) {
        return network.security === WifiSecurityType.Open || network.security === WifiSecurityType.Owe;
    }

    function wifiUsesPassword(network) {
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security);
    }

    function connectWifi(network) {
        cancelWifi();
        if (network.connected) return;
        wifiTarget = network;
        if (network.known || wifiIsOpen(network)) {
            wifiMessage = "Connecting to " + network.name + "...";
            network.connect();
        } else if (wifiUsesPassword(network)) {
            wifiPasswordNeeded = true;
        } else {
            wifiMessage = network.name + " uses enterprise or legacy security. Set it up with nmtui.";
        }
    }

    function submitWifiPassword(password) {
        if (!wifiTarget) return;
        if (password.length < 8 && wifiTarget.security !== WifiSecurityType.Sae) {
            wifiMessage = "Wi-Fi passwords have at least 8 characters.";
            return;
        }
        wifiPasswordNeeded = false;
        wifiMessage = "Connecting to " + wifiTarget.name + "...";
        wifiTarget.connectWithPsk(password);
    }

    function cancelWifi() {
        wifiTarget = null;
        wifiPasswordNeeded = false;
        wifiMessage = "";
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
        // Not a shared Process: that would queue this behind whatever it is still running.
        Quickshell.execDetached(["sh", "-c", cmd]);
    }

    // Runs in its own systemd scope, so the app isn't tied to this shell's service.
    function launch(command) {
        Quickshell.execDetached(["uwsm", "app", "--"].concat(command));
    }

    function startRecording(target, withAudio) {
        Quickshell.execDetached(["xtm-record", target].concat(withAudio ? ["--audio"] : []));
    }

    function stopRecording() {
        Quickshell.execDetached(["xtm-record", "stop"]);
    }

    function setRecording(active) {
        recordingSeconds = 0;
        recording = active;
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

    // Closing a notification tells the sender and, through its closed signal, removes it from both lists.
    function dismissNotification(id) {
        const item = notificationHistory.concat(activeToasts).find(n => n.id === id);
        if (item) item.ref.dismiss();
    }

    function clearNotifications() {
        for (const item of notificationHistory.concat(activeToasts)) {
            dismissNotification(item.id);
        }
    }

    function forgetNotification(id) {
        notificationHistory = notificationHistory.filter(n => n.id !== id);
        activeToasts = activeToasts.filter(n => n.id !== id);
    }

    // Transient notifications are never kept in history, so they end with their toast.
    function retireToasts(items) {
        for (const item of items) {
            if (item.ref.transient) item.ref.expire();
        }
    }

    function refreshSystemState() {
        netStatusProc.running = true;
        brightnessReadProc.running = true;
        nightLightCheckProc.running = true;
    }

    Component.onCompleted: {
        refreshSystemState();
        refreshWeather();
        recordingCheckProc.running = true;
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
        interval: 1000
        running: root.recording
        repeat: true
        onTriggered: root.recordingSeconds += 1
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
            if (n.transient && root.doNotDisturb) return;
            n.tracked = true; // untracked notifications are closed as soon as this handler returns

            // Views read text and actions from ref, so in-place updates from the sender show up.
            const item = { id: n.id, time: Qt.formatTime(new Date(), "HH:mm"), ref: n };
            n.closed.connect(() => root.forgetNotification(item.id));

            if (!n.transient) {
                const history = [item].concat(root.notificationHistory);
                root.notificationHistory = history.slice(0, 30);
                for (const old of history.slice(30)) old.ref.expire();
            }
            if (!root.doNotDisturb) {
                const toasts = [item].concat(root.activeToasts);
                root.activeToasts = toasts.slice(0, 4);
                root.retireToasts(toasts.slice(4));
                toastExpireTimer.restart();
            }
        }
    }

    Timer {
        id: toastExpireTimer
        interval: root.toastTimeoutMs
        onTriggered: {
            if (root.activeToasts.length > 0) {
                const expired = root.activeToasts.slice(-1);
                root.activeToasts = root.activeToasts.slice(0, -1);
                root.retireToasts(expired);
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
        id: wifiToggleProc
        onExited: netStatusProc.running = true
    }

    Binding {
        target: root.wifiDevice
        when: root.wifiDevice !== null
        property: "scannerEnabled"
        value: root.activeDrawer === "settings" && root.settingsTab === "network"
    }

    Connections {
        target: root.wifiTarget

        function onConnectedChanged() {
            if (!root.wifiTarget.connected) return;
            root.cancelWifi();
            netStatusProc.running = true;
        }

        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.NoSecrets && root.wifiUsesPassword(root.wifiTarget)) {
                root.wifiMessage = "Wrong or missing password.";
                root.wifiPasswordNeeded = true;
            } else {
                root.wifiMessage = "Could not connect to " + root.wifiTarget.name + " (" + ConnectionFailReason.toString(reason) + ").";
            }
        }
    }

    Process {
        id: brightnessReadProc
        command: ["sh", "-c", "cur=$(brightnessctl -c backlight g 2>/dev/null) && max=$(brightnessctl -c backlight m 2>/dev/null) && echo \"$cur $max\" || echo ''"]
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
    Process { id: copyProc }

    // A recording outlives a shell restart, so pick it up again.
    Process {
        id: recordingCheckProc
        command: ["sh", "-c", "systemctl --user is-active --quiet xtm-record.service && echo $(($(date +%s) - $(date -d \"$(systemctl --user show -P ActiveEnterTimestamp xtm-record.service)\" +%s)))"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim().length === 0) return;
                root.setRecording(true);
                root.recordingSeconds = parseInt(text, 10);
            }
        }
    }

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
