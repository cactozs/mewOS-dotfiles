import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"

// An always-mapped 1x1 layer surface whose only job is holding the Wayland
// idle inhibitor for caffeine. It cannot sit on the bar: the bar unmaps when
// Mod+P hides it or a fullscreen window takes the output, and caffeine has to
// keep the session awake in both cases.
PanelWindow {
    id: root

    anchors {
        top: true
        left: true
    }

    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:mew-idle"
    WlrLayershell.layer: WlrLayer.Background
    // Empty region: the 1px surface must never eat a click.
    mask: Region {}

    IdleInhibitor {
        window: root
        enabled: Caffeine.active
    }
}
