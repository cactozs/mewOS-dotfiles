import QtQuick
import "../theme"

// Panel header: title on the left, optional mono meta on the right, 2px rule
// underneath. Every popup uses this instead of a hand-built title row.
Item {
    id: root

    property string title: ""
    property string meta: ""
    property string icon: ""

    implicitHeight: 28

    PixelIcon {
        id: iconItem

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        visible: root.icon !== ""
        name: root.icon
        pixelSize: 2
    }

    PixelText {
        anchors.left: root.icon !== "" ? iconItem.right : parent.left
        anchors.leftMargin: root.icon !== "" ? Theme.s2 : 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        family: Theme.headingFont
        pixelSize: Theme.title
        bold: true
        color: Theme.text
    }

    PixelText {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: root.meta !== ""
        text: root.meta
        family: Theme.monoFont
        pixelSize: Theme.micro
        color: Theme.muted
    }

    Rule {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
    }
}
