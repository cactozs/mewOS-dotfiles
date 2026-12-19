import QtQuick
import "../theme"

// Flat action/state row. Used by power menu, notifications and any list that
// is not a settings toggle. No frame: hover is a fill step, selection is a
// 2px marker on the left.
Item {
    id: root

    property string label: ""
    property string value: ""
    property string icon: ""
    property bool marked: false
    property bool danger: false
    property int rowHeight: Theme.rowH

    signal clicked()

    implicitHeight: root.rowHeight
    implicitWidth: 200

    Rectangle {
        anchors.fill: parent
        color: root.hovered ? Theme.raised : "transparent"

        Behavior on color {
            enabled: Theme.motion
            ColorAnimation { duration: Theme.animFast }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: Theme.border
        color: root.danger ? Theme.alert : Theme.accent
        visible: root.marked
    }

    PixelIcon {
        id: iconItem

        anchors.left: parent.left
        anchors.leftMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        visible: root.icon !== ""
        name: root.icon
        color: root.danger ? Theme.alert : Theme.muted
        accent: root.danger ? Theme.alert : Theme.accent
        pixelSize: 2
    }

    PixelText {
        id: labelItem

        anchors.left: root.icon !== "" ? iconItem.right : parent.left
        anchors.leftMargin: Theme.s2
        anchors.right: valueItem.left
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        pixelSize: Theme.body
        bold: root.marked
        color: root.danger ? Theme.alert : Theme.text
        elide: Text.ElideRight
    }

    PixelText {
        id: valueItem

        anchors.right: parent.right
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, parent.width * 0.5)
        visible: root.value !== ""
        text: root.value
        family: Theme.monoFont
        pixelSize: Theme.micro
        color: Theme.muted
        elide: Text.ElideMiddle
    }

    readonly property bool hovered: mouse.containsMouse

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
