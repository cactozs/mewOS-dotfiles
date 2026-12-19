import QtQuick
import "../theme"

// One grouped block on a settings page: a raised plate, a mono caption and
// flat rows inside. Cards are containers, so they keep the frame; the rows
// themselves stay fill-only.
Item {
    id: root

    property string title: ""
    property string note: ""
    default property alias content: body.data

    implicitWidth: 400
    implicitHeight: column.implicitHeight + Theme.s2 * 2

    PixelPanel {
        anchors.fill: parent
        fillColor: Theme.raised
        borderColor: Theme.alpha(Theme.line, 0.55)
        borderWidth: Theme.border
        notch: Theme.notch
    }

    Column {
        id: column

        x: Theme.s2
        y: Theme.s2
        width: root.width - Theme.s2 * 2
        spacing: Theme.s1

        PixelText {
            width: parent.width
            visible: root.title !== ""
            text: root.title
            family: Theme.monoFont
            pixelSize: Theme.micro
            color: Theme.muted
        }

        PixelText {
            width: parent.width
            visible: root.note !== ""
            text: root.note
            pixelSize: Theme.micro
            color: Theme.disabled
            wrapMode: Text.Wrap
        }

        Column {
            id: body

            width: parent.width
            spacing: 0
        }
    }
}
