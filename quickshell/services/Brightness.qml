pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Backlight polling. brightnessctl has no change signal, so one small read a
// second is cheaper than wrapping every keybind.
Singleton {
    id: root

    property real percent: 0
    property bool available: false
    property bool hasRead: false
    property bool dirty: false

    function refresh(): void {
        if (proc.running) {
            root.dirty = true;
            return;
        }
        proc.running = true;
    }

    function setPercent(value: real): void {
        const clamped = Math.max(1, Math.min(100, Math.round(value)));
        Quickshell.execDetached(["brightnessctl", "set", clamped + "%"]);
        root.percent = clamped;
        root.available = true;
        Osd.show("brightness", clamped / 100, clamped + "%");
    }

    Process {
        id: proc

        command: ["brightnessctl", "-m"]

        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim();
                if (line === "") {
                    root.available = false;
                    return;
                }
                const parts = line.split(",");
                if (parts.length < 4)
                    return;
                const value = parseFloat(parts[3].replace("%", ""));
                if (!Number.isFinite(value))
                    return;
                root.available = true;
                if (!root.hasRead) {
                    root.percent = value;
                    root.hasRead = true;
                    return;
                }
                if (Math.abs(value - root.percent) < 0.5)
                    return;
                root.percent = value;
                Osd.show("brightness", value / 100, Math.round(value) + "%");
            }
        }

        onExited: {
            if (!root.dirty)
                return;
            root.dirty = false;
            root.refresh();
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: root.refresh()
}
