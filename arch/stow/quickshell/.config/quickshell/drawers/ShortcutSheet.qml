import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."
import "../components"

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

    function formatKeyBucket(bucket) {
        const keyPart = bucket.keys.length > 4
            ? bucket.keys[0] + "–" + bucket.keys[bucket.keys.length - 1]
            : bucket.keys.join("/");
        return bucket.mods.concat([keyPart]).join(" + ");
    }

    function parseBinds(binds) {
        const modDefs = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]];
        const groups = new Map();
        for (const bind of binds) {
            const desc = String(bind.description || "");
            const split = desc.indexOf(": ");
            if (split < 0) continue;
            const rawKey = String(bind.key || "");
            if (rawKey.length === 0) continue;
            const title = desc.slice(0, split);
            const label = desc.slice(split + 2);
            if (!groups.has(title)) groups.set(title, new Map());
            const rows = groups.get(title);
            if (!rows.has(label)) rows.set(label, new Map());
            const buckets = rows.get(label);
            const mask = bind.modmask & (64 | 4 | 8 | 1);
            if (!buckets.has(mask)) {
                buckets.set(mask, {
                    mods: modDefs.filter(m => mask & m[0]).map(m => m[1]),
                    keys: []
                });
            }
            const keyName = root.keyNames[rawKey.toLowerCase()] ?? rawKey.toUpperCase();
            const keys = buckets.get(mask).keys;
            if (!keys.includes(keyName)) keys.push(keyName);
        }
        return Array.from(groups, ([title, rows]) => ({
            title: title,
            items: Array.from(rows, ([label, buckets]) => ({
                label: label,
                keys: Array.from(buckets.values(), b => root.formatKeyBucket(b)).join(" / ")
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
