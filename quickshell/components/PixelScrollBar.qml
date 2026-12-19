import QtQuick
import "../theme"

// Slim 2px scrollbar for a ListView/GridView/Flickable. The caller anchors it
// to the top-right of the view; height follows the visible fraction. The thumb
// can be dragged (with a wider invisible hit area to the left).
Item {
    id: root

    property var flickable: null
    property bool dragging: false

    readonly property bool active: root.flickable !== null
        && root.flickable.contentHeight > root.flickable.height + 1

    readonly property real thumbHeight: root.active
        ? Math.max(24, Math.round(root.flickable.height * root.flickable.height
            / root.flickable.contentHeight))
        : 0

    visible: root.active
    width: Theme.border
    height: root.thumbHeight
    y: {
        if (!root.active)
            return 0;
        const span = Math.max(1, root.flickable.contentHeight - root.flickable.height);
        const maxY = root.flickable.height - root.height;
        return Math.max(0, Math.min(maxY, Math.round(root.flickable.contentY / span * maxY)));
    }
    z: 10

    Rectangle {
        anchors.fill: parent
        color: root.dragging ? Theme.accent : Theme.line
    }

    MouseArea {
        id: hit

        anchors.fill: parent
        anchors.leftMargin: -Theme.s2
        acceptedButtons: Qt.LeftButton
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        property real pressSceneY: 0
        property real pressThumbY: 0

        function sceneY(mouseY: real): real {
            return hit.mapToItem(null, 0, mouseY).y;
        }

        onPressed: (mouse) => {
            if (!root.active)
                return;
            root.dragging = true;
            pressSceneY = sceneY(mouse.y);
            pressThumbY = root.y;
        }
        onPositionChanged: (mouse) => {
            if (!root.dragging || !root.flickable)
                return;
            const flick = root.flickable;
            const maxY = Math.max(1, flick.height - root.height);
            const span = Math.max(1, flick.contentHeight - flick.height);
            const targetY = Math.max(0, Math.min(maxY,
                pressThumbY + sceneY(mouse.y) - pressSceneY));
            flick.contentY = flick.originY + targetY / maxY * span;
        }
        onReleased: root.dragging = false
        onCanceled: root.dragging = false
    }
}
