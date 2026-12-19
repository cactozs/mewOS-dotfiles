pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick
import "../theme"

// Desktop widget layout: a grid of 8px cells, positions saved per screen in
// state/desktop-widgets.json. Dragging snaps to the grid and slides off
// neighbours instead of overlapping them.
Singleton {
    id: root

    readonly property int step: 8
    readonly property int gap: Theme.s2

    readonly property var items: [
        { id: "clock", title: "часы", icon: "clock", w: 392, h: 208 },
        { id: "weather", title: "погода", icon: "cloud", w: 296, h: 208 },
        { id: "sun", title: "солнце", icon: "sun", w: 296, h: 168 },
        { id: "calendar", title: "календарь", icon: "calendar", w: 392, h: 240 },
        { id: "system", title: "система", icon: "cpu", w: 296, h: 240 },
        { id: "timer", title: "таймер", icon: "timer", w: 296, h: 216 }
    ]

    // Starting layout, all on the 8px grid, to the left of the desktop.
    readonly property var defaults: ({
        clock: { x: 48, y: 88 },
        weather: { x: 456, y: 88 },
        sun: { x: 456, y: 312 },
        calendar: { x: 48, y: 312 },
        system: { x: 768, y: 88 },
        timer: { x: 768, y: 344 }
    })

    property bool ready: false
    property bool shown: true
    // Widget ids turned off on the desktop (Settings -> виджеты).
    property var hidden: []
    // screen name -> { widget id -> { x, y } }
    property var layout: ({})
    property int revision: 0
    property string draggingId: ""

    readonly property bool dragging: root.draggingId !== ""

    function info(id: string): var {
        for (const item of root.items) {
            if (item.id === id)
                return item;
        }
        return { id: id, title: id, icon: "fish", w: 296, h: 208 };
    }

    function widgetVisible(id: string): bool {
        return !root.hidden.includes(id);
    }

    function setVisible(id: string, on: bool): void {
        const known = root.items.some(item => item.id === id);
        if (!known || root.widgetVisible(id) === on)
            return;
        const next = [];
        for (const hiddenId of root.hidden) {
            if (hiddenId !== id)
                next.push(hiddenId);
        }
        if (!on)
            next.push(id);
        root.hidden = next;
        root.queueSave();
    }

    function toggleWidget(id: string): void {
        root.setVisible(id, !root.widgetVisible(id));
    }

    function showAll(): void {
        if (root.hidden.length === 0)
            return;
        root.hidden = [];
        root.queueSave();
    }

    // Allowed box for a widget of w x h: keeps clear of the screen edges and
    // leaves the bar strip free at the bottom.
    function bounds(w: real, h: real, screenW: real, screenH: real): var {
        const minX = root.step;
        const minY = root.step;
        const maxX = Math.max(minX, Math.floor((screenW - w - root.step) / root.step) * root.step);
        const maxY = Math.max(minY, Math.floor(
            (screenH - h - Theme.barHeight - root.step) / root.step) * root.step);
        return { minX: minX, minY: minY, maxX: maxX, maxY: maxY };
    }

    function snap(x: real, y: real, w: real, h: real, screenW: real, screenH: real): var {
        const b = root.bounds(w, h, screenW, screenH);
        let nx = Math.round(x / root.step) * root.step;
        let ny = Math.round(y / root.step) * root.step;
        nx = Math.max(b.minX, Math.min(b.maxX, nx));
        ny = Math.max(b.minY, Math.min(b.maxY, ny));
        return { x: nx, y: ny };
    }

    function storedPos(screen: string, id: string): var {
        const screenMap = root.layout[screen];
        if (screenMap && screenMap[id]
                && Number.isFinite(screenMap[id].x) && Number.isFinite(screenMap[id].y))
            return screenMap[id];
        const fallback = root.defaults[id];
        return fallback !== undefined ? fallback : { x: 48, y: 88 };
    }

    function positionFor(screen: string, id: string, screenW: real, screenH: real): var {
        const item = root.info(id);
        const p = root.storedPos(screen, id);
        return root.snap(p.x, p.y, item.w, item.h, screenW, screenH);
    }

    function rectOf(screen: string, id: string, screenW: real, screenH: real): var {
        const item = root.info(id);
        const p = root.positionFor(screen, id, screenW, screenH);
        return { x: p.x, y: p.y, w: item.w, h: item.h };
    }

    function overlaps(a: var, b: var): bool {
        return a.x - root.gap < b.x + b.w && a.x + a.w + root.gap > b.x
            && a.y - root.gap < b.y + b.h && a.y + a.h + root.gap > b.y;
    }

    function collides(candidate: var, others: var): bool {
        for (const r of others) {
            if (root.overlaps(candidate, r))
                return true;
        }
        return false;
    }

    // Snaps, clamps, and if the slot is taken walks outwards in grid rings
    // until the nearest free slot is found.
    function resolve(screen: string, id: string, x: real, y: real, w: real, h: real,
            screenW: real, screenH: real): var {
        const p = root.snap(x, y, w, h, screenW, screenH);
        const others = [];
        for (const item of root.items) {
            if (item.id !== id && root.widgetVisible(item.id))
                others.push(root.rectOf(screen, item.id, screenW, screenH));
        }
        const first = { x: p.x, y: p.y, w: w, h: h };
        if (!root.collides(first, others))
            return { x: p.x, y: p.y };

        const b = root.bounds(w, h, screenW, screenH);
        for (let ring = 1; ring <= 40; ring++) {
            let best = null;
            let bestDist = Infinity;
            const consider = (dx, dy) => {
                const nx = p.x + dx * root.step;
                const ny = p.y + dy * root.step;
                if (nx < b.minX || nx > b.maxX || ny < b.minY || ny > b.maxY)
                    return;
                const candidate = { x: nx, y: ny, w: w, h: h };
                if (root.collides(candidate, others))
                    return;
                const dist = dx * dx + dy * dy;
                if (dist < bestDist) {
                    bestDist = dist;
                    best = { x: nx, y: ny };
                }
            };
            for (let dx = -ring; dx <= ring; dx++) {
                consider(dx, -ring);
                consider(dx, ring);
            }
            for (let dy = -ring + 1; dy <= ring - 1; dy++) {
                consider(-ring, dy);
                consider(ring, dy);
            }
            if (best !== null)
                return best;
        }
        return { x: p.x, y: p.y };
    }

    function preview(screen: string, id: string, x: real, y: real,
            screenW: real, screenH: real): var {
        const item = root.info(id);
        return root.resolve(screen, id, x, y, item.w, item.h, screenW, screenH);
    }

    function commit(screen: string, id: string, x: real, y: real,
            screenW: real, screenH: real): void {
        const item = root.info(id);
        const p = root.resolve(screen, id, x, y, item.w, item.h, screenW, screenH);
        const next = Object.assign({}, root.layout);
        const screenMap = Object.assign({}, next[screen] ?? {});
        screenMap[id] = { x: p.x, y: p.y };
        next[screen] = screenMap;
        root.layout = next;
        root.revision += 1;
        root.queueSave();
    }

    function reset(): void {
        root.layout = ({});
        root.revision += 1;
        root.draggingId = "";
        root.queueSave();
    }

    function queueSave(): void {
        if (!root.ready)
            return;
        saveTimer.restart();
    }

    function write(): void {
        if (!root.ready)
            return;
        store.setText(JSON.stringify({
            version: 1,
            shown: root.shown,
            hidden: root.hidden,
            layout: root.layout
        }, null, 2));
    }

    onShownChanged: root.queueSave()

    FileView {
        id: store

        path: Qt.resolvedUrl("../state/desktop-widgets.json")
        preload: true
        printErrors: false

        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (typeof data.shown === "boolean")
                    root.shown = data.shown;
                if (Array.isArray(data.hidden)) {
                    const known = data.hidden.filter(id => root.info(String(id)).id === String(id));
                    root.hidden = known.map(id => String(id));
                }
                if (data.layout && typeof data.layout === "object")
                    root.layout = data.layout;
            } catch (e) {
                console.warn("mew.aqua: widgets layout parse failed:", e);
            }
            root.ready = true;
            root.revision += 1;
        }

        onLoadFailed: {
            root.ready = true;
            root.revision += 1;
        }
    }

    Timer {
        id: saveTimer
        interval: 250
        onTriggered: root.write()
    }

    IpcHandler {
        target: "widgets"

        function toggle(): void { root.shown = !root.shown; }
        function show(): void { root.shown = true; }
        function hide(): void { root.shown = false; }
        function reset(): void { root.reset(); }
        function showAll(): void { root.showAll(); }
        function toggleWidget(id: string): void { root.toggleWidget(id); }
        function showWidget(id: string): void { root.setVisible(id, true); }
        function hideWidget(id: string): void { root.setVisible(id, false); }
        function status(): string { return root.shown ? "shown" : "hidden"; }
        function dump(): string { return JSON.stringify(root.layout); }
    }
}
