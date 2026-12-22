import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."
import "../components"

// Hollow Clipboard History drawer backed by `cliphist` (Board 10, SUPER+Shift+V).
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "clipboard"
    alignment: "center"
    drawerWidth: 520
    drawerHeight: 440
    marginTop: 44

    property string query: ""
    property var rawEntries: []

    readonly property var filteredEntries: {
        const q = query.trim().toLowerCase();
        if (q.length === 0) return rawEntries;
        return rawEntries.filter(e => e.preview.toLowerCase().indexOf(q) !== -1);
    }

    onOpenChanged: {
        if (open) {
            query = "";
            clipInput.text = "";
            listProc.running = true;
            clipInput.forceActiveFocus();
        }
    }

    Process {
        id: listProc
        command: ["sh", "-c", "cliphist list 2>/dev/null | head -n 50"]
        stdout: StdioCollector {
            onStreamFinished: {
                const items = [];
                for (const line of text.split("\n")) {
                    if (!line.trim()) continue;
                    const tab = line.indexOf("\t");
                    const id = tab >= 0 ? line.slice(0, tab) : line;
                    const preview = tab >= 0 ? line.slice(tab + 1) : line;
                    items.push({ id: id, raw: line, preview: preview });
                }
                root.rawEntries = items;
            }
        }
    }

    Process { id: actionProc }

    function selectEntry(rawLine) {
        actionProc.command = ["sh", "-c", "printf '%s\\n' \"$1\" | cliphist decode | wl-copy", "_", rawLine];
        actionProc.running = true;
        ShellState.closeAll();
    }

    function deleteEntry(rawLine) {
        actionProc.command = ["sh", "-c", "printf '%s\\n' \"$1\" | cliphist delete", "_", rawLine];
        actionProc.running = true;
        rawEntries = rawEntries.filter(e => e.raw !== rawLine);
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.space3

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Clipboard history"
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.fillWidth: true
            }
            BarButton {
                visible: root.rawEntries.length > 0
                onClicked: {
                    actionProc.command = ["cliphist", "wipe"];
                    actionProc.running = true;
                    root.rawEntries = [];
                }
                Text { text: "Wipe"; font.family: Theme.fontSans; font.pixelSize: 12; color: Theme.red }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 36
            radius: Theme.radiusMd
            color: Theme.bgAlt
            border.width: 1
            border.color: clipInput.activeFocus ? Theme.accent : Theme.border

            TextInput {
                id: clipInput
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.fg
                font.family: Theme.fontSans
                font.pixelSize: 13
                clip: true
                onTextChanged: root.query = text
                Keys.onEscapePressed: ShellState.closeAll()
                Keys.onReturnPressed: {
                    if (root.filteredEntries.length > 0) root.selectEntry(root.filteredEntries[0].raw);
                }
                Text {
                    visible: clipInput.text.length === 0
                    text: "Filter clipboard entries..."
                    color: Theme.fgSubtle
                    font: clipInput.font
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Item {
            visible: root.filteredEntries.length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            Text {
                anchors.centerIn: parent
                text: "Clipboard history is empty"
                font.family: Theme.fontSans
                font.pixelSize: 13
                color: Theme.fgSubtle
            }
        }

        ListView {
            visible: root.filteredEntries.length > 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: root.filteredEntries

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: 38
                radius: Theme.radiusMd
                color: clMouse.containsMouse ? Theme.surface : Theme.bgAlt
                border.width: 1
                border.color: Theme.border

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: modelData.preview
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        color: Theme.fg
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "󰅖"
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        color: Theme.fgMuted
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.deleteEntry(modelData.raw)
                        }
                    }
                }

                MouseArea {
                    id: clMouse
                    anchors.fill: parent
                    anchors.rightMargin: 28
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.selectEntry(modelData.raw)
                }
            }
        }
    }
}
