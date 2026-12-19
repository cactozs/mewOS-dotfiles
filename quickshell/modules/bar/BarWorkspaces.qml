import QtQuick
import Quickshell
import "../../components"
import "../../services"
import "../../theme"

// Workspace numbers as flat 24px blocks. Active is a signal fill, occupied a
// step up, empty stays water. Nothing has a border.
Row {
    id: root

    property string screenName: ""

    spacing: Theme.s1

    Repeater {
        model: Compositor.workspacesFor(root.screenName)

        Item {
            id: chip

            required property var modelData

            readonly property bool active: modelData.is_focused
            readonly property bool occupied: modelData.active_window_id !== null
            property bool hovered: false

            width: Theme.control
            height: Theme.control

            Rectangle {
                anchors.fill: parent
                color: chip.active ? Theme.signal
                    : chip.hovered || chip.occupied ? Theme.raised
                    : "transparent"

                Behavior on color {
                    enabled: Theme.motion
                    ColorAnimation { duration: Theme.animFast }
                }
            }

            PixelText {
                anchors.centerIn: parent
                text: String(chip.modelData.idx)
                family: Theme.monoFont
                pixelSize: Theme.micro
                bold: chip.active
                color: chip.active ? Theme.ink
                    : chip.occupied ? Theme.text
                    : Theme.muted
                horizontalAlignment: Text.AlignHCenter
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: chip.hovered = true
                onExited: chip.hovered = false
                onClicked: Compositor.focusWorkspace(chip.modelData.idx, root.screenName)
            }
        }
    }
}
