import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

// Invisible full-screen drop target on the bottom layer: drag an image from
// any file manager onto the desktop and it becomes the wallpaper.
PanelWindow {
    id: root

    required property ShellScreen modelData

    screen: modelData
    visible: true

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    implicitWidth: root.modelData.width
    implicitHeight: root.modelData.height
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:mew-wallpaper-drop"
    WlrLayershell.layer: WlrLayer.Bottom
    color: "transparent"

    function localPath(url: string): string {
        let path = String(url);
        if (path.startsWith("file://"))
            path = path.slice(7);
        try {
            path = decodeURIComponent(path);
        } catch (e) {
            // Keep the raw path if it is not valid percent-encoding.
        }
        return path;
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
        opacity: 0.35
        visible: drop.containsDrag
    }

    PixelPanel {
        anchors.centerIn: parent
        width: 360
        height: 64
        notch: Theme.notch
        borderWidth: Theme.border
        fillColor: Theme.plate
        borderColor: Theme.accent
        showShadow: true
        shadowColor: Theme.shadow
        shadowOffset: Theme.border
        visible: drop.containsDrag

        PixelText {
            anchors.fill: parent
            text: "отпусти — станет обоями"
            pixelSize: Theme.body
            color: Theme.text
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    DropArea {
        id: drop

        anchors.fill: parent

        onDropped: drop => {
            if (!drop.hasUrls)
                return;
            for (let i = 0; i < drop.urls.length; i++) {
                const path = root.localPath(drop.urls[i]);
                if (Wallpaper.isImage(path)) {
                    Wallpaper.apply(path, root.modelData.name);
                    return;
                }
            }
        }
    }
}
