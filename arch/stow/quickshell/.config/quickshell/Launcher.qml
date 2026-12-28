import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

// Hollow 560px keyboard-driven launcher (toggle via `qs ipc call launcher toggle`).
// Modes:
//   default   - filter & launch installed .desktop applications
//   = <expr>  - live calculator (Enter copies result to clipboard)
//   > <cmd>   - run shell command detached
//   ? <query> - search the web in Helium
PanelWindow {
    id: root

    visible: ShellState.launcherOpen
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hollow-launcher"
    WlrLayershell.keyboardFocus: ShellState.launcherOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: Qt.rgba(Theme.bgDim.r, Theme.bgDim.g, Theme.bgDim.b, 0.55)

    property string query: ""
    property int selectedIndex: 0

    readonly property string mode: {
        if (query.startsWith("=")) return "calc";
        if (query.startsWith(">")) return "run";
        if (query.startsWith("?")) return "web";
        return "apps";
    }

    readonly property string calcResult: {
        if (mode !== "calc") return "";
        const expr = query.slice(1).trim();
        if (expr.length === 0) return "";
        // Allow only arithmetic tokens to keep evaluation strictly safe
        if (!/^[0-9+\-*/().%\s^]+$/.test(expr)) return "";
        try {
            const safeExpr = expr.replace(/\^/g, "**");
            const val = Function('"use strict"; return (' + safeExpr + ');')();
            if (typeof val === "number" && isFinite(val)) {
                return Number.isInteger(val) ? String(val) : String(parseFloat(val.toFixed(6)));
            }
        } catch (e) {}
        return "";
    }

    readonly property var filteredApps: {
        if (mode !== "apps") return [];
        const q = query.trim().toLowerCase();
        const all = DesktopEntries.applications.values;
        const result = [];
        for (let i = 0; i < all.length; i++) {
            const app = all[i];
            if (app.noDisplay) continue;
            const hay = ((app.name || "") + " " + (app.genericName || "") + " " + (app.comment || "")).toLowerCase();
            if (q.length === 0 || hay.indexOf(q) !== -1) {
                result.push(app);
            }
        }
        result.sort((a, b) => (a.name || "").localeCompare(b.name || ""));
        return result.slice(0, 40);
    }

    onVisibleChanged: {
        if (visible) {
            query = "";
            selectedIndex = 0;
            searchInput.text = "";
            searchInput.forceActiveFocus();
        }
    }

    onQueryChanged: selectedIndex = 0

    function activateCurrent() {
        if (mode === "calc") {
            if (calcResult.length > 0) {
                ShellState.copyToClipboard(calcResult);
                ShellState.launcherOpen = false;
            }
            return;
        }
        if (mode === "run") {
            const cmd = query.slice(1).trim();
            if (cmd.length > 0) {
                ShellState.launcherOpen = false;
                ShellState.launch(["sh", "-c", cmd]);
            }
            return;
        }
        if (mode === "web") {
            const term = query.slice(1).trim();
            if (term.length > 0) {
                ShellState.launcherOpen = false;
                const url = "https://duckduckgo.com/?q=" + encodeURIComponent(term);
                ShellState.launch(["helium-browser", url]);
            }
            return;
        }
        const list = filteredApps;
        if (list.length === 0) return;
        const idx = Math.max(0, Math.min(selectedIndex, list.length - 1));
        const app = list[idx];
        ShellState.launcherOpen = false;
        ShellState.launch((app.runInTerminal ? ["ghostty", "-e"] : []).concat(app.command));
    }

    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.launcherOpen = false
    }

    Rectangle {
        id: card
        width: Theme.launcherWidth
        height: {
            if (root.mode !== "apps") return 148;
            return Math.min(500, 102 + Math.max(1, root.filteredApps.length) * 42);
        }
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(parent.height * 0.16)
        radius: Theme.radiusLg
        color: Theme.bgDim
        border.width: 1
        border.color: Theme.border

        scale: ShellState.launcherOpen ? 1.0 : 0.96
        opacity: ShellState.launcherOpen ? 1.0 : 0.0
        Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.animFast } }

        MouseArea {
            anchors.fill: parent
            onClicked: (e) => { e.accepted = true; }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.space3
            spacing: Theme.space2

            // Search input row
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 40
                radius: Theme.radiusMd
                color: Theme.bgAlt
                border.width: 1
                border.color: searchInput.activeFocus ? Theme.accent : Theme.border

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Text {
                        text: {
                            if (root.mode === "calc") return "=";
                            if (root.mode === "run") return ">";
                            if (root.mode === "web") return "?";
                            return "󰍉";
                        }
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        color: Theme.accent
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: Theme.fg
                        font.family: Theme.fontSans
                        font.pixelSize: 14
                        clip: true
                        selectByMouse: true
                        onTextChanged: root.query = text

                        Keys.onEscapePressed: ShellState.launcherOpen = false
                        Keys.onReturnPressed: root.activateCurrent()
                        Keys.onEnterPressed: root.activateCurrent()
                        Keys.onDownPressed: {
                            if (root.mode === "apps" && root.filteredApps.length > 0) {
                                root.selectedIndex = (root.selectedIndex + 1) % root.filteredApps.length;
                                appList.positionViewAtIndex(root.selectedIndex, ListView.Contain);
                            }
                        }
                        Keys.onUpPressed: {
                            if (root.mode === "apps" && root.filteredApps.length > 0) {
                                root.selectedIndex = (root.selectedIndex - 1 + root.filteredApps.length) % root.filteredApps.length;
                                appList.positionViewAtIndex(root.selectedIndex, ListView.Contain);
                            }
                        }

                        Text {
                            visible: searchInput.text.length === 0
                            text: "Search apps, = math, > run, ? web..."
                            color: Theme.fgSubtle
                            font: searchInput.font
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            // Special mode action card (calc / run / web)
            Rectangle {
                visible: root.mode !== "apps"
                Layout.fillWidth: true
                Layout.preferredHeight: 54
                radius: Theme.radiusMd
                color: Theme.surface
                border.width: 1
                border.color: Theme.accent

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 12

                    Text {
                        text: {
                            if (root.mode === "calc") return root.calcResult.length > 0 ? root.calcResult : "Type an expression (e.g. = 1920 / 16)";
                            if (root.mode === "run") return root.query.slice(1).trim() || "Type a shell command to execute";
                            return root.query.slice(1).trim() || "Type a web search query";
                        }
                        font.family: root.mode === "calc" ? Theme.fontMono : Theme.fontSans
                        font.pixelSize: root.mode === "calc" ? 18 : 14
                        font.weight: Font.DemiBold
                        color: Theme.fg
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    Text {
                        text: {
                            if (root.mode === "calc") return "Enter to copy";
                            if (root.mode === "run") return "Enter to run";
                            return "Enter to search";
                        }
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        color: Theme.accent
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.activateCurrent()
                }
            }

            // App results list
            ListView {
                id: appList
                visible: root.mode === "apps"
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 2
                model: root.filteredApps

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool selected: index === root.selectedIndex

                    width: ListView.view.width
                    height: 40
                    radius: Theme.radiusMd
                    color: selected ? Theme.accent : (itemMouse.containsMouse ? Theme.surface : "transparent")

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 10

                        IconImage {
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: 20
                            source: Quickshell.iconPath(modelData.icon, true)
                        }

                        Text {
                            text: modelData.name || modelData.id
                            font.family: Theme.fontSans
                            font.pixelSize: 13
                            font.weight: selected ? Font.DemiBold : Font.Normal
                            color: selected ? Theme.accentFg : Theme.fg
                            elide: Text.ElideRight
                        }

                        Text {
                            visible: (modelData.genericName || modelData.comment || "").length > 0
                            text: modelData.genericName || modelData.comment || ""
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            color: selected ? Theme.accentFg : Theme.fgMuted
                            opacity: selected ? 0.8 : 1.0
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selectedIndex = index
                        onClicked: {
                            root.selectedIndex = index;
                            root.activateCurrent();
                        }
                    }
                }
            }

            // Subtle footer hint strip (Board 12)
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 18
                spacing: 12

                Text {
                    text: "= calculate   > run   ? web"
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    color: Theme.fgSubtle
                    Layout.fillWidth: true
                }
                Text {
                    text: "Esc close"
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    color: Theme.fgSubtle
                }
            }
        }
    }
}
