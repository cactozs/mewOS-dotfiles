import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

// Bottom-right toasts built from the same row as the notification center.
PanelWindow {
    id: root

    readonly property bool centerOpen: Panels.notificationsScreen !== ""

    visible: (Notifs.popups.length > 0 || cards.implicitHeight > 0.5)
        && !centerOpen && !LockAuth.locked
    // Follow the compositor's focused output, with a fallback for the first
    // frames before any focus event has arrived.
    screen: Quickshell.screens.find(s => s.name === Compositor.focusedOutput)
        ?? Quickshell.screens[0] ?? null

    anchors {
        top: true
        right: true
    }
    margins.top: 10
    margins.right: 10

    implicitWidth: 348
    implicitHeight: Math.max(1, cards.implicitHeight + 8)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:mew-notif-toasts"
    WlrLayershell.layer: WlrLayer.Overlay

    mask: Region { item: cards }

    // A hidden window (notification center open, screen locked) cannot keep
    // the pointer hovering a toast, or it would never expire.
    onVisibleChanged: {
        if (!visible) {
            for (const n of Notifs.popups)
                n.hovered = false;
        }
    }

    Column {
        id: cards

        width: 340
        x: 4
        y: 4
        spacing: Theme.s2

        Repeater {
            model: Notifs.popups

            Item {
                id: wrap

                required property var modelData

                width: cards.width
                height: rowItem.implicitHeight + Theme.border * 2
                // Toasts arrive in two frames instead of popping: the plate
                // blooms from a quarter opacity, then settles.
                opacity: 0

                SequentialAnimation {
                    id: appear

                    PropertyAction { target: wrap; property: "opacity"; value: 0.3 }
                    PauseAnimation { duration: 45 }
                    PropertyAction { target: wrap; property: "opacity"; value: 1 }
                }

                Component.onCompleted: {
                    if (Theme.motion)
                        appear.restart();
                    else
                        wrap.opacity = 1;
                }

                // Reading a long toast should not lose it: the countdown
                // stops while the pointer sits on the card.
                Connections {
                    target: rowItem

                    function onHoveredChanged(): void {
                        wrap.modelData.hovered = rowItem.hovered;
                    }
                }

                PixelPanel {
                    id: card

                    anchors.fill: parent
                    notch: Theme.notch
                    borderWidth: Theme.border
                    padding: Theme.border
                    fillColor: Theme.plate
                    borderColor: modelData.critical ? Theme.alert : Theme.line
                    showShadow: true
                    shadowColor: Theme.shadow
                    shadowOffset: Theme.border

                    NotifRow {
                        id: rowItem

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        notification: modelData
                        onDismissed: Notifs.dismiss(modelData)
                    }
                }
            }
        }
    }
}
