import QtQuick
import "../../theme"

// Thin flat progress bar, snapped to the pixel grid.
Item {
    id: root

    property real value: 0
    property color color: Theme.accent

    implicitHeight: 6

    Rectangle {
        anchors.fill: parent
        color: Theme.canvas
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: Math.round(parent.width * Math.max(0, Math.min(1, root.value)) / Theme.unit) * Theme.unit
        color: root.color
    }
}
