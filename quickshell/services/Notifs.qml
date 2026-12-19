pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

// Notification server + history + popup toasts. Mako is stopped/disabled
// during M3 so this owns org.freedesktop.Notifications.
Singleton {
    id: root

    property list<Notif> list: []
    readonly property list<Notif> popups: list.filter(n => n.popup)
    readonly property int unread: list.length

    property bool storeLoaded: false

    function persist(): void {
        if (!root.storeLoaded)
            return;
        const data = root.list.map(n => ({
            time: n.time,
            timeout: n.timeout,
            appName: n.appName,
            appIcon: n.appIcon,
            image: n.image,
            summary: n.summary,
            body: n.body,
            urgency: n.urgency
        }));
        store.setText(JSON.stringify(data));
    }

    function toggleCenter(screenName: string): void {
        Panels.toggleNotifications(screenName === "" ? Compositor.focusedOutput : screenName);
    }

    function toggleDnd(): void {
        Settings.dnd = !Settings.dnd;
    }

    function dismiss(n): void {
        n.src?.dismiss();
        root.list = root.list.filter(x => x !== n);
        n.destroy();
        root.persist();
    }

    function dismissPopup(n): void {
        n.popup = false;
    }

    function clear(): void {
        for (const n of root.list.slice()) {
            n.src?.dismiss();
            n.destroy();
        }
        root.list = [];
        root.persist();
    }

    FileView {
        id: store

        path: Qt.resolvedUrl("../state/notifications.json")
        printErrors: false

        onLoaded: {
            let loaded = [];
            try {
                const data = JSON.parse(text());
                if (Array.isArray(data)) {
                    loaded = data.slice(0, 50).map(d => notifComp.createObject(root, {
                        src: null,
                        time: d.time ?? 0,
                        timeout: d.timeout ?? 6000,
                        remaining: d.timeout ?? 6000,
                        appName: d.appName ?? "",
                        appIcon: d.appIcon ?? "",
                        image: d.image ?? "",
                        summary: d.summary ?? "",
                        body: d.body ?? "",
                        urgency: d.urgency ?? NotificationUrgency.Normal,
                        actions: [],
                        popup: false
                    }));
                }
            } catch (e) {
                console.warn("mew.aqua: notifications parse failed:", e);
            }

            const pending = root.list.filter(n => n);
            const merged = pending.concat(loaded.filter(n => !pending.some(p =>
                p.time === n.time && p.summary === n.summary
                && p.appName === n.appName && p.body === n.body
            )));
            const capped = merged.slice(0, 50);
            for (const n of loaded) {
                if (!capped.includes(n))
                    n.destroy();
            }
            root.list = capped;
            root.storeLoaded = true;
            if (pending.length > 0)
                root.persist();
        }

        onLoadFailed: {
            root.storeLoaded = true;
        }
    }

    component Notif: QtObject {
        property var src
        property real time
        property real timeout
        // Time left before a toast hides, paused while the pointer is on it.
        property real remaining: 0
        property bool hovered: false
        property string appName
        property string appIcon
        property string image
        property string summary
        property string body
        property int urgency
        property var actions: []
        property bool popup

        readonly property bool critical: urgency === NotificationUrgency.Critical
    }

    Component {
        id: notifComp

        Notif {}
    }

    NotificationServer {
        id: server

        keepOnReload: false
        actionsSupported: true
        imageSupported: true

        onNotification: notif => {
            notif.tracked = true;
            const obj = notifComp.createObject(root, {
                src: notif,
                time: Date.now(),
                timeout: notif.expireTimeout > 0 ? notif.expireTimeout : 6000,
                remaining: notif.expireTimeout > 0 ? notif.expireTimeout : 6000,
                appName: notif.appName ?? "",
                appIcon: notif.appIcon ?? "",
                image: notif.image ?? "",
                summary: notif.summary ?? "",
                body: notif.body ?? "",
                urgency: notif.urgency,
                actions: (notif.actions ?? []).map(a => ({
                    text: a.text,
                    invoke: () => a.invoke()
                })),
                popup: !Settings.dnd || notif.urgency === NotificationUrgency.Critical
            });

            const next = [obj, ...root.list];
            while (next.length > 50)
                next.pop().destroy();
            root.list = next;
            root.persist();
        }
    }

    property real tickAt: 0

    Timer {
        interval: 500
        repeat: true
        running: root.popups.length > 0
        onRunningChanged: {
            if (!running)
                root.tickAt = 0;
        }
        onTriggered: {
            const now = Date.now();
            const dt = root.tickAt > 0 ? now - root.tickAt : interval;
            root.tickAt = now;
            for (const n of root.list) {
                if (!n.popup || n.critical || n.hovered)
                    continue;
                n.remaining -= dt;
                if (n.remaining <= 0)
                    n.popup = false;
            }
        }
    }

    IpcHandler {
        target: "notifs"

        function toggle(): void { root.toggleCenter(""); }
        function toggleOn(screenName: string): void { root.toggleCenter(screenName); }
        function close(): void { Panels.notificationsScreen = ""; }
        function clearAll(): void { root.clear(); }
        function toggleDnd(): void { root.toggleDnd(); }
        function listActive(): string { return root.list.map(n => n.summary).join("\n"); }
    }
}
