import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import "../../components"
import "../../theme"

// Tray context menu in the shell's own grammar: one plate above the bar,
// aligned to the icon that opened it, rows built straight from the item's
// DBusMenu. It replaces the native Qt menu so tray items look like the rest
// of the panels (STYLE.md 7.9).
PixelPopup {
    id: root

    // The tray item whose menu is shown, or null when the menu is closed.
    property SystemTrayItem item: null
    // Left edge of the plate in screen coordinates, from the tray icon.
    property int iconX: 0

    readonly property int maxWidth: Math.min(360, Math.round(root.modelData.width * 0.4))
    readonly property int minWidth: 200
    readonly property int maxHeight: Math.min(560, Math.round(root.modelData.height * 0.6))
    readonly property int chrome: (Theme.s3 + Theme.border) * 2

    signal dismissed()

    open: root.item !== null
    anchorX: root.iconX
    panelWidth: Math.min(root.maxWidth,
        Math.max(root.minWidth, list.implicitWidth + root.chrome))
    panelHeight: Math.min(root.maxHeight, list.implicitHeight + root.chrome)

    onCloseRequested: root.dismissed()

    QsMenuOpener {
        id: opener
        menu: root.item !== null ? root.item.menu : null
    }

    Flickable {
        id: scroller

        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: list.implicitHeight
        boundsBehavior: Flickable.StopAtBounds

        TrayMenuList {
            id: list

            width: scroller.width
            menu: opener.children
            onActivated: root.dismissed()
        }
    }
}
