pragma ComponentBehavior: Bound

import QtQuick
import "../../theme"

// One level of a DBusMenu tree. Submenus unfold in place under their parent
// instead of opening a second plate, so a menu always stays one surface.
Column {
    id: root

    property var menu: null                // ObjectModel of QsMenuEntry
    property int depth: 0

    // An action fired: the whole menu closes.
    signal activated()

    spacing: 0

    Repeater {
        model: root.menu

        Column {
            id: holder

            required property var modelData

            property bool expanded: false

            width: root.width
            spacing: 0

            TrayMenuRow {
                width: holder.width
                visible: !holder.modelData.isSeparator
                height: visible ? Theme.rowH : 0
                entry: holder.modelData
                indent: root.depth
                expanded: holder.expanded
                onActivated: root.activated()
                onExpandRequested: holder.expanded = !holder.expanded
            }

            // Separator: the dotted pixel line from STYLE.md 7.9.
            Item {
                width: holder.width
                visible: holder.modelData.isSeparator
                height: visible ? Theme.s2 : 0

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.s2
                    spacing: Theme.s1

                    Repeater {
                        model: Math.max(0, Math.floor(
                            (holder.width - Theme.s3) / (Theme.s1 + 2)))

                        Rectangle {
                            width: 2
                            height: 2
                            color: Theme.line
                        }
                    }
                }
            }

            Loader {
                id: subtree

                width: holder.width
                active: holder.expanded && holder.modelData.hasChildren
                source: active ? Qt.resolvedUrl("TrayMenuSub.qml") : ""

                onLoaded: {
                    item.entry = holder.modelData;
                    item.depth = root.depth + 1;
                    item.activated.connect(() => root.activated());
                }
            }
        }
    }
}
