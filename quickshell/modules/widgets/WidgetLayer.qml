import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../components"
import "../../services"
import "../../theme"
import "."

// Desktop widget surface on the bottom layer: sits above the wallpaper and
// under every window. Only the widget cards take input (mask), the rest of
// the desktop still gets clicks. Dragging shows the 8px grid and the snapped
// destination outline.
PanelWindow {
    id: root

    required property ShellScreen modelData

    readonly property string screenName: root.modelData.name
    readonly property int screenW: root.modelData.width
    readonly property int screenH: root.modelData.height

    property bool dragging: false
    property var preview: ({ x: 0, y: 0, w: 0, h: 0 })

    screen: root.modelData
    visible: DesktopWidgets.shown

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    implicitWidth: root.modelData.width
    implicitHeight: root.modelData.height
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:mew-widgets"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {
        Region {
            x: clockFrame.visible ? Math.round(clockFrame.x) : 0
            y: clockFrame.visible ? Math.round(clockFrame.y) : 0
            width: clockFrame.visible ? Math.round(clockFrame.width) : 0
            height: clockFrame.visible ? Math.round(clockFrame.height) : 0
        }
        Region {
            x: weatherFrame.visible ? Math.round(weatherFrame.x) : 0
            y: weatherFrame.visible ? Math.round(weatherFrame.y) : 0
            width: weatherFrame.visible ? Math.round(weatherFrame.width) : 0
            height: weatherFrame.visible ? Math.round(weatherFrame.height) : 0
        }
        Region {
            x: sunFrame.visible ? Math.round(sunFrame.x) : 0
            y: sunFrame.visible ? Math.round(sunFrame.y) : 0
            width: sunFrame.visible ? Math.round(sunFrame.width) : 0
            height: sunFrame.visible ? Math.round(sunFrame.height) : 0
        }
        Region {
            x: calendarFrame.visible ? Math.round(calendarFrame.x) : 0
            y: calendarFrame.visible ? Math.round(calendarFrame.y) : 0
            width: calendarFrame.visible ? Math.round(calendarFrame.width) : 0
            height: calendarFrame.visible ? Math.round(calendarFrame.height) : 0
        }
        Region {
            x: systemFrame.visible ? Math.round(systemFrame.x) : 0
            y: systemFrame.visible ? Math.round(systemFrame.y) : 0
            width: systemFrame.visible ? Math.round(systemFrame.width) : 0
            height: systemFrame.visible ? Math.round(systemFrame.height) : 0
        }
        Region {
            x: timerFrame.visible ? Math.round(timerFrame.x) : 0
            y: timerFrame.visible ? Math.round(timerFrame.y) : 0
            width: timerFrame.visible ? Math.round(timerFrame.width) : 0
            height: timerFrame.visible ? Math.round(timerFrame.height) : 0
        }
    }

    function refreshPositions(): void {
        const frames = [clockFrame, weatherFrame, sunFrame, calendarFrame, systemFrame, timerFrame];
        for (const frame of frames) {
            if (frame.dragActive)
                continue;
            const p = DesktopWidgets.positionFor(root.screenName, frame.widgetId,
                root.screenW, root.screenH);
            frame.x = p.x;
            frame.y = p.y;
        }
    }

    function showPreview(widgetId: string, px: real, py: real, pw: real, ph: real): void {
        root.preview = { x: px, y: py, w: pw, h: ph };
    }

    Connections {
        target: DesktopWidgets

        function onRevisionChanged(): void {
            root.refreshPositions();
        }
    }

    onScreenWChanged: root.refreshPositions()
    onScreenHChanged: root.refreshPositions()
    Component.onCompleted: root.refreshPositions()

    Item {
        id: cards

        anchors.fill: parent

        // Alignment grid, only while a widget is being dragged.
        Canvas {
            id: grid

            anchors.fill: parent
            visible: root.dragging
            opacity: visible && Theme.motion ? 1 : 0

            Behavior on opacity {
                enabled: Theme.motion
                NumberAnimation { duration: Theme.animFast }
            }

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                if (width < 2 || height < 2)
                    return;
                const step = DesktopWidgets.step;
                ctx.lineWidth = 1;
                ctx.strokeStyle = Theme.accent;
                for (let x = 0; x <= Math.round(width); x += step) {
                    ctx.globalAlpha = x % 64 === 0 ? 0.14 : 0.05;
                    ctx.beginPath();
                    ctx.moveTo(x + 0.5, 0);
                    ctx.lineTo(x + 0.5, height);
                    ctx.stroke();
                }
                for (let y = 0; y <= Math.round(height); y += step) {
                    ctx.globalAlpha = y % 64 === 0 ? 0.14 : 0.05;
                    ctx.beginPath();
                    ctx.moveTo(0, y + 0.5);
                    ctx.lineTo(width, y + 0.5);
                    ctx.stroke();
                }
                ctx.globalAlpha = 1;
            }
        }

        WidgetFrame {
            id: clockFrame
            visible: DesktopWidgets.widgetVisible("clock")
            widgetId: "clock"
            screenName: root.screenName
            screenW: root.screenW
            screenH: root.screenH
            onDragStarted: root.dragging = true
            onDragPreview: (px, py, pw, ph) => root.showPreview("clock", px, py, pw, ph)
            onDragFinished: {
                root.dragging = false;
                root.refreshPositions();
            }
        }

        WidgetFrame {
            id: weatherFrame
            visible: DesktopWidgets.widgetVisible("weather")
            widgetId: "weather"
            screenName: root.screenName
            screenW: root.screenW
            screenH: root.screenH
            onDragStarted: root.dragging = true
            onDragPreview: (px, py, pw, ph) => root.showPreview("weather", px, py, pw, ph)
            onDragFinished: {
                root.dragging = false;
                root.refreshPositions();
            }
        }

        WidgetFrame {
            id: sunFrame
            visible: DesktopWidgets.widgetVisible("sun")
            widgetId: "sun"
            screenName: root.screenName
            screenW: root.screenW
            screenH: root.screenH
            onDragStarted: root.dragging = true
            onDragPreview: (px, py, pw, ph) => root.showPreview("sun", px, py, pw, ph)
            onDragFinished: {
                root.dragging = false;
                root.refreshPositions();
            }
        }

        WidgetFrame {
            id: calendarFrame
            visible: DesktopWidgets.widgetVisible("calendar")
            widgetId: "calendar"
            screenName: root.screenName
            screenW: root.screenW
            screenH: root.screenH
            onDragStarted: root.dragging = true
            onDragPreview: (px, py, pw, ph) => root.showPreview("calendar", px, py, pw, ph)
            onDragFinished: {
                root.dragging = false;
                root.refreshPositions();
            }
        }

        WidgetFrame {
            id: systemFrame
            visible: DesktopWidgets.widgetVisible("system")
            widgetId: "system"
            screenName: root.screenName
            screenW: root.screenW
            screenH: root.screenH
            onDragStarted: root.dragging = true
            onDragPreview: (px, py, pw, ph) => root.showPreview("system", px, py, pw, ph)
            onDragFinished: {
                root.dragging = false;
                root.refreshPositions();
            }
        }

        WidgetFrame {
            id: timerFrame
            visible: DesktopWidgets.widgetVisible("timer")
            widgetId: "timer"
            screenName: root.screenName
            screenW: root.screenW
            screenH: root.screenH
            onDragStarted: root.dragging = true
            onDragPreview: (px, py, pw, ph) => root.showPreview("timer", px, py, pw, ph)
            onDragFinished: {
                root.dragging = false;
                root.refreshPositions();
            }
        }

        // Where the dragged card will land after snapping.
        Rectangle {
            visible: root.dragging
            x: root.preview.x
            y: root.preview.y
            width: root.preview.w
            height: root.preview.h
            z: 60
            color: Theme.alpha(Theme.accent, 0.10)
            border.width: Theme.border
            border.color: Theme.accent
        }
    }
}
