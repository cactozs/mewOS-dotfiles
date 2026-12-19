import QtQuick
import "../theme"

// Read-only row: a label and a mono value that can be selected by eye, not by
// click. Used where a PanelRow would promise an action that does not exist.
Item {
    id: root

    property string label: ""
    property string value: ""
    property string icon: ""

    implicitHeight: Theme.rowH
    implicitWidth: 200

    PixelIcon {
        id: iconItem

        anchors.left: parent.left
        anchors.leftMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        visible: root.icon !== ""
        name: root.icon
        color: Theme.muted
        accent: Theme.muted
        pixelSize: 2
    }

    PixelText {
        id: labelItem

        anchors.left: iconItem.visible ? iconItem.right : parent.left
        anchors.leftMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, parent.width * 0.5)
        text: root.label
        pixelSize: Theme.body
        color: Theme.text
    }

    PixelText {
        anchors.left: labelItem.right
        anchors.leftMargin: Theme.s2
        anchors.right: parent.right
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        text: root.value
        family: Theme.monoFont
        pixelSize: Theme.micro
        color: Theme.muted
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideMiddle
    }
}
