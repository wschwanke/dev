import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
import "../components"

// Hollow Tools drawer (Board 09):
// Focus Timer (5/15/25 min presets; live badge in TopBar while running)
// + persistent To-Do checklist stored in ~/.local/state/hollow-todos.json.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "tools"
    alignment: "right"
    drawerWidth: Theme.panelWidth
    drawerHeight: Math.min(540, toolsCol.implicitHeight + Theme.space4 * 2)

    readonly property string todosPath: Quickshell.env("HOME") + "/.local/state/hollow-todos.json"
    property var todos: []

    function saveTodos() {
        const payload = JSON.stringify(root.todos, null, 2) + "\n";
        saveProc.command = [
            "python3", "-c",
            "import pathlib, sys; p = pathlib.Path(sys.argv[1]); p.parent.mkdir(parents=True, exist_ok=True); p.write_text(sys.argv[2], encoding='utf-8')",
            root.todosPath,
            payload
        ];
        saveProc.running = true;
    }

    function addTodo(text) {
        const trimmed = text.trim();
        if (trimmed.length === 0) return;
        root.todos = root.todos.concat([{ id: Date.now(), text: trimmed, done: false }]);
        saveTodos();
    }

    function toggleTodo(id) {
        root.todos = root.todos.map(t => t.id === id ? { id: t.id, text: t.text, done: !t.done } : t);
        saveTodos();
    }

    function clearDone() {
        root.todos = root.todos.filter(t => !t.done);
        saveTodos();
    }

    readonly property int doneCount: {
        let n = 0;
        for (let i = 0; i < todos.length; i++) if (todos[i].done) n++;
        return n;
    }

    FileView {
        id: todosFile
        path: root.todosPath
        onLoaded: {
            try {
                const parsed = JSON.parse(text());
                if (Array.isArray(parsed)) root.todos = parsed;
            } catch (e) {}
        }
    }

    Process { id: saveProc }

    ColumnLayout {
        id: toolsCol
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.space4

        // --- Focus Timer section ---------------------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.space2

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Focus timer"
                    font.family: Theme.fontSans
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    color: Theme.fg
                    Layout.fillWidth: true
                }
                Text {
                    text: ShellState.timerRunning ? "Running" : (ShellState.timerRemaining > 0 ? "Paused" : "Ready")
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    color: ShellState.timerRunning ? Theme.accent : Theme.fgSubtle
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 68
                radius: Theme.radiusMd
                color: Theme.bgAlt
                border.width: 1
                border.color: ShellState.timerRunning ? Theme.accent : Theme.border

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 12

                    Text {
                        text: ShellState.timerDisplay
                        font.family: Theme.fontMono
                        font.pixelSize: 28
                        font.weight: Font.DemiBold
                        color: Theme.fg
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: 66
                        Layout.preferredHeight: 30
                        radius: Theme.radiusSm
                        color: ShellState.timerRunning ? Theme.surface : Theme.accent
                        Text {
                            anchors.centerIn: parent
                            text: ShellState.timerRunning ? "Pause" : "Start"
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: ShellState.timerRunning ? Theme.fg : Theme.accentFg
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ShellState.toggleTimer()
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 56
                        Layout.preferredHeight: 30
                        radius: Theme.radiusSm
                        color: Theme.surface
                        Text {
                            anchors.centerIn: parent
                            text: "Reset"
                            font.family: Theme.fontSans
                            font.pixelSize: 12
                            color: Theme.fgMuted
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ShellState.resetTimer()
                        }
                    }
                }
            }

            // Quick duration presets (5 / 15 / 25 min)
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.space2
                Repeater {
                    model: [5, 15, 25]
                    delegate: Rectangle {
                        required property int modelData
                        Layout.fillWidth: true
                        implicitHeight: 28
                        radius: Theme.radiusSm
                        color: presetMouse.containsMouse ? Theme.surface : Theme.bgAlt
                        border.width: 1
                        border.color: Theme.border
                        Text {
                            anchors.centerIn: parent
                            text: modelData + " min"
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            color: Theme.fg
                        }
                        MouseArea {
                            id: presetMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ShellState.startTimer(modelData * 60)
                        }
                    }
                }
            }
        }

        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.border }

        // --- To-Do checklist section -----------------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.space2

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "To do"
                    font.family: Theme.fontSans
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    color: Theme.fg
                    Layout.fillWidth: true
                }
                Text {
                    visible: root.todos.length > 0
                    text: root.doneCount + " of " + root.todos.length + " done"
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    color: Theme.fgMuted
                }
                BarButton {
                    visible: root.doneCount > 0
                    onClicked: root.clearDone()
                    Text { text: "Clear done"; font.family: Theme.fontSans; font.pixelSize: 11; color: Theme.red }
                }
            }

            // Add task input
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 34
                radius: Theme.radiusMd
                color: Theme.bgAlt
                border.width: 1
                border.color: todoInput.activeFocus ? Theme.accent : Theme.border

                TextInput {
                    id: todoInput
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.fg
                    font.family: Theme.fontSans
                    font.pixelSize: 13
                    clip: true
                    Keys.onReturnPressed: {
                        root.addTodo(text);
                        text = "";
                    }
                    Keys.onEnterPressed: {
                        root.addTodo(text);
                        text = "";
                    }
                    Text {
                        visible: todoInput.text.length === 0
                        text: "Add a task and press Enter..."
                        color: Theme.fgSubtle
                        font: todoInput.font
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Checklist items
            Repeater {
                model: root.todos
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: Theme.radiusSm
                    color: tdMouse.containsMouse ? Theme.bgAlt : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 6
                        anchors.rightMargin: 6
                        spacing: 10

                        Text {
                            text: modelData.done ? "󰄲" : "󰄱"
                            font.family: Theme.fontMono
                            font.pixelSize: 15
                            color: modelData.done ? Theme.accent : Theme.fgMuted
                        }
                        Text {
                            text: modelData.text
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.strikeout: modelData.done
                            color: modelData.done ? Theme.fgSubtle : Theme.fg
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: tdMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.toggleTodo(modelData.id)
                    }
                }
            }
        }
    }
}
