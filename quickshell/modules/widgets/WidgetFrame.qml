import Quickshell
import QtQuick
import "../../services"
import "../../theme"
import "."

// One desktop widget: a card whose whole background is a drag handle. The
// widget content inside the card keeps its own buttons; plain text and plates
// let pointer events fall through to the drag area underneath.
Item {
    id: root

    property string widgetId: ""
    property string screenName: ""
    property int screenW: 1920
    property int screenH: 1080
    property bool dragActive: false
    property bool hovered: false

    readonly property var info: DesktopWidgets.info(root.widgetId)
    readonly property string metaText: {
        switch (root.widgetId) {
        case "weather": return Weather.hasData ? Weather.place : "";
        case "clock": return Settings.clock24h ? "24ч" : "12ч";
        case "calendar": return String(new Date().getFullYear());
        default: return "";
        }
    }

    width: root.info.w
    height: root.info.h

    signal dragStarted()
    signal dragPreview(real px, real py, real pw, real ph)
    signal dragFinished()

    function sourceFor(id: string): url {
        switch (id) {
        case "clock": return Qt.resolvedUrl("items/ClockWidget.qml");
        case "timer": return Qt.resolvedUrl("items/TimerWidget.qml");
        case "calendar": return Qt.resolvedUrl("items/CalendarWidget.qml");
        case "system": return Qt.resolvedUrl("items/SystemWidget.qml");
        case "sun": return Qt.resolvedUrl("items/SunWidget.qml");
        case "weather": return Qt.resolvedUrl("items/WeatherWidget.qml");
        default: return Qt.resolvedUrl("items/ClockWidget.qml");
        }
    }

    MouseArea {
        id: dragArea

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        cursorShape: root.dragActive ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        drag.target: root
        drag.threshold: 4

        onEntered: root.hovered = true
        onExited: root.hovered = false
        onPressed: root.z = 10
        onPositionChanged: {
            if (!drag.active)
                return;
            if (!root.dragActive) {
                root.dragActive = true;
                DesktopWidgets.draggingId = root.widgetId;
                root.dragStarted();
            }
            const p = DesktopWidgets.preview(root.screenName, root.widgetId,
                root.x, root.y, root.screenW, root.screenH);
            root.dragPreview(p.x, p.y, root.width, root.height);
        }
        onReleased: {
            if (root.dragActive) {
                root.dragActive = false;
                DesktopWidgets.draggingId = "";
                DesktopWidgets.commit(root.screenName, root.widgetId,
                    root.x, root.y, root.screenW, root.screenH);
                root.dragFinished();
            }
            root.z = 0;
        }
        onCanceled: {
            if (root.dragActive) {
                root.dragActive = false;
                DesktopWidgets.draggingId = "";
                root.dragFinished();
            }
            root.z = 0;
        }
    }

    WidgetCard {
        anchors.fill: parent
        title: root.info.title
        icon: root.info.icon
        meta: root.metaText
        dragging: root.dragActive
        hovered: root.hovered

        Loader {
            id: content

            anchors.fill: parent
            source: root.sourceFor(root.widgetId)
            // Widgets that open popups (calendar) need the screen they sit on.
            onLoaded: {
                if (content.item && content.item.screenName !== undefined)
                    content.item.screenName = root.screenName;
            }
        }
    }
}
