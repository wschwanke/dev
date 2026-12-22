import QtQuick
import ".."

// Hollow 24x24 (or auto-width) top-bar hit target with subtle hover & active state.
Rectangle {
    id: root

    property bool active: false
    property string tooltipText: ""
    signal clicked()
    signal rightClicked()
    signal scrolled(int deltaY)

    implicitWidth: Math.max(24, contentItem ? contentItem.implicitWidth + 12 : 24)
    implicitHeight: 24
    radius: Theme.radiusSm

    default property alias content: inner.data
    property Item contentItem: inner.children.length > 0 ? inner.children[0] : null

    color: {
        if (active) return Theme.surface;
        if (mouse.containsMouse) return Theme.bgAlt;
        return "transparent";
    }

    Behavior on color {
        ColorAnimation { duration: Theme.animFast }
    }

    Item {
        id: inner
        anchors.centerIn: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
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
        onWheel: (w) => root.scrolled(w.angleDelta.y)
    }
}
