pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick

// One transient OSD shared by volume, brightness, mic, caps and layout.
// It appears above the bar on the focused output.
Singleton {
    id: root

    property string kind: "volume"
    property real value: 0
    property string label: ""
    property bool shown: false
    property string screen: ""

    function show(kind: string, value: real, label: string, screen): void {
        root.kind = kind;
        root.value = value;
        root.label = label;
        root.screen = screen && screen !== "" ? screen : Compositor.focusedOutput;
        root.shown = true;
        hideTimer.restart();
    }

    function hide(): void {
        root.shown = false;
    }

    Timer {
        id: hideTimer
        interval: 1300
        onTriggered: root.shown = false
    }
}
