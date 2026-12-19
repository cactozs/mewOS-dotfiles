pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Children of one menu entry. TrayMenuList loads it by URL, which keeps the
// tree nestable to any depth without a recursive QML type.
Item {
    id: root

    property var entry: null               // QsMenuEntry
    property int depth: 0

    signal activated()

    implicitWidth: list.implicitWidth
    implicitHeight: list.implicitHeight

    QsMenuOpener {
        id: opener
        menu: root.entry
    }

    TrayMenuList {
        id: list

        width: root.width
        menu: opener.children
        depth: root.depth
        onActivated: root.activated()
    }
}
