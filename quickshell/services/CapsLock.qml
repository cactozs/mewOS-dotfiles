pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Caps Lock state from the kernel LED nodes. Niri has no caps event.
Singleton {
    id: root

    property bool capsOn: false
    property bool hasRead: false
    property var ledPaths: []

    function evalLeds(): void {
        let on = false;
        for (let i = 0; i < ledViews.count; i++) {
            const view = ledViews.objectAt(i);
            if (view && parseInt(view.text().trim()) > 0) {
                on = true;
                break;
            }
        }
        if (!root.hasRead) {
            root.capsOn = on;
            return;
        }
        if (on === root.capsOn)
            return;
        root.capsOn = on;
        Osd.show("caps", -1, on ? "капс вкл" : "капс выкл");
    }

    Process {
        id: ledProbe

        command: ["sh", "-c", "printf '%s\\n' /sys/class/leds/*::capslock/brightness"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.ledPaths = text.split("\n")
                    .filter(p => p !== "" && !p.includes("*"));
            }
        }
    }

    Instantiator {
        id: ledViews

        model: root.ledPaths

        FileView {
            required property string modelData

            path: modelData
            preload: false
            blockAllReads: true
            printErrors: false

            onTextChanged: root.evalLeds()
        }
    }

    Timer {
        id: initialReadTimer
        interval: 300
        onTriggered: root.hasRead = true
    }

    Timer {
        interval: 500
        repeat: true
        running: true
        onTriggered: {
            for (let i = 0; i < ledViews.count; i++)
                ledViews.objectAt(i)?.reload();
            if (!root.hasRead)
                initialReadTimer.restart();
        }
    }
}
