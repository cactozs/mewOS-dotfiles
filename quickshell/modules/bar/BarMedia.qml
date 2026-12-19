import QtQuick
import "../../components"
import "../../services"
import "../../theme"

// Now playing in the bar: one quiet line next to the status cluster. Click
// plays/pauses, the wheel skips tracks. The bar decides when it is visible
// (wide enough and a player has a track).
Item {
    id: root

    property bool hovered: false

    implicitWidth: 162
    implicitHeight: Theme.control

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: -Theme.s1
        anchors.rightMargin: -Theme.s1
        color: root.hovered ? Theme.raised : "transparent"

        Behavior on color {
            enabled: Theme.motion
            ColorAnimation { duration: Theme.animFast }
        }
    }

    PixelIcon {
        id: icon

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        name: "music"
        color: Media.playing ? Theme.accent : Theme.muted
        accent: Theme.accent
        pixelSize: 2
    }

    PixelText {
        anchors.left: icon.right
        anchors.leftMargin: Theme.s2
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: Media.title !== "" ? Media.title : Media.subtitle
        pixelSize: Theme.micro
        color: Media.playing ? Theme.text : Theme.muted
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: Media.togglePlaying()
        onWheel: wheel => {
            if (wheel.angleDelta.y > 0)
                Media.next();
            else
                Media.previous();
        }
    }
}
