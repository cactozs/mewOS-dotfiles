import QtQuick
import "../theme"

// Flat button: fill step on hover, underline on active, 1px press offset.
// No frame: frames belong to containers.
Item {
    id: root

    property string text: ""
    property string icon: ""
    property bool active: false
    property bool hovered: false
    property bool pressed: false

    signal clicked()

    implicitWidth: root.icon !== "" ? 28 : Math.max(64, label.implicitWidth + 20)
    implicitHeight: 28

    Rectangle {
        anchors.fill: parent
        color: root.hovered || root.active ? Theme.raised : "transparent"

        Behavior on color {
            enabled: Theme.motion
            ColorAnimation { duration: Theme.animFast }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.border
        color: Theme.signal
        opacity: root.active ? 1 : 0

        Behavior on opacity {
            enabled: Theme.motion
            NumberAnimation { duration: Theme.animFast }
        }
    }

    PixelText {
        id: label

        anchors.centerIn: parent
        y: root.pressed ? 1 : 0
        visible: root.icon === ""
        text: root.text
        pixelSize: Theme.body
        bold: root.active
        color: Theme.text
        horizontalAlignment: Text.AlignHCenter
    }

    PixelIcon {
        anchors.centerIn: parent
        y: root.pressed ? 1 : 0
        visible: root.icon !== ""
        name: root.icon
        color: root.active ? Theme.signal : Theme.text
        accent: Theme.accent
        pixelSize: 2
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered = true
        onExited: {
            root.hovered = false;
            root.pressed = false;
        }
        onPressedChanged: root.pressed = pressed
        onClicked: root.clicked()
    }
}
