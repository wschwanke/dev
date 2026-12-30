import QtQuick
import Quickshell
import Quickshell.Wayland
import "components"

Scope {
    id: root
    required property var screen

    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-frame-left"
        exclusionMode: ExclusionMode.Auto
        anchors { left: true; top: true; bottom: true }
        implicitWidth: Theme.frameWidth
        color: Theme.bgDim
    }

    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-frame-right"
        exclusionMode: ExclusionMode.Auto
        anchors { right: true; top: true; bottom: true }
        implicitWidth: Theme.frameWidth
        color: Theme.bgDim
    }

    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-frame-bottom"
        exclusionMode: ExclusionMode.Auto
        anchors { left: true; right: true; bottom: true }
        implicitHeight: Theme.frameWidth
        color: Theme.bgDim
    }

    PanelWindow {
        visible: Theme.hollowFrame
        screen: root.screen
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hollow-corner-tl"
        exclusionMode: ExclusionMode.Normal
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
        exclusionMode: ExclusionMode.Normal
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
        exclusionMode: ExclusionMode.Normal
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
        exclusionMode: ExclusionMode.Normal
        anchors { right: true; bottom: true }
        implicitWidth: Theme.radiusLg
        implicitHeight: Theme.radiusLg
        color: "transparent"
        mask: Region {}
        CornerFillet { corner: "br" }
    }
}
