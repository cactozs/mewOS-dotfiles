pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../../theme"

// Tray icons are bare 24px controls with a hover fill. Left click activates,
// middle click is secondaryActivate, right click opens the item's DBusMenu as
// the shell's own pixel menu, above the bar.
Row {
    id: root

    required property ShellScreen screen

    property SystemTrayItem menuItem: null
    property int menuX: 0

    spacing: Theme.s1

    TrayMenu {
        modelData: root.screen
        item: root.menuItem
        iconX: root.menuX
        onDismissed: root.menuItem = null
    }

    function toggleMenu(trayItem: SystemTrayItem, x: real): void {
        if (root.menuItem === trayItem) {
            root.menuItem = null;
            return;
        }
        root.menuItem = trayItem;
        root.menuX = Math.round(x);
    }

    Repeater {
        model: SystemTray.items

        Item {
            id: item

            required property SystemTrayItem modelData
            property bool hovered: false

            width: Theme.control
            height: Theme.control

            Rectangle {
                anchors.fill: parent
                color: item.hovered ? Theme.raised : "transparent"

                Behavior on color {
                    enabled: Theme.motion
                    ColorAnimation { duration: Theme.animFast }
                }
            }

            IconImage {
                anchors.centerIn: parent
                source: item.modelData.icon
                implicitSize: 16
                backer.smooth: false
                backer.mipmap: false
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

                onEntered: item.hovered = true
                onExited: item.hovered = false

                onClicked: mouse => {
                    const trayItem = item.modelData;
                    const iconX = item.mapToItem(null, 0, 0).x;

                    if (mouse.button === Qt.MiddleButton) {
                        trayItem.secondaryActivate();
                        return;
                    }
                    if (mouse.button === Qt.RightButton) {
                        // No DBusMenu means the item's context action is its
                        // secondary activate (nm-applet and friends).
                        if (trayItem.hasMenu)
                            root.toggleMenu(trayItem, iconX);
                        else
                            trayItem.secondaryActivate();
                        return;
                    }
                    if (mouse.button === Qt.LeftButton) {
                        if (trayItem.onlyMenu && trayItem.hasMenu)
                            root.toggleMenu(trayItem, iconX);
                        else
                            trayItem.activate();
                    }
                }
            }
        }
    }
}
