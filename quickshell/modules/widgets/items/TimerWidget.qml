import QtQuick
import "../../../components"
import "../../../theme"
import ".."

// Countdown timer: preset length, play/pause, reset. Keeps its own state for
// the session; a disabled card border means it is being dragged, not timed.
Item {
    id: root

    anchors.fill: parent
    anchors.margins: Theme.s3

    property int presetMinutes: 25
    property real remainingMs: root.presetMinutes * 60000
    property bool running: false
    property real deadline: 0

    readonly property real totalMs: root.presetMinutes * 60000
    readonly property bool done: root.remainingMs <= 0

    function display(ms: real): string {
        const total = Math.max(0, Math.ceil(ms / 1000));
        const m = Math.floor(total / 60);
        const s = total % 60;
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
    }

    function toggle(): void {
        if (root.running) {
            root.remainingMs = Math.max(0, root.deadline - Date.now());
            root.running = false;
            return;
        }
        if (root.remainingMs <= 0)
            root.remainingMs = root.totalMs;
        root.deadline = Date.now() + root.remainingMs;
        root.running = true;
    }

    function reset(): void {
        root.running = false;
        root.remainingMs = root.totalMs;
    }

    function cyclePreset(): void {
        const presets = [5, 15, 25, 45];
        const at = presets.indexOf(root.presetMinutes);
        root.presetMinutes = presets[(at + 1) % presets.length];
        root.running = false;
        root.remainingMs = root.totalMs;
    }

    Timer {
        interval: 200
        repeat: true
        running: root.running
        onTriggered: {
            const left = root.deadline - Date.now();
            if (left <= 0) {
                root.remainingMs = 0;
                root.running = false;
            } else {
                root.remainingMs = left;
            }
        }
    }

    Column {
        anchors.centerIn: parent
        width: parent.width
        spacing: Theme.s2

        PixelText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.display(root.remainingMs)
            family: Theme.displayFont
            pixelSize: Theme.hero
            color: root.done ? Theme.alert : Theme.clockColor
            shadow: true
            shadowColor: Theme.shadow
            shadowOffset: Theme.unit
        }

        MeterBar {
            width: parent.width
            height: 6
            value: root.totalMs > 0 ? root.remainingMs / root.totalMs : 0
            color: root.done ? Theme.alert : Theme.accent
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.s2

            PixelButton {
                width: 28
                height: 28
                icon: root.running ? "pause" : "play"
                onClicked: root.toggle()
            }

            PixelButton {
                width: 28
                height: 28
                icon: "restart"
                onClicked: root.reset()
            }

            PixelButton {
                width: 84
                height: 28
                text: root.presetMinutes + " мин"
                onClicked: root.cyclePreset()
            }
        }
    }
}
