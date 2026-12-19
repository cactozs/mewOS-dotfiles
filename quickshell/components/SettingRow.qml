import QtQuick
import "../theme"

// One-line setting: label on the left, 10px checkbox on the right. No frame.
// A checked box is a fill, not a border trick.
Item {
    id: root

    property string label: ""
    property string value: ""
    property string icon: ""
    property bool checked: false

    signal toggled()

    implicitHeight: Theme.rowH
    implicitWidth: 200

    Rectangle {
        anchors.fill: parent
        color: root.hovered ? Theme.raised : "transparent"

        Behavior on color {
            enabled: Theme.motion
            ColorAnimation { duration: Theme.animFast }
        }
    }

    PixelIcon {
        id: iconItem

        anchors.left: parent.left
        anchors.leftMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        visible: root.icon !== ""
        name: root.icon
        color: root.checked ? Theme.accent : Theme.muted
        accent: root.checked ? Theme.accent : Theme.muted
        pixelSize: 2
    }

    PixelText {
        anchors.left: root.icon !== "" ? iconItem.right : parent.left
        anchors.leftMargin: Theme.s2
        anchors.right: check.left
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        pixelSize: Theme.body
        color: root.checked ? Theme.text : Theme.muted
        elide: Text.ElideRight
    }

    PixelText {
        anchors.right: check.left
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        visible: root.value !== ""
        text: root.value
        family: Theme.monoFont
        pixelSize: Theme.micro
        color: Theme.muted
    }

    Rectangle {
        id: check

        anchors.right: parent.right
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        width: 10
        height: 10
        color: root.checked ? Theme.accent : "transparent"
        border.width: Theme.border
        border.color: root.checked ? Theme.accent : Theme.line

        Behavior on color {
            enabled: Theme.motion
            ColorAnimation { duration: Theme.animFast }
        }

        Rectangle {
            anchors.centerIn: parent
            width: 2
            height: 2
            color: Theme.ink
            visible: root.checked
        }
    }

    readonly property bool hovered: mouse.containsMouse

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
