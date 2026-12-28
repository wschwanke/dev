import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Services.Mpris
import Quickshell.Widgets
import "components"

// 32px Hollow top bar matching the Everforest Hollow design:
// Left: Workspaces 1..10 (20px accent circle on focused, bold occupied, muted empty)
// Center: Date & bold clock (+ subtle media indicator) -> Calendar/Media drawer
// Right: Collapsible SystemTray chevron + status icons (Network, Volume, Battery, Bell, Settings, Power)
PanelWindow {
    id: bar

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "hollow-topbar"
    exclusionMode: ExclusionMode.Auto

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Theme.barHeight
    color: Theme.bgDim

    // Helper: check workspace state on Hyprland
    function workspaceObj(id) {
        const list = Hyprland.workspaces.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === id) return list[i];
        }
        return null;
    }

    function isFocusedWorkspace(id) {
        return Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === id;
    }

    function isOccupiedWorkspace(id) {
        return workspaceObj(id) !== null;
    }

    // Active MPRIS player if any
    readonly property var activePlayer: {
        const players = Mpris.players.values;
        for (let i = 0; i < players.length; i++) {
            if (players[i].isPlaying) return players[i];
        }
        return players.length > 0 ? players[0] : null;
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Theme.frameWidth
        anchors.rightMargin: Theme.frameWidth

        // --- LEFT: Workspaces 1..10 ------------------------------------------
        Row {
            id: workspacesRow
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Repeater {
                model: 10
                delegate: Item {
                    required property int index
                    readonly property int wsId: index + 1
                    readonly property bool focused: bar.isFocusedWorkspace(wsId)
                    readonly property bool occupied: bar.isOccupiedWorkspace(wsId)

                    width: 24
                    height: 24

                    Rectangle {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        radius: 10
                        color: focused ? Theme.accent : (wsMouse.containsMouse ? Theme.bgAlt : "transparent")
                        scale: focused ? 1.0 : (wsMouse.containsMouse ? 0.95 : 0.9)

                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }

                        Text {
                            anchors.centerIn: parent
                            text: wsId
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            font.weight: (focused || occupied) ? Font.DemiBold : Font.Normal
                            color: focused ? Theme.accentFg : (occupied ? Theme.fg : Theme.fgMuted)
                        }
                    }

                    MouseArea {
                        id: wsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + wsId + " })")
                        onWheel: (w) => {
                            Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + (w.angleDelta.y > 0 ? "e-1" : "e+1") + "\" })");
                        }
                    }
                }
            }
        }

        // --- CENTER: Clock, Date & Media trigger -----------------------------
        Row {
            anchors.centerIn: parent
            spacing: 6

            // Screen recording badge (click to stop)
            BarButton {
                visible: ShellState.recording
                onClicked: ShellState.stopRecording()

                Row {
                    spacing: 5
                    Text {
                        text: "󰑊"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: Theme.red
                    }
                    Text {
                        text: ShellState.recordingDisplay
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: Theme.red
                    }
                }
            }

            // Active Focus Timer badge (Board 09: shows in bar while running)
            BarButton {
                visible: ShellState.timerRunning
                active: ShellState.activeDrawer === "tools"
                onClicked: ShellState.toggleDrawer("tools")

                Row {
                    spacing: 5
                    Text {
                        text: "󱎫"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: Theme.accent
                    }
                    Text {
                        text: ShellState.timerDisplay
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        color: Theme.accent
                    }
                }
            }

            // Optional playing indicator pill
            BarButton {
                visible: bar.activePlayer !== null && bar.activePlayer.isPlaying
                active: ShellState.activeDrawer === "calendar"
                onClicked: ShellState.toggleDrawer("calendar")

                Row {
                    spacing: 5
                    Text {
                        text: "󰎈"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: Theme.accent
                    }
                    Text {
                        text: bar.activePlayer ? (bar.activePlayer.trackTitle || bar.activePlayer.identity) : ""
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                        maximumLineCount: 1
                        elide: Text.ElideRight
                        width: Math.min(implicitWidth, 140)
                    }
                }
            }

            BarButton {
                active: ShellState.activeDrawer === "calendar"
                onClicked: ShellState.toggleDrawer("calendar")

                Row {
                    id: clockRow
                    spacing: 8
                    property date now: new Date()

                    Timer {
                        interval: ShellState.clockShowSeconds ? 1000 : 5000
                        running: true
                        repeat: true
                        onTriggered: clockRow.now = new Date()
                    }

                    Text {
                        text: Qt.formatDate(clockRow.now, "ddd d MMM")
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        color: Theme.fgMuted
                    }
                    Text {
                        text: {
                            if (ShellState.clock24h) {
                                return Qt.formatTime(clockRow.now, ShellState.clockShowSeconds ? "HH:mm:ss" : "HH:mm");
                            }
                            return Qt.formatTime(clockRow.now, ShellState.clockShowSeconds ? "h:mm:ss ap" : "h:mm ap");
                        }
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }
                }
            }

            // Subtle weather indicator (hidden automatically when offline)
            BarButton {
                visible: ShellState.weatherText.length > 0
                onClicked: ShellState.openSettings("datetime")

                Row {
                    spacing: 4
                    Text {
                        text: "󰖕"
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        color: Theme.yellow
                    }
                    Text {
                        text: ShellState.weatherText
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        color: Theme.fgMuted
                    }
                }
            }
        }

        // --- RIGHT: Collapsible System Tray + Status Controls ----------------
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            // Tray collapse/expand chevron (only shown if tray items exist)
            BarButton {
                visible: SystemTray.items.values.length > 0
                onClicked: ShellState.trayExpanded = !ShellState.trayExpanded

                Text {
                    text: ShellState.trayExpanded ? "󰅂" : "󰅁"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: Theme.fgMuted
                }
            }

            // Animated collapsible tray strip
            Item {
                id: trayClip
                height: 24
                clip: true
                width: ShellState.trayExpanded ? trayRow.implicitWidth : 0
                visible: width > 0

                Behavior on width {
                    NumberAnimation { duration: Theme.animMedium; easing.type: Easing.OutCubic }
                }

                Row {
                    id: trayRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Repeater {
                        model: SystemTray.items
                        delegate: BarButton {
                            required property var modelData
                            onClicked: modelData.activate()
                            onRightClicked: modelData.secondaryActivate()

                            IconImage {
                                width: 15
                                height: 15
                                source: modelData.icon
                            }
                        }
                    }
                }
            }

            // Launcher icon
            BarButton {
                active: ShellState.launcherOpen
                onClicked: ShellState.toggleLauncher()
                Text {
                    text: "󰍉"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: ShellState.launcherOpen ? Theme.accent : Theme.fgMuted
                }
            }

            // Tools (Focus timer & To-do)
            BarButton {
                active: ShellState.activeDrawer === "tools"
                onClicked: ShellState.toggleDrawer("tools")
                Text {
                    text: "󱎫"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: (ShellState.activeDrawer === "tools" || ShellState.timerRunning) ? Theme.accent : Theme.fgMuted
                }
            }

            // System monitor
            BarButton {
                active: ShellState.activeDrawer === "system"
                onClicked: ShellState.toggleDrawer("system")
                Text {
                    text: "󰍛"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: ShellState.activeDrawer === "system" ? Theme.accent : Theme.fgMuted
                }
            }

            // Network indicator
            BarButton {
                active: ShellState.activeDrawer === "quick"
                onClicked: ShellState.toggleDrawer("quick")
                onRightClicked: ShellState.openSettings("network")

                Text {
                    text: {
                        if (ShellState.networkType === "ethernet") return "󰈀";
                        if (ShellState.networkType === "wifi") return "󰤨";
                        return ShellState.wifiEnabled ? "󰤯" : "󰤭";
                    }
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: ShellState.networkType === "none" ? Theme.fgSubtle : Theme.fg
                }
            }

            // Volume indicator (scroll adjusts volume + triggers OSD)
            BarButton {
                active: ShellState.activeDrawer === "quick"
                onClicked: ShellState.toggleDrawer("quick")
                onRightClicked: ShellState.toggleMute()
                onScrolled: (dy) => ShellState.setVolume(ShellState.volume + (dy > 0 ? 0.05 : -0.05))

                Text {
                    text: {
                        if (ShellState.muted || ShellState.volume <= 0.001) return "󰖁";
                        if (ShellState.volume < 0.45) return "󰖀";
                        return "󰕾";
                    }
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: ShellState.muted ? Theme.fgSubtle : Theme.fg
                }
            }

            // Battery indicator (laptops only)
            BarButton {
                visible: ShellState.hasBattery
                active: ShellState.activeDrawer === "quick"
                onClicked: ShellState.toggleDrawer("quick")
                onRightClicked: ShellState.openSettings("power")

                Row {
                    spacing: 4
                    Text {
                        text: {
                            if (ShellState.batteryCharging) return "󰂄";
                            const p = ShellState.batteryPercent;
                            if (p >= 85) return "󰁹";
                            if (p >= 60) return "󰂀";
                            if (p >= 35) return "󰁾";
                            if (p >= 15) return "󰁻";
                            return "󰂃";
                        }
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                        color: {
                            if (ShellState.batteryCharging) return Theme.green;
                            if (ShellState.batteryPercent <= 15) return Theme.red;
                            if (ShellState.batteryPercent <= 30) return Theme.yellow;
                            return Theme.fg;
                        }
                    }
                    Text {
                        text: ShellState.batteryPercent + "%"
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        color: Theme.fgMuted
                    }
                }
            }

            // Notifications bell (with unread badge dot)
            BarButton {
                active: ShellState.activeDrawer === "notifications"
                onClicked: ShellState.toggleDrawer("notifications")

                Item {
                    implicitWidth: 16
                    implicitHeight: 16
                    Text {
                        anchors.centerIn: parent
                        text: ShellState.doNotDisturb ? "󰂛" : "󰂚"
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                        color: ShellState.doNotDisturb ? Theme.fgSubtle : Theme.fg
                    }
                    Rectangle {
                        visible: ShellState.unreadCount > 0 && !ShellState.doNotDisturb
                        width: 6
                        height: 6
                        radius: 3
                        color: Theme.accent
                        anchors.top: parent.top
                        anchors.right: parent.right
                    }
                }
            }

            // Settings button
            BarButton {
                active: ShellState.activeDrawer === "settings"
                onClicked: ShellState.openSettings("appearance")

                Text {
                    text: "󰒓"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: ShellState.activeDrawer === "settings" ? Theme.accent : Theme.fgMuted
                }
            }

            // Power / Session button
            BarButton {
                active: ShellState.activeDrawer === "session"
                onClicked: ShellState.toggleDrawer("session")

                Text {
                    text: "󰐥"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: ShellState.activeDrawer === "session" ? Theme.red : Theme.fgMuted
                }
            }
        }
    }
}
