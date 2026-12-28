import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "../components"

// Hollow Screenshot & Recording Toolbar (Board 11, SUPER+Shift+S).
// Region or Full screen, optional 3s delay, saves to ~/Pictures/Screenshots AND copies to clipboard.
// Recordings go to ~/Videos/Recordings (bin/xtm-record).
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
    property bool recordAudio: false

    function record(target) {
        ShellState.closeAll();
        ShellState.startRecording(target, recordAudio);
    }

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

            CaptureButton {
                text: "󰩭  Region"
                fill: Theme.accent
                textColor: Theme.accentFg
                borderColor: Theme.accent
                onClicked: root.runCapture("region")
            }

            CaptureButton {
                text: "󰍹  Full screen"
                onClicked: root.runCapture("full")
            }

            CaptureButton {
                text: root.delay3s ? "󱎫 Delay 3s: On" : "󱎫 Delay 3s"
                textColor: root.delay3s ? Theme.accent : Theme.fgMuted
                borderColor: root.delay3s ? Theme.accent : Theme.border
                onClicked: root.delay3s = !root.delay3s
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 20
                color: Theme.border
            }

            CaptureButton {
                visible: ShellState.recording
                text: "󰓛  Stop recording  " + ShellState.recordingDisplay
                textColor: Theme.red
                borderColor: Theme.red
                onClicked: {
                    ShellState.closeAll();
                    ShellState.stopRecording();
                }
            }

            CaptureButton {
                visible: !ShellState.recording
                text: "󰑊  Record region"
                onClicked: root.record("region")
            }

            CaptureButton {
                visible: !ShellState.recording
                text: "󰑊  Record screen"
                onClicked: root.record("screen")
            }

            CaptureButton {
                visible: !ShellState.recording
                text: root.recordAudio ? "󰕾 Sound: On" : "󰖁 Sound: Off"
                textColor: root.recordAudio ? Theme.accent : Theme.fgMuted
                borderColor: root.recordAudio ? Theme.accent : Theme.border
                onClicked: root.recordAudio = !root.recordAudio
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
