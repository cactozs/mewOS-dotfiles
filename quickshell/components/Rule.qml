import QtQuick
import "../theme"

// 2px hairline used to separate sections. This is the only divider in the
// shell: no nested boxes, just rules between groups.
Rectangle {
    id: root

    property bool vertical: false

    implicitHeight: root.vertical ? 1 : Theme.border
    implicitWidth: root.vertical ? Theme.border : 1
    color: Theme.line
}
