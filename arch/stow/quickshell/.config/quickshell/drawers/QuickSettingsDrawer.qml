import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import ".."
import "../components"

// Hollow Quick Settings drawer:
// 2x2 toggle tiles (Wi-Fi, Bluetooth, Night Light, DND), Volume & Brightness sliders,
// and Power Profile selector.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "quick"
    alignment: "right"
    drawerWidth: Theme.panelWidth
    drawerHeight: contentCol.implicitHeight + Theme.space4 * 2

    ColumnLayout {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.space4

        // Header
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Quick settings"
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.fillWidth: true
            }
            BarButton {
                onClicked: ShellState.openSettings("appearance")
                Text {
                    text: "󰒓"
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                    color: Theme.fgMuted
                }
            }
        }

        // 2x2 Toggle Grid
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Theme.space2
            rowSpacing: Theme.space2

            QuickTile {
                icon: ShellState.networkType === "ethernet" ? "󰈀" : (ShellState.wifiEnabled ? "󰤨" : "󰤭")
                title: ShellState.networkType === "ethernet" ? "Ethernet" : "Wi-Fi"
                subtitle: ShellState.networkName
                active: ShellState.wifiEnabled || ShellState.networkType === "ethernet"
                onClicked: ShellState.toggleWifi()
                onRightClicked: ShellState.openSettings("network")
            }

            QuickTile {
                icon: ShellState.btEnabled ? "󰂯" : "󰂲"
                title: "Bluetooth"
                subtitle: ShellState.btEnabled ? "On" : "Off"
                active: ShellState.btEnabled
                onClicked: ShellState.toggleBluetooth()
                onRightClicked: ShellState.openSettings("bluetooth")
            }

            QuickTile {
                icon: "󰖔"
                title: "Night light"
                subtitle: ShellState.nightLightActive ? "4500K" : "Off"
                active: ShellState.nightLightActive
                onClicked: ShellState.toggleNightLight()
                onRightClicked: ShellState.openSettings("display")
            }

            QuickTile {
                icon: ShellState.doNotDisturb ? "󰂛" : "󰂚"
                title: "Do not disturb"
                subtitle: ShellState.doNotDisturb ? "On" : "Off"
                active: ShellState.doNotDisturb
                onClicked: ShellState.doNotDisturb = !ShellState.doNotDisturb
            }
        }

        // Sliders
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.space3

            HollowSlider {
                label: ShellState.muted ? "Muted" : "Volume"
                value: ShellState.volume
                muted: ShellState.muted
                onMoved: (v) => ShellState.setVolume(v)
                onLabelClicked: ShellState.toggleMute()
            }

            HollowSlider {
                visible: ShellState.hasBrightness
                label: "Brightness"
                value: ShellState.brightness
                onMoved: (v) => ShellState.setBrightness(v)
            }
        }

        // Divider
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Theme.border
        }

        // Power Profile selector
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.space2

            Repeater {
                model: [
                    { label: "Saver", profile: PowerProfile.PowerSaver },
                    { label: "Balanced", profile: PowerProfile.Balanced },
                    { label: "Performance", profile: PowerProfile.Performance }
                ]
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool selected: PowerProfiles.profile === modelData.profile
                    visible: modelData.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile

                    Layout.fillWidth: true
                    implicitHeight: 28
                    radius: Theme.radiusSm
                    color: selected ? Theme.accent : (ppMouse.containsMouse ? Theme.surface : Theme.bgAlt)
                    border.width: selected ? 0 : 1
                    border.color: Theme.border

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: selected ? Font.DemiBold : Font.Normal
                        color: selected ? Theme.accentFg : Theme.fgMuted
                    }

                    MouseArea {
                        id: ppMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PowerProfiles.profile = modelData.profile
                    }
                }
            }
        }
    }
}
