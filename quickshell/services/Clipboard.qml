pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Clipboard history through cliphist. The store itself is fed by
// `wl-paste --watch cliphist store` from the niri autostart; this singleton
// only lists, decodes and prunes it. Entries keep the raw `cliphist list`
// line so decode/delete can be handed back verbatim.
Singleton {
    id: root

    // [{ id, preview, binary, image, ext, line }], newest first.
    property var entries: []
    property bool loading: false
    property bool available: true
    property string error: ""

    // Entry id -> "file://…" thumbnail for binary/image rows. Filled lazily by
    // the decode queue, because decoding the whole history up front would
    // stall the panel on a long list.
    property var thumbs: ({})
    property var pending: []

    readonly property var imageMimes: ["png", "jpeg", "jpg", "gif", "webp",
        "bmp", "svg", "svg+xml", "tiff", "avif"]
    // XDG_RUNTIME_DIR is wiped at logout, which is exactly the lifetime a
    // throwaway thumbnail needs.
    readonly property string thumbDir: (Quickshell.env("XDG_RUNTIME_DIR") ?? "/tmp")
        + "/quickshell-clipboard"

    function process(text: string): void {
        const out = [];
        const lines = String(text ?? "").split("\n");
        for (const line of lines) {
            if (line === "")
                continue;
            const tab = line.indexOf("\t");
            if (tab <= 0)
                continue;
            const id = parseInt(line.slice(0, tab), 10);
            if (isNaN(id))
                continue;

            const raw = line.slice(tab + 1);
            const binary = raw.indexOf("[[ binary data") === 0;
            // Binary rows carry their own metadata:
            // `[[ binary data 470 KiB png 1264x842 ]]`.
            const meta = binary
                ? /^\[\[ binary data (.+?) (\S+) (\d+)x(\d+) \]\]$/.exec(raw)
                : null;
            const mime = meta ? meta[2].toLowerCase() : "";
            const image = mime !== ""
                && root.imageMimes.indexOf(mime.split("/").pop()) !== -1;
            let preview;
            if (binary)
                // cliphist escapes newlines inside an entry as a literal "\n".
                preview = image
                    ? mime + " · " + meta[3] + "×" + meta[4]
                    : "двоичные данные " + (meta ? meta[1] : "");
            else
                preview = raw.replace(/\\n/g, " ⏎ ").replace(/\s+/g, " ").trim() || "пусто";
            out.push({
                id: id,
                preview: preview,
                binary: binary,
                image: image,
                ext: image ? (mime === "jpeg" ? "jpg" : mime.split("+")[0]) : "dat",
                line: line
            });
        }
        root.entries = out;
    }

    // Called from a row delegate: decode this entry once and remember where.
    function requestThumb(entry: var): void {
        if (!entry || !entry.image)
            return;
        if (root.thumbs[entry.id] !== undefined)
            return;
        if (root.pending.some(item => item.id === entry.id))
            return;
        root.pending = root.pending.concat([entry]);
        pump();
    }

    function pump(): void {
        if (decoder.running || root.pending.length === 0)
            return;
        const entry = root.pending[0];
        root.pending = root.pending.slice(1);
        decoder.entry = entry;
        decoder.target = root.thumbDir + "/" + entry.id + "." + entry.ext;
        decoder.command = ["sh", "-c",
            "mkdir -p \"$2\" && printf '%s\\n' \"$0\" | cliphist decode > \"$1\"",
            entry.line, decoder.target, root.thumbDir];
        decoder.running = true;
    }

    function reload(): void {
        if (list.running)
            return;
        root.loading = true;
        list.running = true;
    }

    // Both actions pass the raw list line as "$0" so clipboard content is
    // never parsed by the shell.
    function copy(entry: var): void {
        if (!entry || entry.line === "")
            return;
        Quickshell.execDetached(["sh", "-c",
            "printf '%s\\n' \"$0\" | cliphist decode | wl-copy", entry.line]);
    }

    function remove(line: string): void {
        if (line === "")
            return;
        // Drop the row now: cliphist writes asynchronously and a stale row
        // would decode into an empty clipboard.
        root.entries = root.entries.filter(entry => entry.line !== line);
        Quickshell.execDetached(["sh", "-c",
            "printf '%s\\n' \"$0\" | cliphist delete", line]);
        reloadDelay.restart();
    }

    function wipe(): void {
        root.entries = [];
        Quickshell.execDetached(["cliphist", "wipe"]);
        reloadDelay.restart();
    }

    // cliphist needs a moment to settle after a delete or wipe.
    Timer {
        id: reloadDelay

        interval: 200
        onTriggered: root.reload()
    }

    Process {
        id: decoder

        property var entry: null
        property string target: ""

        onExited: (code, status) => {
            if (decoder.entry) {
                // Keep the id in the map even on failure so a broken entry is
                // not decoded again and again.
                const next = Object.assign({}, root.thumbs);
                next[decoder.entry.id] = code === 0 && status === 0
                    ? "file://" + decoder.target
                    : "";
                root.thumbs = next;
                decoder.entry = null;
            }
            root.pump();
        }
    }

    Process {
        id: list

        command: ["cliphist", "list"]

        stdout: StdioCollector {
            id: output
        }

        onExited: (code, status) => {
            root.loading = false;
            if (code !== 0) {
                root.available = false;
                root.error = "cliphist exited with " + code;
                root.entries = [];
                return;
            }
            root.available = true;
            root.error = "";
            root.process(output.text);
        }
    }
}
