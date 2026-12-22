import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."

// Hollow Screenshot Capture Toolbar (Board 11, SUPER+Shift+S).
// Region or Full screen, optional 3s delay, saves to ~/Pictures/Screenshots AND copies to clipboard.
PanelWindow {
    id: root

    visible: ShellState.activeDrawer === "capture"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hollow-capture"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    property bool delay3s: false

    function runCapture(mode) {
        const delayCmd = delay3s ? "sleep 3 && " : "sleep 0.25 && ";
        const dir = "$HOME/Pictures/Screenshots";
        const file = dir + "/$(date +%Y-%m-%d-%H%M%S).png";
        let capCmd = "";
        if (mode === "region") {
            capCmd = "mkdir -p " + dir + " && f=\"" + file + "\" && geom=$(slurp) && [ -n \"$geom\" ] && grim -g \"$geom\" \"$f\" && wl-copy < \"$f\" && notify-send 'Screenshot saved' \"$f\"";
        } else {
            capCmd = "mkdir -p " + dir + " && f=\"" + file + "\" && grim \"$f\" && wl-copy < \"$f\" && notify-send 'Screenshot saved' \"$f\"";
        }
        ShellState.closeAll();
        ShellState.runDetached(delayCmd + capCmd);
    }

    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.closeAll()
    }

    Item {
        focus: root.visible
        Keys.onEscapePressed: ShellState.closeAll()
    }

    Rectangle {
        width: capRow.implicitWidth + 28
        height: 50
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: (Theme.hollowFrame ? Theme.frameWidth : 0) + 28
        radius: Theme.radiusLg
        color: Theme.bgDim
        border.width: 1
        border.color: Theme.border

        MouseArea {
            anchors.fill: parent
            onClicked: (e) => { e.accepted = true; }
        }

        RowLayout {
            id: capRow
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                Layout.preferredWidth: regLbl.implicitWidth + 20
                Layout.preferredHeight: 32
                radius: Theme.radiusMd
                color: Theme.accent
                Text {
                    id: regLbl
                    anchors.centerIn: parent
                    text: "󰩭  Region"
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: Theme.accentFg
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.runCapture("region")
                }
            }

            Rectangle {
                Layout.preferredWidth: fullLbl.implicitWidth + 20
                Layout.preferredHeight: 32
                radius: Theme.radiusMd
                color: fullMouse.containsMouse ? Theme.surface : Theme.bgAlt
                border.width: 1
                border.color: Theme.borderControl
                Text {
                    id: fullLbl
                    anchors.centerIn: parent
                    text: "󰍹  Full screen"
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    color: Theme.fg
                }
                MouseArea {
                    id: fullMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.runCapture("full")
                }
            }

            Rectangle {
                Layout.preferredWidth: delLbl.implicitWidth + 18
                Layout.preferredHeight: 32
                radius: Theme.radiusMd
                color: root.delay3s ? Theme.surface : Theme.bgAlt
                border.width: 1
                border.color: root.delay3s ? Theme.accent : Theme.border
                Text {
                    id: delLbl
                    anchors.centerIn: parent
                    text: root.delay3s ? "󱎫 Delay 3s: On" : "󱎫 Delay 3s"
                    font.family: Theme.fontSans
                    font.pixelSize: 12
                    color: root.delay3s ? Theme.accent : Theme.fgMuted
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.delay3s = !root.delay3s
                }
            }

            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                radius: Theme.radiusMd
                color: closeCapMouse.containsMouse ? Theme.surface : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: "󰅖"
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: Theme.fgMuted
                }
                MouseArea {
                    id: closeCapMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ShellState.closeAll()
                }
            }
        }
    }
}
