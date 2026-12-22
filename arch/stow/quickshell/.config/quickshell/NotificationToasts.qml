import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Top-right floating notification toast stack.
PanelWindow {
    id: root

    visible: ShellState.activeToasts.length > 0 && ShellState.activeDrawer !== "notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hollow-toasts"
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        right: true
    }

    margins {
        top: Theme.barHeight + 12
        right: Theme.frameWidth + 12
    }

    implicitWidth: Theme.panelWidth
    implicitHeight: toastCol.implicitHeight
    color: "transparent"

    ColumnLayout {
        id: toastCol
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.space2

        Repeater {
            model: ShellState.activeToasts
            delegate: Rectangle {
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: innerCol.implicitHeight + 22
                radius: Theme.radiusMd
                color: Theme.bg
                border.width: 1
                border.color: Theme.border

                ColumnLayout {
                    id: innerCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 12
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: modelData.appName
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: Theme.accent
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "󰅖"
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            color: Theme.fgMuted
                        }
                    }

                    Text {
                        visible: modelData.summary.length > 0
                        text: modelData.summary
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.fg
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }

                    Text {
                        visible: modelData.body.length > 0
                        text: modelData.body
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ShellState.dismissNotification(modelData.id)
                }
            }
        }
    }
}
