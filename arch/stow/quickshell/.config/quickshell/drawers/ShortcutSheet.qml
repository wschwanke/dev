import QtQuick
import QtQuick.Layouts
import ".."
import "../components"

// Hollow 3-column Keyboard Shortcut Cheat Sheet (Board 09, SUPER+Shift+/).
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "shortcuts"
    alignment: "center"
    drawerWidth: 760
    drawerHeight: 410
    marginTop: 52

    readonly property var columns: [
        {
            title: "Windows & Apps",
            items: [
                { keys: "Super + Return", label: "Terminal (Ghostty)" },
                { keys: "Super + B",      label: "Browser (Helium)" },
                { keys: "Super + Shift+B",label: "Browser (Zen)" },
                { keys: "Super + F",      label: "Files (Yazi)" },
                { keys: "Super + N",      label: "Neovim" },
                { keys: "Super + T",      label: "System monitor (btop)" },
                { keys: "Super + /",      label: "1Password" },
                { keys: "Super + Q",      label: "Close window" },
                { keys: "Super + V",      label: "Toggle floating" },
                { keys: "Super + F11",    label: "Fullscreen" }
            ]
        },
        {
            title: "Workspaces & Focus",
            items: [
                { keys: "Super + h/j/k/l",  label: "Move focus" },
                { keys: "Super + Shift+hjkl", label: "Move window" },
                { keys: "Super + 1–0",      label: "Switch workspace" },
                { keys: "Super + Shift+1–0",label: "Send to workspace" },
                { keys: "Super + Ctrl+J",   label: "Toggle split" },
                { keys: "Super + Drag",     label: "Move window" },
                { keys: "Super + R-Drag",   label: "Resize window" }
            ]
        },
        {
            title: "Hollow Shell",
            items: [
                { keys: "Super + Space",    label: "App launcher" },
                { keys: "Super + Tab",      label: "Workspace overview" },
                { keys: "Super + Shift+V",  label: "Clipboard history" },
                { keys: "Super + Shift+S",  label: "Capture toolbar" },
                { keys: "Super + W",        label: "Wallpaper picker" },
                { keys: "Super + ,",        label: "Settings" },
                { keys: "Super + Shift+N",  label: "Notifications" },
                { keys: "Super + Shift+/",  label: "Shortcut sheet" },
                { keys: "Super + Esc",      label: "Session menu" },
                { keys: "Super + Ctrl+L",   label: "Lock screen" }
            ]
        }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.space4

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Keyboard shortcuts"
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.fillWidth: true
            }
            Text {
                text: "Esc close"
                font.family: Theme.fontMono
                font.pixelSize: 11
                color: Theme.fgSubtle
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.space4

            Repeater {
                model: root.columns
                delegate: ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.alignment: Qt.AlignTop
                    spacing: 6

                    Text {
                        text: modelData.title
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.accent
                        Layout.bottomMargin: 4
                    }

                    Repeater {
                        model: modelData.items
                        delegate: RowLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: modelData.label
                                font.family: Theme.fontSans
                                font.pixelSize: 12
                                color: Theme.fgMuted
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                implicitWidth: keyTxt.implicitWidth + 10
                                implicitHeight: 20
                                radius: Theme.radiusSm
                                color: Theme.bgAlt
                                border.width: 1
                                border.color: Theme.border
                                Text {
                                    id: keyTxt
                                    anchors.centerIn: parent
                                    text: modelData.keys
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    color: Theme.fg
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
