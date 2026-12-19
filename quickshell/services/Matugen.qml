pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Wallpaper palette from matugen. Two matugen passes write Material 3 roles:
//   matugen image <file> -c ~/.config/matugen/colors.toml   -> style/Colors.json
//   matugen -m light image <file> -c ~/.config/matugen/light.toml
//                                                        -> style/ColorsLight.json
// Both files are watched, so a wallpaper change recolors the shell live without
// a reload. theme/Theme.qml maps these roles onto mew.aqua tokens and keeps its
// own hand-built palettes as the fallback for a fresh clone (no files yet).
//
// colors.toml has no [config.wallpaper] section on purpose: the shell applies
// the wallpaper itself (services/Wallpaper.qml) so per-output picks keep
// working. matugen only generates colors here.
Singleton {
    id: root

    readonly property string matugenDir: (Quickshell.env("HOME") ?? "") + "/.config/matugen"

    // Parsed palettes. Assignments here are what Theme.qml binds to, so the
    // FileViews below must push into them (a text() call in a binding would
    // not be re-evaluated).
    property var dark: ({})
    property var light: ({})

    // True once matugen wrote a usable dark palette.
    readonly property bool available: root.dark.primary !== undefined

    function parse(raw: string): var {
        try {
            return raw.trim() === "" ? ({}) : JSON.parse(raw);
        } catch (e) {
            console.warn("mew.aqua: cannot parse matugen palette:", e);
            return ({});
        }
    }

    function read(): void {
        root.dark = root.parse(darkFile.text());
        root.light = root.parse(lightFile.text());
    }

    FileView {
        id: darkFile

        path: Qt.resolvedUrl("../style/Colors.json")
        preload: true
        blockAllReads: true
        watchChanges: true
        printErrors: false

        onLoaded: root.read()
        onFileChanged: darkFile.reload()
        onTextChanged: {
            root.read();
            // Palette changed from outside the shell (`awww img` goes through
            // the matugen shim): refresh the light twin from the image awww
            // is actually showing. Our own passes drive it from darkProc.
            if (!darkProc.running && !lightProc.running)
                externalSync.restart();
        }
    }

    // awww remembers the image; used when the palette came from outside.
    // Delayed on purpose: matugen writes the template first and applies the
    // wallpaper a moment later, so an immediate query would return the old
    // image and the light pass would derive from the wrong picture.
    Timer {
        id: externalSync

        interval: 600
        onTriggered: queryProc.running = true
    }

    Process {
        id: queryProc

        command: ["awww", "query"]

        stdout: SplitParser {
            onRead: line => {
                const match = line.match(/currently displaying: image: (.+)$/);
                if (!match)
                    return;
                root.image = match[1].trim();
                lightProc.running = true;
            }
        }
    }

    FileView {
        id: lightFile

        path: Qt.resolvedUrl("../style/ColorsLight.json")
        preload: true
        blockAllReads: true
        watchChanges: true
        printErrors: false

        onLoaded: root.read()
        onFileChanged: lightFile.reload()
        onTextChanged: root.read()
    }

    // The color-only config, if the user has it (see README). Without it the
    // dark pass falls back to the plain config, which also re-applies the
    // wallpaper to every output through matugen's own wallpaper command.
    FileView {
        id: colorConfig

        path: root.matugenDir + "/colors.toml"
        preload: true
        blockAllReads: true
        printErrors: false
    }

    readonly property bool colorOnly: colorConfig.text().trim() !== ""

    property string image: ""
    property string pending: ""

    function applyImage(path: string): void {
        if (path === "")
            return;
        if (darkProc.running) {
            root.pending = path;
            return;
        }
        root.image = path;
        darkProc.running = true;
    }

    // Startup catch-up: no palette at all -> full pass; otherwise refresh the
    // light twin, which only this shell writes.
    function sync(path: string): void {
        if (path === "")
            return;
        if (!root.available) {
            root.applyImage(path);
            return;
        }
        root.image = path;
        lightProc.running = true;
    }

    Process {
        id: darkProc

        command: root.colorOnly
            ? ["matugen", "image", root.image, "-c", root.matugenDir + "/colors.toml"]
            : ["matugen", "image", root.image]

        onExited: {
            if (root.pending !== "") {
                const next = root.pending;
                root.pending = "";
                root.applyImage(next);
                return;
            }
            lightProc.running = true;
        }
    }

    Process {
        id: lightProc

        command: ["matugen", "-m", "light", "image", root.image,
            "-c", root.matugenDir + "/light.toml"]
    }
}
