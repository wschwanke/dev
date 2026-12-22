import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit

// Native Hollow Polkit Authentication Agent overlay (Board 12).
// Handles system privilege prompts directly in Quickshell using Everforest Hollow styling.
Scope {
    id: root

    PolkitAgent {
        id: agent
    }

    PanelWindow {
        id: dialogWindow

        visible: agent.isActive && agent.flow !== null
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "hollow-polkit"
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        color: Qt.rgba(Theme.bgDim.r, Theme.bgDim.g, Theme.bgDim.b, 0.65)

        onVisibleChanged: {
            if (visible) {
                passInput.text = "";
                passInput.forceActiveFocus();
            }
        }

        function submitPassword() {
            if (!agent.flow) return;
            agent.flow.submit(passInput.text);
            passInput.text = "";
        }

        function cancelAuth() {
            if (agent.flow) agent.flow.cancelAuthenticationRequest();
            passInput.text = "";
        }

        Rectangle {
            width: 420
            implicitHeight: authCol.implicitHeight + Theme.space4 * 2
            anchors.centerIn: parent
            radius: Theme.radiusLg
            color: Theme.bgDim
            border.width: 1
            border.color: Theme.border

            ColumnLayout {
                id: authCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.space4
                spacing: Theme.space3

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        radius: Theme.radiusMd
                        color: Theme.surface
                        Text {
                            anchors.centerIn: parent
                            text: "󰌾"
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                            color: Theme.accent
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            text: "Authentication needed"
                            font.family: Theme.fontSans
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                            color: Theme.fg
                        }
                        Text {
                            text: agent.flow ? (agent.flow.actionId || "") : ""
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            color: Theme.fgSubtle
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                }

                Text {
                    text: agent.flow ? (agent.flow.message || "Enter your password to authenticate.") : ""
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    color: Theme.fgMuted
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }

                // Error / info banner from PAM
                Rectangle {
                    visible: agent.flow !== null && (agent.flow.supplementaryMessage || "").length > 0
                    Layout.fillWidth: true
                    implicitHeight: errTxt.implicitHeight + 14
                    radius: Theme.radiusSm
                    color: (agent.flow && agent.flow.supplementaryIsError) ? Qt.rgba(Theme.red.r, Theme.red.g, Theme.red.b, 0.16) : Theme.bgAlt
                    border.width: 1
                    border.color: (agent.flow && agent.flow.supplementaryIsError) ? Theme.red : Theme.border

                    Text {
                        id: errTxt
                        anchors.fill: parent
                        anchors.margins: 7
                        text: agent.flow ? (agent.flow.supplementaryMessage || "") : ""
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: (agent.flow && agent.flow.supplementaryIsError) ? Theme.red : Theme.fg
                        wrapMode: Text.Wrap
                    }
                }

                // Password field
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 38
                    radius: Theme.radiusMd
                    color: Theme.bgAlt
                    border.width: 1
                    border.color: passInput.activeFocus ? Theme.accent : Theme.border

                    TextInput {
                        id: passInput
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.fg
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                        echoMode: (agent.flow && agent.flow.responseVisible) ? TextInput.Normal : TextInput.Password
                        clip: true

                        Keys.onReturnPressed: dialogWindow.submitPassword()
                        Keys.onEnterPressed: dialogWindow.submitPassword()
                        Keys.onEscapePressed: dialogWindow.cancelAuth()

                        Text {
                            visible: passInput.text.length === 0
                            text: (agent.flow && agent.flow.inputPrompt) ? agent.flow.inputPrompt : "Password..."
                            color: Theme.fgSubtle
                            font: passInput.font
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                // Buttons
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.space2

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        Layout.preferredWidth: 84
                        Layout.preferredHeight: 32
                        radius: Theme.radiusSm
                        color: cancelMouse.containsMouse ? Theme.surface : Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border
                        Text {
                            anchors.centerIn: parent
                            text: "Cancel"
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            color: Theme.fgMuted
                        }
                        MouseArea {
                            id: cancelMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: dialogWindow.cancelAuth()
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 108
                        Layout.preferredHeight: 32
                        radius: Theme.radiusSm
                        color: Theme.accent
                        Text {
                            anchors.centerIn: parent
                            text: "Authenticate"
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: Theme.accentFg
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: dialogWindow.submitPassword()
                        }
                    }
                }
            }
        }
    }
}
