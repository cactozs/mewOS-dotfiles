pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// One markdown note per day, keyed "YYYY-MM-DD", kept in
// state/calendar-notes.json. A day with a note is a marked day.
Singleton {
    id: root

    property var notes: ({})
    property bool ready: false

    function key(d: date): string {
        const month = String(d.getMonth() + 1).padStart(2, "0");
        const day = String(d.getDate()).padStart(2, "0");
        return d.getFullYear() + "-" + month + "-" + day;
    }

    function note(k: string): string {
        return root.notes[k] ?? "";
    }

    function has(k: string): bool {
        return root.note(k).trim() !== "";
    }

    // Clearing the text takes the mark off the day.
    function setNote(k: string, text: string): void {
        const next = Object.assign({}, root.notes);
        if (text.trim() === "")
            delete next[k];
        else
            next[k] = text;
        root.notes = next;
        root.write();
    }

    function write(): void {
        if (!root.ready)
            return;
        store.setText(JSON.stringify(root.notes, null, 2));
    }

    FileView {
        id: store

        path: Qt.resolvedUrl("../state/calendar-notes.json")
        preload: true
        printErrors: false

        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (data && typeof data === "object" && !Array.isArray(data))
                    root.notes = data;
            } catch (e) {
                console.warn("mew.aqua: calendar notes parse failed:", e);
            }
            root.ready = true;
        }

        onLoadFailed: root.ready = true
    }
}
