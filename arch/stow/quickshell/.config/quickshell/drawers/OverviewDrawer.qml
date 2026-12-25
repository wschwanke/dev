import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import ".."
import "../components"

// Hollow Workspace Overview & Window Switcher (Board 10, SUPER+Tab).
// Displays workspaces 1..10 with their active window titles; click any workspace or window to jump.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "overview"
    alignment: "center"
    drawerWidth: 820
    drawerHeight: 420
    marginTop: 52

    function windowsForWorkspace(wsId) {
        const list = Hyprland.toplevels.values;
        const out = [];
        for (let i = 0; i < list.length; i++) {
            const win = list[i];
            if (win.workspace && win.workspace.id === wsId) {
                out.push(win);
            }
        }
        return out;
    }

    function isFocusedWorkspace(wsId) {
        return Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === wsId;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.space3

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Workspace overview"
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.fillWidth: true
            }
            Text {
                text: "Click to switch   ·   Esc close"
                font.family: Theme.fontMono
                font.pixelSize: 11
                color: Theme.fgSubtle
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 5
            columnSpacing: Theme.space2
            rowSpacing: Theme.space2

            Repeater {
                model: 10
                delegate: Rectangle {
                    required property int index
                    readonly property int wsId: index + 1
                    readonly property bool focused: root.isFocusedWorkspace(wsId)
                    readonly property var wins: root.windowsForWorkspace(wsId)

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radiusMd
                    color: focused ? Theme.surface : (cardMouse.containsMouse ? Theme.bgAlt : Theme.bg)
                    border.width: focused ? 2 : 1
                    border.color: focused ? Theme.accent : Theme.border

                    MouseArea {
                        id: cardMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            ShellState.closeAll();
                            Hyprland.dispatch("hl.dsp.focus({ workspace = " + wsId + " })");
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            Rectangle {
                                Layout.preferredWidth: 22
                                Layout.preferredHeight: 22
                                radius: 11
                                color: focused ? Theme.accent : Theme.surfaceHigh
                                Text {
                                    anchors.centerIn: parent
                                    text: wsId
                                    font.family: Theme.fontMono
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                    color: focused ? Theme.accentFg : Theme.fg
                                }
                            }
                            Text {
                                text: wins.length === 0 ? "Empty" : (wins.length === 1 ? "1 window" : wins.length + " windows")
                                font.family: Theme.fontSans
                                font.pixelSize: 11
                                color: Theme.fgMuted
                                Layout.fillWidth: true
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 4

                            Repeater {
                                model: wins.slice(0, 4)
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 24
                                    radius: Theme.radiusSm
                                    color: winMouse.containsMouse ? Theme.accent : Theme.bgAlt

                                    Text {
                                        anchors.fill: parent
                                        anchors.leftMargin: 6
                                        anchors.rightMargin: 6
                                        verticalAlignment: Text.AlignVCenter
                                        text: modelData.title || "Window"
                                        font.family: Theme.fontSans
                                        font.pixelSize: 11
                                        color: winMouse.containsMouse ? Theme.accentFg : Theme.fg
                                        elide: Text.ElideRight
                                    }

                                    MouseArea {
                                        id: winMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            ShellState.closeAll();
                                            Hyprland.dispatch("hl.dsp.focus({ window = \"address:0x" + modelData.address + "\" })");
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }
                    }
                }
            }
        }
    }
}
