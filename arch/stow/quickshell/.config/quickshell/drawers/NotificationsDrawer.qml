import QtQuick
import QtQuick.Layouts
import ".."
import "../components"

// Hollow Notification Center drawer.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "notifications"
    alignment: "right"
    drawerWidth: Theme.panelWidth
    drawerHeight: Math.min(520, Math.max(180, notifCol.implicitHeight + Theme.space4 * 2))

    ColumnLayout {
        id: notifCol
        anchors.fill: parent
        spacing: Theme.space3

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: "Notifications"
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.fillWidth: true
            }

            BarButton {
                active: ShellState.doNotDisturb
                onClicked: ShellState.doNotDisturb = !ShellState.doNotDisturb
                Text {
                    text: ShellState.doNotDisturb ? "DND On" : "DND"
                    font.family: Theme.fontSans
                    font.pixelSize: 11
                    color: ShellState.doNotDisturb ? Theme.accent : Theme.fgMuted
                }
            }

            BarButton {
                visible: ShellState.notificationHistory.length > 0
                onClicked: ShellState.clearNotifications()
                Text {
                    text: "Clear"
                    font.family: Theme.fontSans
                    font.pixelSize: 12
                    color: Theme.red
                }
            }
        }

        // Empty state
        Item {
            visible: ShellState.notificationHistory.length === 0
            Layout.fillWidth: true
            Layout.preferredHeight: 96

            Text {
                anchors.centerIn: parent
                text: ShellState.doNotDisturb ? "Do not disturb is enabled" : "No notifications"
                font.family: Theme.fontSans
                font.pixelSize: 13
                color: Theme.fgSubtle
            }
        }

        // Notification list
        ListView {
            visible: ShellState.notificationHistory.length > 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: Math.min(400, contentHeight)
            clip: true
            spacing: Theme.space2
            model: ShellState.notificationHistory

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                implicitHeight: itemCol.implicitHeight + 20
                radius: Theme.radiusMd
                color: Theme.bgAlt
                border.width: 1
                border.color: Theme.border

                ColumnLayout {
                    id: itemCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 10
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: modelData.ref?.appName || "System"
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: Theme.accent
                            Layout.fillWidth: true
                        }
                        Text {
                            text: modelData.time
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            color: Theme.fgSubtle
                        }
                        Text {
                            text: "󰅖"
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            color: Theme.fgMuted
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: ShellState.dismissNotification(modelData.id)
                            }
                        }
                    }

                    Text {
                        visible: text.length > 0
                        text: modelData.ref?.summary ?? ""
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.fg
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }

                    Text {
                        visible: text.length > 0
                        text: modelData.ref?.body ?? ""
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    NotificationActions {
                        notification: modelData.ref
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
