import QtQuick
import "../theme"

// Flat slider: label line above a 4px track, square 8px thumb. No frame.
Item {
    id: root

    property real value: 0
    property color color: Theme.accent
    property string label: ""
    property string icon: ""

    signal moved(real value)

    implicitHeight: 40

    function updateFromX(x: real): void {
        const next = Math.max(0, Math.min(1, x / Math.max(1, root.width)));
        root.moved(next);
    }

    Column {
        anchors.fill: parent
        spacing: Theme.s1

        Item {
            width: parent.width
            height: 16

            PixelIcon {
                id: iconItem

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                name: root.icon
                color: Theme.muted
                accent: root.color
                pixelSize: 2
                visible: root.icon !== ""
            }

            PixelText {
                anchors.left: iconItem.visible ? iconItem.right : parent.left
                anchors.leftMargin: iconItem.visible ? Theme.s2 : 0
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                pixelSize: Theme.micro
                color: Theme.muted
            }

            PixelText {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                text: Math.round(root.value * 100) + "%"
                family: Theme.monoFont
                pixelSize: Theme.micro
                color: Theme.text
                horizontalAlignment: Text.AlignRight
            }
        }

        Item {
            id: track

            width: parent.width
            height: 12

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: Theme.border
                color: Theme.alpha(Theme.line, 0.7)
            }

            Rectangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(parent.width * Math.max(0, Math.min(1, root.value)) / 2) * 2
                height: 6
                color: root.color
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(parent.width - width,
                    Math.round((parent.width - width) * Math.max(0, Math.min(1, root.value)))))
                width: 8
                height: 12
                color: Theme.text
                border.width: Theme.border
                border.color: Theme.ink
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.updateFromX(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                root.updateFromX(mouse.x);
        }
    }
}
