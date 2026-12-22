import QtQuick
import QtQuick.Layouts
import ".."

// Hollow 4px rounded track slider with accent fill and circular thumb.
RowLayout {
    id: root

    property string label: ""
    property real value: 0.5
    property bool muted: false
    signal moved(real newValue)
    signal labelClicked()

    Layout.fillWidth: true
    implicitHeight: 24
    spacing: 12

    Text {
        text: root.label
        Layout.preferredWidth: 72
        font.family: Theme.fontSans
        font.pixelSize: 13
        color: root.muted ? Theme.fgSubtle : Theme.fg
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.labelClicked()
        }
    }

    Item {
        id: trackContainer
        Layout.fillWidth: true
        implicitHeight: 24

        Rectangle {
            id: rail
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: 4
            radius: 2
            color: Theme.surfaceHigh

            Rectangle {
                height: parent.height
                width: Math.max(0, Math.min(parent.width, parent.width * root.value))
                radius: 2
                color: root.muted ? Theme.fgSubtle : Theme.accent
            }
        }

        Rectangle {
            width: 14
            height: 14
            radius: 7
            anchors.verticalCenter: parent.verticalCenter
            x: Math.max(0, Math.min(trackContainer.width - width, trackContainer.width * root.value - width / 2))
            color: root.muted ? Theme.fgMuted : Theme.fg
            border.width: 2
            border.color: Theme.bgDim
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromX(mx) {
                const ratio = Math.max(0, Math.min(1, mx / width));
                root.moved(ratio);
            }
            onPressed: (e) => updateFromX(e.x)
            onPositionChanged: (e) => { if (pressed) updateFromX(e.x); }
            onWheel: (w) => {
                const step = w.angleDelta.y > 0 ? 0.05 : -0.05;
                root.moved(Math.max(0, Math.min(1, root.value + step)));
            }
        }
    }

    Text {
        text: Math.round(root.value * 100) + "%"
        Layout.preferredWidth: 34
        horizontalAlignment: Text.AlignRight
        font.family: Theme.fontMono
        font.pixelSize: 12
        color: Theme.fgMuted
    }
}
