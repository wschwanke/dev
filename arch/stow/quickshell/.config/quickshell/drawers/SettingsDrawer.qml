import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import ".."
import "../components"

HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "settings"
    alignment: "center"
    drawerWidth: 740
    drawerHeight: 500
    marginTop: 44

    readonly property var accentSwatches: [
        { name: "Green",  color: Theme.green },
        { name: "Aqua",   color: Theme.aqua },
        { name: "Blue",   color: Theme.blue },
        { name: "Yellow", color: Theme.yellow },
        { name: "Orange", color: Theme.orange },
        { name: "Red",    color: Theme.red },
        { name: "Purple", color: Theme.purple }
    ]

    property string kbSummary: "Loading input settings..."
    readonly property bool keyboardTabOpen: root.open && ShellState.settingsTab === "keyboard"
    onKeyboardTabOpenChanged: if (keyboardTabOpen) inputInfoProc.running = true

    Process {
        id: inputInfoProc
        command: [
            "python3", "-c",
            "import json, subprocess\n" +
            "def opt(k):\n" +
            "  return json.loads(subprocess.check_output(['hyprctl', 'getoption', '-j', 'input:' + k], text=True))\n" +
            "layout = opt('kb_layout').get('str', '').strip() or 'us'\n" +
            "kb_opts = opt('kb_options').get('str', '').strip()\n" +
            "rate = opt('repeat_rate').get('int', 0)\n" +
            "delay = opt('repeat_delay').get('int', 0)\n" +
            "nl = opt('numlock_by_default')\n" +
            "numlock = nl['bool'] if 'bool' in nl else bool(nl.get('int', 0))\n" +
            "layout_str = f'{layout} ({kb_opts})' if kb_opts else layout\n" +
            "print(f'Layout: {layout_str}   ·   Repeat: {rate}/s after {delay} ms   ·   NumLock {\"on\" if numlock else \"off\"}')\n"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim();
                if (line.length > 0) root.kbSummary = line;
            }
        }
    }

    readonly property var tabs: [
        { id: "appearance",    icon: "󰏘", label: "Appearance" },
        { id: "network",       icon: "󰤨", label: "Network" },
        { id: "sound",         icon: "󰕾", label: "Sound" },
        { id: "bluetooth",     icon: "󰂯", label: "Bluetooth" },
        { id: "power",         icon: "󰁹", label: "Power" },
        { id: "display",       icon: "󰍹", label: "Display" },
        { id: "notifications", icon: "󰂚", label: "Notifications" },
        { id: "keyboard",      icon: "󰌌", label: "Keyboard" },
        { id: "datetime",      icon: "󰥔", label: "Date & time" }
    ]

    RowLayout {
        anchors.fill: parent
        spacing: Theme.space4

        // --- Left Sidebar Navigation -----------------------------------------
        ColumnLayout {
            Layout.preferredWidth: 168
            Layout.fillWidth: false // nested layouts fill by default, which squeezes out the content
            Layout.fillHeight: true
            spacing: Theme.space1

            Text {
                text: "Settings"
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.bottomMargin: Theme.space3
            }

            Repeater {
                model: root.tabs
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool active: ShellState.settingsTab === modelData.id

                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: Theme.radiusMd
                    color: active ? Theme.accent : (tabMouse.containsMouse ? Theme.surface : "transparent")

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 10

                        Text {
                            text: modelData.icon
                            font.family: Theme.fontMono
                            font.pixelSize: 14
                            color: active ? Theme.accentFg : Theme.fgMuted
                        }
                        Text {
                            text: modelData.label
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.weight: active ? Font.DemiBold : Font.Normal
                            color: active ? Theme.accentFg : Theme.fg
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: tabMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            ShellState.settingsTab = modelData.id;
                            if (modelData.id === "appearance") Theme.refreshPresets();
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }

            Text {
                text: Theme.displayName
                font.family: Theme.fontMono
                font.pixelSize: 11
                color: Theme.fgSubtle
            }
        }

        // Vertical hairline divider
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.border
        }

        // --- Right Content Area ----------------------------------------------
        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: activePane.implicitHeight
            clip: true

            ColumnLayout {
                id: activePane
                width: parent.width
                spacing: Theme.space4

                // === APPEARANCE TAB ==========================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "appearance"
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Appearance"
                        font.family: Theme.fontSans
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.space2

                        Text {
                            text: "Theme preset (~/.config/theme/current.json)"
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            color: Theme.fgMuted
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: Theme.space2

                            Repeater {
                                model: Theme.availablePresets
                                delegate: Rectangle {
                                    required property string modelData
                                    readonly property bool active: Theme.name === modelData

                                    implicitWidth: presetLabel.implicitWidth + 24
                                    implicitHeight: 34
                                    radius: Theme.radiusMd
                                    color: active ? Theme.accent : (prMouse.containsMouse ? Theme.surface : Theme.bgAlt)
                                    border.width: active ? 0 : 1
                                    border.color: Theme.borderControl

                                    Text {
                                        id: presetLabel
                                        anchors.centerIn: parent
                                        text: modelData
                                        font.family: Theme.fontMono
                                        font.pixelSize: 12
                                        font.weight: active ? Font.DemiBold : Font.Normal
                                        color: active ? Theme.accentFg : Theme.fg
                                    }

                                    MouseArea {
                                        id: prMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Theme.applyPreset(modelData)
                                    }
                                }
                            }
                        }
                    }

                    // Live Accent Swatch Picker (updates current.json + runs xtm-theme-apply --reload)
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.space2

                        Text {
                            text: "Accent color (updates Quickshell, Hyprland, Ghostty, GTK, Starship, Yazi)"
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            color: Theme.fgMuted
                        }

                        Row {
                            spacing: 10

                            Repeater {
                                model: root.accentSwatches
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool selected: Qt.colorEqual(Theme.accent, modelData.color)

                                    width: 30
                                    height: 30
                                    radius: 15
                                    color: modelData.color
                                    border.width: selected ? 3 : 1
                                    border.color: selected ? Theme.fg : Theme.border

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Theme.setAccent(modelData.color)
                                    }
                                }
                            }
                        }
                    }

                    // Wallpaper picker shortcut
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 46
                        radius: Theme.radiusMd
                        color: wpBtnMouse.containsMouse ? Theme.surface : Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            Text {
                                text: "Wallpaper"
                                font.family: Theme.fontSans
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: Theme.fg
                                Layout.fillWidth: true
                            }
                            Text {
                                text: Theme.wallpaper ? Theme.wallpaper.split("/").pop() : "Theme default"
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                color: Theme.fgMuted
                            }
                            Text {
                                text: "󰅂"
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                                color: Theme.fgMuted
                            }
                        }

                        MouseArea {
                            id: wpBtnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ShellState.toggleDrawer("wallpaper")
                        }
                    }

                    // Hollow Frame Toggle
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 52
                        radius: Theme.radiusMd
                        color: Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: "Hollow screen frame"
                                    font.family: Theme.fontSans
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    color: Theme.fg
                                }
                                Text {
                                    text: "10px bezel and concave inner corners around viewport"
                                    font.family: Theme.fontSans
                                    font.pixelSize: 11
                                    color: Theme.fgMuted
                                }
                            }

                            Rectangle {
                                Layout.preferredWidth: 44
                                Layout.preferredHeight: 24
                                radius: 12
                                color: Theme.hollowFrame ? Theme.accent : Theme.surfaceHigh

                                Rectangle {
                                    width: 18
                                    height: 18
                                    radius: 9
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: Theme.hollowFrame ? parent.width - width - 3 : 3
                                    color: Theme.hollowFrame ? Theme.accentFg : Theme.fg
                                    Behavior on x { NumberAnimation { duration: Theme.animFast } }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Theme.setHollowFrame(!Theme.hollowFrame)
                                }
                            }
                        }
                    }
                }

                // === NETWORK TAB =============================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "network"
                    Layout.fillWidth: true
                    spacing: Theme.space3

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Network"
                            font.family: Theme.fontSans
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
                            color: Theme.fg
                            Layout.fillWidth: true
                        }
                        BarButton {
                            active: ShellState.wifiEnabled
                            onClicked: ShellState.toggleWifi()
                            Text {
                                text: ShellState.wifiEnabled ? "Wi-Fi On" : "Wi-Fi Off"
                                font.family: Theme.fontSans
                                font.pixelSize: 12
                                color: ShellState.wifiEnabled ? Theme.accent : Theme.fgMuted
                            }
                        }
                    }

                    Text {
                        text: "Active: " + ShellState.networkName + " (" + ShellState.networkType + ")"
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                    }

                    Text {
                        visible: text.length > 0
                        text: ShellState.wifiMessage
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.yellow
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        visible: ShellState.wifiPasswordNeeded && ShellState.wifiTarget !== null
                        Layout.fillWidth: true
                        spacing: Theme.space2

                        onVisibleChanged: {
                            wifiPassword.text = "";
                            if (visible) wifiPassword.forceActiveFocus();
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 36
                            radius: Theme.radiusMd
                            color: Theme.bgAlt
                            border.width: 1
                            border.color: wifiPassword.activeFocus ? Theme.accent : Theme.border

                            TextInput {
                                id: wifiPassword
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.fg
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                                echoMode: TextInput.Password
                                clip: true
                                Keys.onReturnPressed: ShellState.submitWifiPassword(text)
                                Keys.onEnterPressed: ShellState.submitWifiPassword(text)
                                Keys.onEscapePressed: ShellState.cancelWifi()

                                Text {
                                    visible: wifiPassword.text.length === 0
                                    text: "Password for " + (ShellState.wifiTarget?.name ?? "")
                                    color: Theme.fgSubtle
                                    font.family: Theme.fontSans
                                    font.pixelSize: 13
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                        BarButton {
                            active: true
                            onClicked: ShellState.submitWifiPassword(wifiPassword.text)
                            Text { text: "Connect"; font.family: Theme.fontSans; font.pixelSize: 12; color: Theme.accent }
                        }
                        BarButton {
                            onClicked: ShellState.cancelWifi()
                            Text { text: "Cancel"; font.family: Theme.fontSans; font.pixelSize: 12; color: Theme.fgMuted }
                        }
                    }

                    Repeater {
                        model: ShellState.wifiNetworks
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 38
                            radius: Theme.radiusMd
                            color: modelData.connected ? Theme.surface : (wfMouse.containsMouse ? Theme.bgAlt : "transparent")
                            border.width: modelData.connected ? 1 : 0
                            border.color: Theme.accent

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Text {
                                    text: ShellState.wifiIsOpen(modelData) ? "󰤨" : "󰤪"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: modelData.connected ? Theme.accent : Theme.fgMuted
                                }
                                Text {
                                    text: modelData.name
                                    font.family: Theme.fontSans
                                    font.pixelSize: 13
                                    font.weight: modelData.connected ? Font.DemiBold : Font.Normal
                                    color: Theme.fg
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: Math.round(modelData.signalStrength * 100) + "%"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 11
                                    color: Theme.fgMuted
                                }
                            }

                            MouseArea {
                                id: wfMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: ShellState.connectWifi(modelData)
                            }
                        }
                    }
                }

                // === SOUND TAB ===============================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "sound"
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Sound"
                        font.family: Theme.fontSans
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }

                    HollowSlider {
                        label: ShellState.muted ? "Muted" : "Output"
                        value: ShellState.volume
                        muted: ShellState.muted
                        onMoved: (v) => ShellState.setVolume(v)
                        onLabelClicked: ShellState.toggleMute()
                    }

                    HollowSlider {
                        visible: ShellState.audioSource !== null
                        label: ShellState.micMuted ? "Mic muted" : "Input"
                        value: ShellState.micVolume
                        muted: ShellState.micMuted
                        onMoved: (v) => ShellState.setMicVolume(v)
                        onLabelClicked: ShellState.toggleMicMute()
                    }

                    Text {
                        text: "Output devices"
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                    }

                    Repeater {
                        model: Pipewire.nodes
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isSink: modelData && modelData.isSink && !modelData.isStream
                            readonly property bool isDefault: isSink && Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.id === modelData.id
                            visible: isSink

                            Layout.fillWidth: true
                            implicitHeight: 38
                            radius: Theme.radiusMd
                            color: isDefault ? Theme.surface : (skMouse.containsMouse ? Theme.bgAlt : "transparent")
                            border.width: isDefault ? 1 : 0
                            border.color: Theme.accent

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                Text {
                                    text: isDefault ? "󰕾" : "󰓃"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: isDefault ? Theme.accent : Theme.fgMuted
                                }
                                Text {
                                    text: modelData ? (modelData.description || modelData.name) : ""
                                    font.family: Theme.fontSans
                                    font.pixelSize: 13
                                    color: Theme.fg
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            MouseArea {
                                id: skMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Pipewire.preferredDefaultAudioSink = modelData
                            }
                        }
                    }
                }

                // === BLUETOOTH TAB ===========================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "bluetooth"
                    Layout.fillWidth: true
                    spacing: Theme.space3

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "Bluetooth"
                            font.family: Theme.fontSans
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
                            color: Theme.fg
                            Layout.fillWidth: true
                        }
                        BarButton {
                            active: ShellState.btEnabled
                            onClicked: ShellState.toggleBluetooth()
                            Text {
                                text: ShellState.btEnabled ? "On" : "Off"
                                font.family: Theme.fontSans
                                font.pixelSize: 12
                                color: ShellState.btEnabled ? Theme.accent : Theme.fgMuted
                            }
                        }
                    }

                    Text {
                        visible: !ShellState.btAdapter
                        text: "No Bluetooth adapter detected"
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        color: Theme.fgSubtle
                    }

                    Repeater {
                        model: Bluetooth.devices
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 40
                            radius: Theme.radiusMd
                            color: modelData.connected ? Theme.surface : (btMouse.containsMouse ? Theme.bgAlt : "transparent")
                            border.width: modelData.connected ? 1 : 0
                            border.color: Theme.accent

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Text {
                                    text: modelData.connected ? "󰂱" : "󰂯"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                    color: modelData.connected ? Theme.accent : Theme.fgMuted
                                }
                                Text {
                                    text: modelData.name || modelData.address
                                    font.family: Theme.fontSans
                                    font.pixelSize: 13
                                    color: Theme.fg
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: modelData.connected ? "Connected" : (modelData.paired ? "Paired" : "Available")
                                    font.family: Theme.fontSans
                                    font.pixelSize: 11
                                    color: modelData.connected ? Theme.accent : Theme.fgMuted
                                }
                            }

                            MouseArea {
                                id: btMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.connected) modelData.disconnect();
                                    else modelData.connect();
                                }
                            }
                        }
                    }
                }

                // === POWER TAB ===============================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "power"
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Power"
                        font.family: Theme.fontSans
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }

                    Rectangle {
                        visible: ShellState.hasBattery
                        Layout.fillWidth: true
                        implicitHeight: 56
                        radius: Theme.radiusMd
                        color: Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            Text {
                                text: ShellState.batteryCharging ? "Charging" : "On battery"
                                font.family: Theme.fontSans
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: Theme.fg
                                Layout.fillWidth: true
                            }
                            Text {
                                text: ShellState.batteryPercent + "%"
                                font.family: Theme.fontMono
                                font.pixelSize: 16
                                font.weight: Font.DemiBold
                                color: Theme.accent
                            }
                        }
                    }

                    Text {
                        text: "Power profile"
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.space2

                        Repeater {
                            model: [
                                { label: "Power saver", desc: "Reduce power usage", profile: PowerProfile.PowerSaver },
                                { label: "Balanced", desc: "Standard performance and power usage", profile: PowerProfile.Balanced },
                                { label: "Performance", desc: "High CPU/GPU boost", profile: PowerProfile.Performance }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool selected: PowerProfiles.profile === modelData.profile
                                visible: modelData.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile

                                Layout.fillWidth: true
                                implicitHeight: 48
                                radius: Theme.radiusMd
                                color: selected ? Theme.accent : (pmMouse.containsMouse ? Theme.surface : Theme.bgAlt)
                                border.width: selected ? 0 : 1
                                border.color: Theme.border

                                ColumnLayout {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.leftMargin: 12
                                    spacing: 1
                                    Text {
                                        text: modelData.label
                                        font.family: Theme.fontSans
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        color: selected ? Theme.accentFg : Theme.fg
                                    }
                                    Text {
                                        text: modelData.desc
                                        font.family: Theme.fontSans
                                        font.pixelSize: 11
                                        color: selected ? Theme.accentFg : Theme.fgMuted
                                        opacity: selected ? 0.85 : 1.0
                                    }
                                }

                                MouseArea {
                                    id: pmMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: PowerProfiles.profile = modelData.profile
                                }
                            }
                        }
                    }
                }

                // === DISPLAY TAB =============================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "display"
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Display"
                        font.family: Theme.fontSans
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }

                    HollowSlider {
                        visible: ShellState.hasBrightness
                        label: "Brightness"
                        value: ShellState.brightness
                        onMoved: (v) => ShellState.setBrightness(v)
                    }

                    QuickTile {
                        icon: "󰖔"
                        title: "Night light (hyprsunset)"
                        subtitle: ShellState.nightLightActive ? "Warm 4500K active" : "Off"
                        active: ShellState.nightLightActive
                        onClicked: ShellState.toggleNightLight()
                    }

                    Text {
                        text: "Connected monitors"
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                    }

                    Repeater {
                        model: Hyprland.monitors
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 46
                            radius: Theme.radiusMd
                            color: Theme.bgAlt
                            border.width: 1
                            border.color: modelData.focused ? Theme.accent : Theme.border

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                Text {
                                    text: modelData.name
                                    font.family: Theme.fontMono
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    color: Theme.fg
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: modelData.width + "x" + modelData.height + "  @" + modelData.scale.toFixed(2) + "x"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                    color: Theme.fgMuted
                                }
                            }
                        }
                    }
                }

                // === NOTIFICATIONS TAB =======================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "notifications"
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Notifications"
                        font.family: Theme.fontSans
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }

                    QuickTile {
                        icon: ShellState.doNotDisturb ? "󰂛" : "󰂚"
                        title: "Do not disturb"
                        subtitle: ShellState.doNotDisturb ? "Silencing toast pop-ups" : "Showing toast pop-ups"
                        active: ShellState.doNotDisturb
                        onClicked: ShellState.doNotDisturb = !ShellState.doNotDisturb
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.space2
                        Text {
                            text: "Pop-up duration"
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            color: Theme.fgMuted
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.space2
                            Repeater {
                                model: [
                                    { label: "3 seconds", ms: 3000 },
                                    { label: "5 seconds", ms: 5000 },
                                    { label: "8 seconds", ms: 8000 }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool selected: ShellState.toastTimeoutMs === modelData.ms
                                    Layout.fillWidth: true
                                    implicitHeight: 32
                                    radius: Theme.radiusMd
                                    color: selected ? Theme.accent : (toMouse.containsMouse ? Theme.surface : Theme.bgAlt)
                                    border.width: selected ? 0 : 1
                                    border.color: Theme.border
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.label
                                        font.family: Theme.fontSans
                                        font.pixelSize: 12
                                        font.weight: selected ? Font.DemiBold : Font.Normal
                                        color: selected ? Theme.accentFg : Theme.fg
                                    }
                                    MouseArea {
                                        id: toMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: ShellState.toastTimeoutMs = modelData.ms
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 48
                        radius: Theme.radiusMd
                        color: Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            Text {
                                text: "History (" + ShellState.unreadCount + " items)"
                                font.family: Theme.fontSans
                                font.pixelSize: 13
                                color: Theme.fg
                                Layout.fillWidth: true
                            }
                            BarButton {
                                visible: ShellState.unreadCount > 0
                                onClicked: ShellState.clearNotifications()
                                Text { text: "Clear history"; font.family: Theme.fontSans; font.pixelSize: 12; color: Theme.red }
                            }
                        }
                    }
                }

                // === KEYBOARD TAB ============================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "keyboard"
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Keyboard"
                        font.family: Theme.fontSans
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 74
                        radius: Theme.radiusMd
                        color: Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 4
                            Text { text: "Hyprland input profile (~/.config/hypr/input.lua)"; font.family: Theme.fontSans; font.pixelSize: 13; font.weight: Font.DemiBold; color: Theme.fg }
                            Text { text: root.kbSummary; font.family: Theme.fontMono; font.pixelSize: 11; color: Theme.fgMuted; wrapMode: Text.Wrap; Layout.fillWidth: true }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 44
                        radius: Theme.radiusMd
                        color: scBtnMouse.containsMouse ? Theme.surface : Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            Text { text: "Open keyboard shortcut sheet (Super + /)"; font.family: Theme.fontSans; font.pixelSize: 13; color: Theme.fg; Layout.fillWidth: true }
                            Text { text: "󰅂"; font.family: Theme.fontMono; font.pixelSize: 14; color: Theme.fgMuted }
                        }
                        MouseArea {
                            id: scBtnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ShellState.toggleDrawer("shortcuts")
                        }
                    }
                }

                // === DATE & TIME TAB =========================================
                ColumnLayout {
                    visible: ShellState.settingsTab === "datetime"
                    Layout.fillWidth: true
                    spacing: Theme.space4

                    Text {
                        text: "Date & time"
                        font.family: Theme.fontSans
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                        color: Theme.fg
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: Theme.space2
                        rowSpacing: Theme.space2

                        QuickTile {
                            icon: "󰥔"
                            title: "24-hour clock"
                            subtitle: ShellState.clock24h ? "14:32" : "2:32 PM"
                            active: ShellState.clock24h
                            onClicked: ShellState.clock24h = !ShellState.clock24h
                        }

                        QuickTile {
                            icon: "󱎫"
                            title: "Show seconds"
                            subtitle: ShellState.clockShowSeconds ? "On" : "Off"
                            active: ShellState.clockShowSeconds
                            onClicked: ShellState.clockShowSeconds = !ShellState.clockShowSeconds
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 48
                        radius: Theme.radiusMd
                        color: Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            Text {
                                text: ShellState.weatherText ? ("Weather: " + ShellState.weatherText) : "Weather: unavailable (offline)"
                                font.family: Theme.fontSans
                                font.pixelSize: 13
                                color: Theme.fg
                                Layout.fillWidth: true
                            }
                            BarButton {
                                onClicked: ShellState.refreshWeather()
                                Text { text: "󰑐 Refresh"; font.family: Theme.fontMono; font.pixelSize: 11; color: Theme.accent }
                            }
                        }
                    }
                }
            }
        }
    }
}
