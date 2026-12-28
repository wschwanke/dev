import QtQuick
import QtQuick.Layouts
import ".."

// Text button for the capture toolbar.
Rectangle {
    id: root

    property string text: ""
    property color fill: mouse.containsMouse ? Theme.surface : Theme.bgAlt
    property color textColor: Theme.fg
    property color borderColor: Theme.borderControl

    signal clicked()

    Layout.preferredWidth: label.implicitWidth + 20
    Layout.preferredHeight: 32
    radius: Theme.radiusMd
    color: fill
    border.width: 1
    border.color: borderColor

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        font.family: Theme.fontSans
        font.pixelSize: 13
        color: root.textColor
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
