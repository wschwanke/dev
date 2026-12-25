import QtQuick
import QtQuick.Layouts
import ".."
import "../components"

// Compact Hollow session & power menu drawer.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "session"
    alignment: "right"
    drawerWidth: 230
    drawerHeight: sessCol.implicitHeight + Theme.space4 * 2

    ColumnLayout {
        id: sessCol
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.space2

        Text {
            text: "Session"
            font.family: Theme.fontSans
            font.pixelSize: 16
            font.weight: Font.DemiBold
            color: Theme.fg
            Layout.bottomMargin: 4
        }

        Repeater {
            model: [
                { icon: "󰌾", label: "Lock", cmd: "pidof hyprlock || hyprlock", danger: false },
                { icon: "󰤄", label: "Suspend", cmd: "systemctl suspend", danger: false },
                { icon: "󰍃", label: "Log out", cmd: "uwsm stop || hyprctl dispatch 'hl.dsp.exit()'", danger: false },
                { icon: "󰜉", label: "Reboot", cmd: "systemctl reboot", danger: true },
                { icon: "󰐥", label: "Shut down", cmd: "systemctl poweroff", danger: true }
            ]
            delegate: Rectangle {
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: 34
                radius: Theme.radiusMd
                color: rowMouse.containsMouse ? (modelData.danger ? Theme.red : Theme.surface) : Theme.bgAlt

                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Text {
                        text: modelData.icon
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                        color: (rowMouse.containsMouse && modelData.danger) ? Theme.accentFg : (modelData.danger ? Theme.red : Theme.fg)
                    }
                    Text {
                        text: modelData.label
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: (rowMouse.containsMouse && modelData.danger) ? Theme.accentFg : Theme.fg
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        ShellState.closeAll();
                        ShellState.runDetached(modelData.cmd);
                    }
                }
            }
        }
    }
}
