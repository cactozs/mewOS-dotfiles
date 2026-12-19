import QtQuick
import "../../components"
import "../../theme"

// A 56x24 tank in the bar: 2px water line, sand, one weed, one fish.
// Bubbles stay inside the glass.
Item {
    id: root

    property string variant: "gold"

    // The tank moves on one 5 fps tick in whole 2 px steps. Smooth tweens kept
    // the bar repainting at display refresh rate the whole time (~15% CPU).
    readonly property int stepMs: 200
    readonly property int bubbleMs: 1600
    property int fishX: 36
    property int dir: -1 // -1 left, 1 right
    property int elapsed: 0

    implicitWidth: 56
    implicitHeight: Theme.control
    clip: true

    function step(): void {
        root.elapsed += root.stepMs;
        const next = root.fishX + root.dir * 2;
        if (next < 4) {
            root.fishX = 4;
            root.dir = 1;
        } else if (next > 36) {
            root.fishX = 36;
            root.dir = -1;
        } else {
            root.fishX = next;
        }
    }

    // -1 until the bubble's start delay has passed, then its position in the cycle.
    function bubblePhase(delay: int): int {
        const t = root.elapsed - delay;
        return t < 0 ? -1 : t % root.bubbleMs;
    }

    function bubbleY(delay: int): int {
        const phase = root.bubblePhase(delay);
        return phase < 0 ? 16 : 16 - 2 * Math.min(5, Math.floor(phase / 267));
    }

    function bubbleOpacity(delay: int): real {
        const phase = root.bubblePhase(delay);
        if (phase < 0 || phase >= 1335)
            return 0;
        return phase < 267 ? 0.4 : 0.8;
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.canvas
        border.width: Theme.border
        border.color: Theme.line
    }

    // Water surface.
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.border
        height: Theme.border
        color: Theme.alpha(Theme.accent, 0.45)
    }

    // Sand bed, one shade darker than the glass so the fish has a floor.
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.border
        height: 4
        color: Theme.alpha(Theme.signal, 0.22)
    }

    Rectangle {
        x: 5
        y: root.height - Theme.border - 6
        width: 6
        height: 2
        color: Theme.alpha(Theme.signal, 0.45)
    }

    // Weed: three stacked segments, lighter at the tip.
    Rectangle {
        x: 7
        y: 15
        width: 2
        height: 4
        color: Theme.alpha(Theme.cool, 0.55)
    }

    Rectangle {
        x: 5
        y: 13
        width: 2
        height: 3
        color: Theme.alpha(Theme.cool, 0.4)
    }

    Rectangle {
        x: 7
        y: 11
        width: 2
        height: 3
        color: Theme.alpha(Theme.cool, 0.25)
    }

    FishSprite {
        x: root.fishX
        y: 6
        pixelSize: 2
        variant: root.variant
        flip: root.dir === 1
        fps: 5
    }

    Timer {
        interval: root.stepMs
        repeat: true
        running: Theme.motion
        onTriggered: root.step()
    }

    Repeater {
        model: [
            { x: 44, delay: 0 },
            { x: 48, delay: 900 }
        ]

        Rectangle {
            id: bubble

            required property var modelData

            width: 2
            height: 2
            x: modelData.x
            y: root.bubbleY(modelData.delay)
            color: Theme.alpha(Theme.cool, 0.7)
            opacity: root.bubbleOpacity(modelData.delay)
        }
    }
}
