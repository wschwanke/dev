import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "components"

PanelWindow {
    id: root

    screen: ShellState.activeScreen
    visible: ShellState.activeToasts.count > 0 && ShellState.activeDrawer !== "notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hollow-toasts"
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        right: true
    }

    margins {
        top: Theme.barHeight + 12
        right: (Theme.hollowFrame ? Theme.frameWidth : 0) + 12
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
                id: toastCard
                required property int notifId
                readonly property var notif: ShellState.toastObjects[notifId] ?? null
                Layout.fillWidth: true
                implicitHeight: innerCol.implicitHeight + 24
                radius: Theme.radiusMd
                color: Theme.bg
                border.width: 1
                border.color: Theme.border
                clip: true

                transform: Translate {
                    id: toastSlide
                    x: 28
                    Component.onCompleted: x = 0
                    Behavior on x {
                        NumberAnimation { duration: Theme.animMedium; easing.type: Easing.OutCubic }
                    }
                }

                Timer {
                    interval: ShellState.toastTimeoutMs
                    running: true
                    onTriggered: ShellState.expireToast(toastCard.notifId)
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const action = Array.from(toastCard.notif?.actions ?? []).find(a => a.identifier === "default");
                        if (action) {
                            action.invoke();
                            ShellState.expireToast(toastCard.notifId);
                        } else {
                            ShellState.dismissNotification(toastCard.notifId);
                        }
                    }
                }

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
                            text: toastCard.notif?.appName || "System"
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            color: Theme.accent
                            Layout.fillWidth: true
                        }
                        Item {
                            implicitWidth: 20
                            implicitHeight: 20
                            Text {
                                anchors.centerIn: parent
                                text: "󰅖"
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                color: closeToastMouse.containsMouse ? Theme.fg : Theme.fgMuted
                            }
                            MouseArea {
                                id: closeToastMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: ShellState.dismissNotification(toastCard.notifId)
                            }
                        }
                    }

                    Text {
                        visible: text.length > 0
                        text: toastCard.notif?.summary ?? ""
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.fg
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }

                    Text {
                        visible: text.length > 0
                        text: toastCard.notif?.body ?? ""
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    NotificationActions {
                        notification: toastCard.notif
                        Layout.fillWidth: true
                    }
                }

                // Board 11 countdown bar along bottom edge showing remaining toast time
                Rectangle {
                    id: timerBar
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    height: 2
                    width: toastCard.width
                    color: Theme.accent

                    NumberAnimation on width {
                        from: toastCard.width
                        to: 0
                        duration: ShellState.toastTimeoutMs
                        running: true
                    }
                }
            }
        }
    }
}
