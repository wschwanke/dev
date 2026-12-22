import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

// Full-screen transparent overlay when open (for click-outside & Esc dismiss),
// positioning a Hollow drawer seamlessly extruded from the 32px top bar with
// concave 10px top fillets.
PanelWindow {
    id: root

    property bool open: false
    property string alignment: "right"   // "right" | "center"
    property int drawerWidth: Theme.panelWidth
    property int drawerHeight: 360
    property int marginTop: 0

    default property alias content: bodyContainer.data

    visible: open
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hollow-drawer"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    // Click outside backdrop to close
    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.closeAll()
    }

    // Keyboard Escape to close
    Item {
        focus: root.open
        Keys.onEscapePressed: ShellState.closeAll()
    }

    Item {
        id: drawerAnchor
        width: root.drawerWidth
        height: root.drawerHeight
        y: root.marginTop
        x: {
            if (root.alignment === "center") {
                return Math.round((parent.width - width) / 2);
            }
            return parent.width - width - (Theme.hollowFrame ? Theme.frameWidth : 0);
        }

        // Board 13 smooth slide-down entrance from the Hollow top bar
        transform: Translate {
            id: slideTransform
            y: root.open ? 0 : -14
            Behavior on y {
                NumberAnimation { duration: Theme.animMedium; easing.type: Easing.OutCubic }
            }
        }
        opacity: root.open ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
        }

        // Concave fillets joining drawer seamlessly to the top bar
        CornerFillet {
            visible: root.marginTop === 0
            corner: "tr"
            anchors.top: parent.top
            anchors.right: drawerCard.left
        }
        CornerFillet {
            visible: root.marginTop === 0 && root.alignment === "center"
            corner: "tl"
            anchors.top: parent.top
            anchors.left: drawerCard.right
        }

        Rectangle {
            id: drawerCard
            anchors.fill: parent
            color: Theme.bgDim
            topLeftRadius: root.marginTop > 0 ? Theme.radiusLg : 0
            topRightRadius: root.marginTop > 0 ? Theme.radiusLg : 0
            bottomLeftRadius: Theme.radiusLg
            bottomRightRadius: Theme.radiusLg
            border.width: root.marginTop > 0 ? 1 : 0
            border.color: Theme.border

            // Subtle hairline along exposed edges when attached to top bar
            Rectangle {
                visible: root.marginTop === 0
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: Theme.border
                opacity: 0.65
            }

            // Swallow clicks inside the drawer so backdrop doesn't dismiss
            MouseArea {
                anchors.fill: parent
                onClicked: (e) => { e.accepted = true; }
            }

            Item {
                id: bodyContainer
                anchors.fill: parent
                anchors.margins: Theme.space4
            }
        }
    }
}
