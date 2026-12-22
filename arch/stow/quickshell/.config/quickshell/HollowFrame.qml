import QtQuick
import Quickshell
import Quickshell.Wayland
import "components"

// The signature Everforest Hollow outer bezel:
// 10px left, right, and bottom strips in Theme.bgDim plus four concave
// 10px rounded corners framing the desktop viewport beneath the 32px top bar.
Scope {
    id: root
    required property var screen

    // Left bezel strip (with top-left & bottom-left concave fillets)
    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-frame-left"
        exclusionMode: ExclusionMode.Normal
        anchors { left: true; top: true; bottom: true }
        implicitWidth: Theme.frameWidth
        color: Theme.bgDim
    }

    // Right bezel strip
    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-frame-right"
        exclusionMode: ExclusionMode.Normal
        anchors { right: true; top: true; bottom: true }
        implicitWidth: Theme.frameWidth
        color: Theme.bgDim
    }

    // Bottom bezel strip
    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-frame-bottom"
        exclusionMode: ExclusionMode.Normal
        anchors { left: true; right: true; bottom: true }
        implicitHeight: Theme.frameWidth
        color: Theme.bgDim
    }

    // Four non-interactive inverted corner fillets sitting inside the frame corners
    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-corner-tl"
        exclusionMode: ExclusionMode.Ignore
        anchors { left: true; top: true }
        implicitWidth: Theme.radiusLg
        implicitHeight: Theme.radiusLg
        color: "transparent"
        mask: Region {}
        CornerFillet { corner: "tl" }
    }

    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-corner-tr"
        exclusionMode: ExclusionMode.Ignore
        anchors { right: true; top: true }
        implicitWidth: Theme.radiusLg
        implicitHeight: Theme.radiusLg
        color: "transparent"
        mask: Region {}
        CornerFillet { corner: "tr" }
    }

    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-corner-bl"
        exclusionMode: ExclusionMode.Ignore
        anchors { left: true; bottom: true }
        implicitWidth: Theme.radiusLg
        implicitHeight: Theme.radiusLg
        color: "transparent"
        mask: Region {}
        CornerFillet { corner: "bl" }
    }

    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-corner-br"
        exclusionMode: ExclusionMode.Ignore
        anchors { right: true; bottom: true }
        implicitWidth: Theme.radiusLg
        implicitHeight: Theme.radiusLg
        color: "transparent"
        mask: Region {}
        CornerFillet { corner: "br" }
    }
}
