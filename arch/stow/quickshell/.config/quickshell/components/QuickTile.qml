import QtQuick
import QtQuick.Layouts
import ".."

// Hollow Quick Settings 56px 2-line toggle tile (matches board 04 Quick Settings).
Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false

    signal clicked()
    signal rightClicked()

    Layout.fillWidth: true
    implicitHeight: 56
    radius: Theme.radiusMd

    color: active ? Theme.accent : (mouse.containsMouse ? Theme.surface : Theme.bgAlt)
    border.width: active ? 0 : 1
    border.color: active ? "transparent" : Theme.borderControl

    Behavior on color {
        ColorAnimation { duration: Theme.animFast }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 12

        Text {
            text: root.icon
            font.family: Theme.fontMono
            font.pixelSize: 15
            color: root.active ? Theme.accentFg : Theme.fg
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Text {
                text: root.title
                font.family: Theme.fontSans
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: root.active ? Theme.accentFg : Theme.fg
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: root.subtitle
                font.family: Theme.fontSans
                font.pixelSize: 11
                color: root.active ? Theme.accentFg : Theme.fgMuted
                opacity: root.active ? 0.85 : 1.0
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (e) => {
            if (e.button === Qt.RightButton) root.rightClicked();
            else root.clicked();
        }
    }
}
