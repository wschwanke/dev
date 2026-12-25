import QtQuick
import ".."

// Buttons for a notification's actions ("default" is the click on the notification itself).
Flow {
    id: root

    required property var notification
    readonly property var buttons: Array.from(notification?.actions ?? []).filter(a => a.identifier !== "default")

    visible: buttons.length > 0
    spacing: 6

    Repeater {
        model: root.buttons
        delegate: BarButton {
            required property var modelData
            active: true
            onClicked: modelData.invoke()
            Text {
                text: modelData.text
                font.family: Theme.fontSans
                font.pixelSize: 11
                color: Theme.accent
            }
        }
    }
}
