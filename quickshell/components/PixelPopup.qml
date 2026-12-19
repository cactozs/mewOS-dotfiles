import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"

// Floating panel above the bar: one plate, one 2px shadow, stepped corners,
// Esc to close. No textures over the content.
PanelWindow {
    id: root

    required property ShellScreen modelData

    property bool open: false
    property int panelWidth: 640
    // Fixed height, or `autoHeight: true` to grow with the top-anchored
    // children (childrenRect of the body). Nothing in such a panel may be
    // anchored to the bottom, or the measurement feeds itself.
    property int panelHeight: 480
    property bool autoHeight: false
    property string panelNamespace: "quickshell:mew-popup"
    property bool takeKeyboardFocus: true
    // Where the plate sits horizontally: centered (clock, launcher) or under
    // the bar button that opened it (quick settings).
    property string anchorSide: "center"          // center | left | right
    property int edgeMargin: Theme.barPadding
    // Left edge of the plate in screen coordinates, for popups that follow a
    // bar widget (tray menus). -1 uses anchorSide instead.
    property int anchorX: -1

    readonly property int plateX: {
        const wide = root.modelData.width;
        const edge = root.edgeMargin;
        const far = Math.max(edge, wide - root.panelWidth - edge);
        if (root.anchorX >= 0)
            return Math.min(Math.max(edge, root.anchorX), far);
        if (root.anchorSide === "left")
            return edge;
        if (root.anchorSide === "right")
            return far;
        return Math.max(0, Math.min(Math.round((wide - root.panelWidth) / 2), far));
    }

    default property alias content: body.data

    signal closeRequested()

    readonly property string screenName: root.modelData.name

    screen: root.modelData
    visible: root.open

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    implicitWidth: root.modelData.width
    implicitHeight: root.modelData.height
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: root.panelNamespace
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.open && root.takeKeyboardFocus
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
        anchors.fill: parent
        onClicked: root.closeRequested()
    }

    Item {
        id: surface

        // Frames of the reveal: the plate climbs the last 6px in two steps.
        property int rise: 0

        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.barHeight + Theme.s2
            - (Theme.motion ? surface.rise : 0)
        x: root.plateX
        width: root.panelWidth
        height: root.autoHeight
            ? Math.ceil(body.childrenRect.height) + Theme.s3 * 2
            : root.panelHeight

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        PixelPanel {
            anchors.fill: parent
            notch: Theme.notch
            borderWidth: Theme.border
            fillColor: Theme.plate
            borderColor: Theme.line
            showShadow: true
            shadowColor: Theme.shadow
            shadowOffset: Theme.border
        }

        // Water line along the bottom of the glass: the one aquarium cue every
        // panel shares. Sits inside the frame, under the 12px content margin.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Theme.border * 2
            height: Theme.border
            color: Theme.alpha(Theme.accent, 0.16)
        }

        Item {
            id: body

            anchors.fill: parent
            anchors.margins: Theme.s3
        }

        Item {
            anchors.fill: parent
            focus: root.open
            Keys.onEscapePressed: root.closeRequested()
        }

        SequentialAnimation {
            id: reveal

            PropertyAction { target: surface; property: "rise"; value: 6 }
            PauseAnimation { duration: 45 }
            PropertyAction { target: surface; property: "rise"; value: 2 }
            PauseAnimation { duration: 45 }
            PropertyAction { target: surface; property: "rise"; value: 0 }
        }
    }

    onOpenChanged: {
        if (!root.open || !Theme.motion) {
            surface.rise = 0;
            return;
        }
        surface.rise = 6;
        reveal.restart();
    }
}
