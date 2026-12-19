import QtQuick
import "../../components"
import "../../theme"

// Bare 24px bar control: icon only, hover is a fill step, active is a 2px
// signal underline. No frame.
Item {
    id: root

    signal clicked()

    property string icon: "paw"
    property bool active: false
    property bool hovered: false
    property bool pressed: false
    property color tint: Theme.text

    implicitWidth: Theme.control
    implicitHeight: Theme.control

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

    PixelIcon {
        anchors.centerIn: parent
        y: root.pressed ? 1 : 0
        name: root.icon
        color: root.active ? Theme.signal : root.tint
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
