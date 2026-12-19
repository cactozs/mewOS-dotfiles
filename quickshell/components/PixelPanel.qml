import QtQuick
import "../theme"

// Flat pixel plate: 2px border, optional square notch and a hard 2px shadow.
// Frames are for containers only; controls use plain fills.
Item {
    id: root

    default property alias content: contentItem.data

    property color fillColor: Theme.plate
    property color borderColor: Theme.line
    property color shadowColor: Theme.shadow
    property int shadowOffset: 2
    property bool showShadow: false
    property int borderWidth: 2
    property int notch: 0
    property int padding: 0

    Item {
        id: contentItem

        anchors.fill: parent
        anchors.margins: root.padding
    }

    Canvas {
        id: canvas

        anchors.fill: parent
        antialiasing: false
        z: -1

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (root.width < 2 || root.height < 2)
                return;

            const w = Math.round(root.width);
            const h = Math.round(root.height);
            const b = root.borderWidth;
            const n = Math.max(0, Math.min(root.notch, Math.floor(Math.min(w, h) / 2)));

            function path(x, y, pw, ph, pn) {
                ctx.beginPath();
                ctx.moveTo(x + pn, y);
                ctx.lineTo(x + pw - pn, y);
                ctx.lineTo(x + pw - pn, y + pn);
                ctx.lineTo(x + pw, y + pn);
                ctx.lineTo(x + pw, y + ph - pn);
                ctx.lineTo(x + pw - pn, y + ph - pn);
                ctx.lineTo(x + pw - pn, y + ph);
                ctx.lineTo(x + pn, y + ph);
                ctx.lineTo(x + pn, y + ph - pn);
                ctx.lineTo(x, y + ph - pn);
                ctx.lineTo(x, y + pn);
                ctx.lineTo(x + pn, y + pn);
                ctx.closePath();
            }

            if (root.showShadow) {
                ctx.fillStyle = root.shadowColor;
                path(root.shadowOffset, root.shadowOffset, w, h, n);
                ctx.fill();
            }

            ctx.fillStyle = root.borderColor;
            path(0, 0, w, h, n);
            ctx.fill();

            ctx.fillStyle = root.fillColor;
            path(b, b, w - b * 2, h - b * 2, Math.max(0, n - b));
            ctx.fill();
        }
    }

    onFillColorChanged: canvas.requestPaint()
    onBorderColorChanged: canvas.requestPaint()
    onShadowColorChanged: canvas.requestPaint()
    onShadowOffsetChanged: canvas.requestPaint()
    onShowShadowChanged: canvas.requestPaint()
    onBorderWidthChanged: canvas.requestPaint()
    onNotchChanged: canvas.requestPaint()
}
