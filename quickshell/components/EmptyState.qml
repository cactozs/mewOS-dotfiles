import QtQuick
import "../theme"

// Centered empty state: one pixel glyph, a short line, and a quieter hint.
// Every list that can be empty uses this instead of a lone grey sentence, so
// the voice of the shell (lowercase, cat-adjacent, never scolding) shows up
// exactly where the user is stuck.
Item {
    id: root

    property string icon: "fish"
    property string title: ""
    property string hint: ""

    implicitWidth: 280
    implicitHeight: col.implicitHeight

    Column {
        id: col

        anchors.centerIn: parent
        spacing: Theme.s2

        PixelIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: root.icon
            pixelSize: 3
            color: Theme.disabled
            accent: Theme.muted
            dark: Theme.disabled
        }

        PixelText {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, root.implicitWidth)
            text: root.title
            pixelSize: Theme.body
            color: Theme.muted
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }

        PixelText {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, root.implicitWidth)
            visible: root.hint !== ""
            text: root.hint
            family: Theme.monoFont
            pixelSize: Theme.micro
            color: Theme.disabled
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }
    }
}
