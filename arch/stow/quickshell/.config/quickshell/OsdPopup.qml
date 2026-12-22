import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Bottom-center 240px Hollow OSD pill for live Volume & Brightness feedback.
PanelWindow {
    id: root

    visible: ShellState.osdVisible
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hollow-osd"
    exclusionMode: ExclusionMode.Ignore

    anchors {
        bottom: true
    }

    margins {
        bottom: (Theme.hollowFrame ? Theme.frameWidth : 0) + 24
    }

    implicitWidth: Theme.osdWidth
    implicitHeight: 46
    color: "transparent"
    mask: Region {}

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Theme.bgDim
        border.width: 1
        border.color: Theme.border

        transform: Translate {
            y: ShellState.osdVisible ? 0 : 18
            Behavior on y {
                NumberAnimation { duration: Theme.animMedium; easing.type: Easing.OutCubic }
            }
        }
        opacity: ShellState.osdVisible ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { duration: Theme.animFast }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 12

            Text {
                text: ShellState.osdIcon
                font.family: Theme.fontMono
                font.pixelSize: 16
                color: Theme.accent
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 4
                radius: 2
                color: Theme.surfaceHigh

                Rectangle {
                    height: parent.height
                    width: parent.width * ShellState.osdValue
                    radius: 2
                    color: Theme.accent
                    Behavior on width { NumberAnimation { duration: 80 } }
                }
            }

            Text {
                text: Math.round(ShellState.osdValue * 100) + "%"
                Layout.preferredWidth: 34
                horizontalAlignment: Text.AlignRight
                font.family: Theme.fontMono
                font.pixelSize: 12
                color: Theme.fg
            }
        }
    }
}
