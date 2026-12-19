import QtQuick
import "../theme"

// One key in a hint row: a raised block with a 2px ink foot, no bevel.
Item {
    id: root

    property string text: ""

    implicitWidth: label.implicitWidth + 10
    implicitHeight: 16

    Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: Theme.border
        color: Theme.raised
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.border
        color: Theme.edge
    }

    PixelText {
        id: label

        anchors.centerIn: parent
        y: -1
        text: root.text
        family: Theme.monoFont
        pixelSize: Theme.micro
        color: Theme.muted
    }
}
