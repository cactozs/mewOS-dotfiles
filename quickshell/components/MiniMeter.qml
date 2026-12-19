import QtQuick
import "../theme"

// Tiny tank gauge for the bar: 16px icon and a 4px tube. No frame.
Item {
    id: root

    property real value: 0
    property color color: Theme.accent
    property string icon: "cpu"

    implicitWidth: 26
    implicitHeight: 16

    PixelIcon {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        color: Theme.muted
        accent: root.color
        pixelSize: 2
    }

    Rectangle {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 4
        height: 16
        color: Theme.canvas

        Rectangle {
            anchors.bottom: parent.bottom
            width: 4
            height: Math.round(parent.height * Math.max(0, Math.min(1, root.value)) / 2) * 2
            color: root.color
        }
    }
}
