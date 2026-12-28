import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."
import "../components"

// Hollow Keyboard Shortcut Cheat Sheet (Board 09, SUPER+Shift+/), read from Hyprland's live binds.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "shortcuts"
    alignment: "center"
    drawerWidth: 1000
    drawerHeight: 410
    marginTop: 52

    property var columns: []

    onOpenChanged: if (open) bindsProc.running = true

    readonly property var keyNames: ({
        "return": "Return", "escape": "Esc", "space": "Space", "tab": "Tab", "print": "Print",
        "slash": "/", "comma": ",", "mouse:272": "Drag", "mouse:273": "Right-drag"
    })

    // Turns `hyprctl binds -j` into [{ title, items: [{ keys, label }] }]. Descriptions are
    // "Group: Label", and binds sharing one (such as workspaces 1-10) are merged into one row.
    function parseBinds(binds) {
        const groups = new Map();
        for (const bind of binds) {
            const split = bind.description.indexOf(": ");
            if (split < 0) continue;
            const title = bind.description.slice(0, split);
            const label = bind.description.slice(split + 2);
            if (!groups.has(title)) groups.set(title, new Map());
            const rows = groups.get(title);
            if (!rows.has(label)) {
                const mods = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]];
                rows.set(label, { mods: mods.filter(m => bind.modmask & m[0]).map(m => m[1]), keys: [] });
            }
            rows.get(label).keys.push(root.keyNames[bind.key.toLowerCase()] ?? bind.key.toUpperCase());
        }
        return Array.from(groups, ([title, rows]) => ({
            title: title,
            items: Array.from(rows, ([label, row]) => ({
                label: label,
                keys: row.mods.concat(row.keys.length > 4 ? row.keys[0] + "–" + row.keys[row.keys.length - 1] : row.keys.join("/")).join(" + ")
            }))
        }));
    }

    Process {
        id: bindsProc
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.columns = root.parseBinds(JSON.parse(text))
        }
    }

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
