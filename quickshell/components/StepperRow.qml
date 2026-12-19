import QtQuick
import "../theme"

// One numeric setting: label on the left, value and -/+ controls on the right.
// The caller owns the bounds; this row only emits intent.
Item {
    id: root

    property string label: ""
    property string value: ""

    signal minus()
    signal plus()

    implicitHeight: Theme.rowH
    implicitWidth: 200

    readonly property bool hovered: mouse.containsMouse

    Rectangle {
        anchors.fill: parent
        color: root.hovered ? Theme.raised : "transparent"

        Behavior on color {
            enabled: Theme.motion
            ColorAnimation { duration: Theme.animFast }
        }
    }

    PixelText {
        anchors.left: parent.left
        anchors.leftMargin: Theme.s2
        anchors.right: controls.left
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        pixelSize: Theme.body
        color: Theme.text
        elide: Text.ElideRight
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
    }

    Row {
        id: controls

        anchors.right: parent.right
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.s1

        PixelButton {
            width: Theme.control
            height: Theme.control
            text: "-"
            onClicked: root.minus()
        }

        PixelText {
            width: 64
            anchors.verticalCenter: parent.verticalCenter
            text: root.value
            family: Theme.monoFont
            pixelSize: Theme.micro
            color: Theme.muted
            horizontalAlignment: Text.AlignHCenter
        }

        PixelButton {
            width: Theme.control
            height: Theme.control
            text: "+"
            onClicked: root.plus()
        }
    }
}
