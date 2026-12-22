import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import ".."
import "../components"

// Centered Hollow Date, Calendar, World Clocks & Media Player drawer.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "calendar"
    alignment: "center"
    drawerWidth: 380
    drawerHeight: calCol.implicitHeight + Theme.space4 * 2

    property date displayDate: new Date()
    property date today: new Date()

    function shiftMonth(delta) {
        const d = new Date(displayDate.getFullYear(), displayDate.getMonth() + delta, 1);
        displayDate = d;
    }

    function calendarCells(d) {
        const year = d.getFullYear();
        const month = d.getMonth();
        const firstDay = new Date(year, month, 1).getDay();
        const daysInMonth = new Date(year, month + 1, 0).getDate();
        const prevDays = new Date(year, month, 0).getDate();

        const cells = [];
        for (let i = firstDay - 1; i >= 0; i--) {
            cells.push({ day: prevDays - i, current: false, isToday: false });
        }
        const now = root.today;
        for (let day = 1; day <= daysInMonth; day++) {
            const isT = (day === now.getDate() && month === now.getMonth() && year === now.getFullYear());
            cells.push({ day: day, current: true, isToday: isT });
        }
        while (cells.length < 42) {
            cells.push({ day: cells.length - (firstDay + daysInMonth) + 1, current: false, isToday: false });
        }
        return cells;
    }

    readonly property var activePlayer: {
        const players = Mpris.players.values;
        for (let i = 0; i < players.length; i++) {
            if (players[i].isPlaying) return players[i];
        }
        return players.length > 0 ? players[0] : null;
    }

    Timer {
        interval: 30000
        running: root.open
        repeat: true
        onTriggered: root.today = new Date()
    }

    ColumnLayout {
        id: calCol
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.space4

        // Month Header
        RowLayout {
            Layout.fillWidth: true
            Text {
                text: Qt.formatDate(root.displayDate, "MMMM yyyy")
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.fillWidth: true
            }
            BarButton {
                onClicked: root.shiftMonth(-1)
                Text { text: "󰅁"; font.family: Theme.fontMono; font.pixelSize: 15; color: Theme.fgMuted }
            }
            BarButton {
                onClicked: { root.today = new Date(); root.displayDate = new Date(); }
                Text { text: "Today"; font.family: Theme.fontSans; font.pixelSize: 12; color: Theme.accent }
            }
            BarButton {
                onClicked: root.shiftMonth(1)
                Text { text: "󰅂"; font.family: Theme.fontMono; font.pixelSize: 15; color: Theme.fgMuted }
            }
        }

        // Weekday labels + day grid
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            rowSpacing: 4
            columnSpacing: 4

            Repeater {
                model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                delegate: Text {
                    required property string modelData
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    color: Theme.fgSubtle
                }
            }

            Repeater {
                model: root.calendarCells(root.displayDate)
                delegate: Item {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 28

                    Rectangle {
                        anchors.centerIn: parent
                        width: 26
                        height: 26
                        radius: 13
                        color: modelData.isToday ? Theme.accent : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.day
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            font.weight: modelData.isToday ? Font.DemiBold : Font.Normal
                            color: modelData.isToday ? Theme.accentFg : (modelData.current ? Theme.fg : Theme.fgSubtle)
                        }
                    }
                }
            }
        }

        // World clocks
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.border }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.space2

            Repeater {
                model: [
                    { label: "UTC", offsetHours: 0 },
                    { label: "Austin (CT)", offsetHours: -6 },
                    { label: "New York", offsetHours: -5 }
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 44
                    radius: Theme.radiusMd
                    color: Theme.bgAlt

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 1
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.label
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            color: Theme.fgMuted
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: Theme.fg
                            text: {
                                const utcMs = root.today.getTime() + root.today.getTimezoneOffset() * 60000;
                                const tzDate = new Date(utcMs + modelData.offsetHours * 3600000);
                                return Qt.formatTime(tzDate, "HH:mm");
                            }
                        }
                    }
                }
            }
        }

        // Active MPRIS Media Player card
        Rectangle {
            visible: root.activePlayer !== null
            Layout.fillWidth: true
            implicitHeight: 74
            radius: Theme.radiusMd
            color: Theme.bgAlt
            border.width: 1
            border.color: Theme.border

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 46
                    Layout.preferredHeight: 46
                    radius: Theme.radiusSm
                    color: Theme.surface
                    clip: true

                    Image {
                        anchors.fill: parent
                        source: root.activePlayer ? (root.activePlayer.trackArtUrl || "") : ""
                        fillMode: Image.PreserveAspectCrop
                        visible: status === Image.Ready
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !root.activePlayer || !root.activePlayer.trackArtUrl
                        text: "󰎈"
                        font.family: Theme.fontMono
                        font.pixelSize: 20
                        color: Theme.accent
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: root.activePlayer ? (root.activePlayer.trackTitle || root.activePlayer.identity) : ""
                        font.family: Theme.fontSans
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.fg
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Text {
                        text: root.activePlayer ? (root.activePlayer.trackArtist || root.activePlayer.identity) : ""
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        color: Theme.fgMuted
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                Row {
                    spacing: 4
                    BarButton {
                        onClicked: if (root.activePlayer) root.activePlayer.previous()
                        Text { text: "󰒮"; font.family: Theme.fontMono; font.pixelSize: 15; color: Theme.fg }
                    }
                    BarButton {
                        active: true
                        onClicked: if (root.activePlayer) root.activePlayer.togglePlaying()
                        Text {
                            text: (root.activePlayer && root.activePlayer.isPlaying) ? "󰏤" : "󰐊"
                            font.family: Theme.fontMono
                            font.pixelSize: 15
                            color: Theme.accent
                        }
                    }
                    BarButton {
                        onClicked: if (root.activePlayer) root.activePlayer.next()
                        Text { text: "󰒭"; font.family: Theme.fontMono; font.pixelSize: 15; color: Theme.fg }
                    }
                }
            }
        }
    }
}
