import QtQuick
import "../theme"

// Animated pixel sprite. Frames are arrays of equal-length strings; palette
// maps each character to a color. The timer runs at 4-8 fps on purpose.
Item {
    id: root

    property var frames: []
    property var palette: ({})
    property int frame: 0
    property int pixelSize: 2
    property bool animated: true
    property int fps: 5

    readonly property var grid: root.frames.length > 0
        ? root.frames[Math.max(0, Math.min(root.frames.length - 1, root.frame))]
        : []
    readonly property int cols: root.grid.length > 0 ? root.grid[0].length : 0
    readonly property int rows: root.grid.length

    implicitWidth: root.cols * root.pixelSize
    implicitHeight: root.rows * root.pixelSize

    function colorFor(ch: string): color {
        return root.palette[ch] ?? "transparent";
    }

    Canvas {
        id: canvas

        anchors.centerIn: parent
        width: root.implicitWidth
        height: root.implicitHeight
        antialiasing: false
        renderTarget: Canvas.Image

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const s = root.pixelSize;
            const data = root.grid;
            for (let y = 0; y < data.length; y++) {
                const row = data[y];
                for (let x = 0; x < row.length; x++) {
                    const ch = row[x];
                    if (ch === "." || ch === " ")
                        continue;
                    ctx.fillStyle = root.colorFor(ch);
                    ctx.fillRect(x * s, y * s, s, s);
                }
            }
        }
    }

    Timer {
        interval: Math.max(80, Math.round(1000 / Math.max(1, root.fps)))
        repeat: true
        running: root.animated && root.frames.length > 1 && Theme.motion
        onTriggered: root.frame = (root.frame + 1) % root.frames.length
    }

    onFrameChanged: canvas.requestPaint()
    onFramesChanged: {
        root.frame = 0;
        canvas.requestPaint();
    }
    onPaletteChanged: canvas.requestPaint()
    onPixelSizeChanged: canvas.requestPaint()
}
