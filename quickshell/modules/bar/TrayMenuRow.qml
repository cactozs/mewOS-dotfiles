pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../components"
import "../../theme"

// One row of a tray menu. Checkable entries get the shell's checkbox square,
// submenu parents a pixel arrow, and a disabled entry fades to Theme.disabled.
Item {
    id: root

    required property var entry            // QsMenuEntry
    property int indent: 0
    property bool expanded: false

    readonly property bool hovered: mouse.containsMouse
    readonly property bool usable: root.entry.enabled
    readonly property bool checkable: root.entry.buttonType !== QsMenuButtonType.None
    readonly property bool checked: root.checkable && root.entry.checkState === Qt.Checked
    readonly property bool hasChildren: root.entry.hasChildren

    // DBusMenu labels carry markup (`<u>C</u>onnect`) and HTML entities.
    readonly property string label: String(root.entry.text)
        .replace(/<[^>]*>/g, "")
        .replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">")
        .replace(/&quot;/g, "\"").replace(/&#0?39;/g, "'").replace(/&nbsp;/g, " ")

    readonly property int markerWidth: 12
    readonly property int arrowWidth: 12
    readonly property int textLeft: Theme.s2 + root.indent * Theme.s3
        + root.markerWidth + Theme.s2

    signal activated()
    signal expandRequested()

    implicitHeight: Theme.rowH
    implicitWidth: root.textLeft + labelItem.implicitWidth
        + (root.hasChildren ? root.arrowWidth + Theme.s1 : 0) + Theme.s2

    Rectangle {
        anchors.fill: parent
        color: root.hovered && root.usable ? Theme.raised : "transparent"
    }

    // Open submenu: the same 2px accent marker PanelRow uses for "current".
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: Theme.border
        color: Theme.accent
        visible: root.expanded
    }

    Rectangle {
        id: box

        anchors.left: parent.left
        anchors.leftMargin: Theme.s2 + root.indent * Theme.s3
        anchors.verticalCenter: parent.verticalCenter
        width: root.markerWidth
        height: root.markerWidth
        color: root.checked ? Theme.accent : "transparent"
        border.width: Theme.border
        border.color: !root.checkable ? "transparent"
            : root.checked ? Theme.accent : Theme.line

        PixelIcon {
            anchors.centerIn: parent
            visible: root.checked
            name: "check"
            color: Theme.ink
            accent: Theme.ink
            pixelSize: 1
        }
    }

    PixelText {
        id: labelItem

        anchors.left: box.right
        anchors.leftMargin: Theme.s2
        anchors.right: arrow.visible ? arrow.left : parent.right
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        pixelSize: Theme.body
        color: root.usable ? Theme.text : Theme.disabled
        bold: root.hasChildren
        elide: Text.ElideRight
    }

    PixelIcon {
        id: arrow

        anchors.right: parent.right
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        visible: root.hasChildren
        name: "arrowRight"
        color: root.usable ? Theme.muted : Theme.disabled
        accent: root.usable ? Theme.muted : Theme.disabled
        pixelSize: 1
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton

        onClicked: {
            if (!root.usable)
                return;
            if (root.hasChildren) {
                root.expandRequested();
                return;
            }
            root.entry.triggered();
            root.activated();
        }
    }
}
