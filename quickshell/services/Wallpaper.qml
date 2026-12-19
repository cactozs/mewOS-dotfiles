pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Wallpaper directory + awww (the layer-shell wallpaper daemon). The shell no
// longer paints a wallpaper itself: it only tells awww which image to show.
Singleton {
    id: root

    readonly property string directory: {
        const home = Quickshell.env("HOME") ?? "";
        const pick = String(Settings.wallpaperDir).replace(/^~/, home);
        return pick !== "" ? pick : home + "/Pictures/Wallpapers";
    }

    // Wallpaper awww shows right now. The per-theme picks live in Settings
    // (wallpaperNight / wallpaperDay), so a theme switch swaps the picture.
    property string current: ""

    property var files: []
    property bool scanning: false
    property bool started: false

    readonly property string mode: Settings.themeMode === "day" ? "day" : "night"

    readonly property string currentName: root.current.split("/").pop()

    function pathFor(mode: string): string {
        return mode === "day" ? Settings.wallpaperDay : Settings.wallpaperNight;
    }

    function nameFor(mode: string): string {
        return root.pathFor(mode).split("/").pop();
    }

    function store(mode: string, path: string): void {
        if (mode === "day")
            Settings.wallpaperDay = path;
        else
            Settings.wallpaperNight = path;
    }

    function isImage(path: string): bool {
        return /\.(jpe?g|png|webp|bmp|gif)$/i.test(path);
    }

    function scan(): void {
        if (listProc.running)
            return;
        root.scanning = true;
        pending = [];
        listProc.running = true;
    }

    // Apply to one output, or to every output when output is empty or unknown.
    // mode names the theme the pick belongs to; empty means the active theme.
    // A pick for the other theme is only stored, it shows up on the next switch.
    function apply(path: string, output: string, mode: string): void {
        if (path === "" || !root.isImage(path))
            return;
        const target = mode === "day" || mode === "night" ? mode : root.mode;
        if (target !== root.mode) {
            root.store(target, path);
            return;
        }
        const args = ["awww", "img",
            "--transition-type", "grow",
            "--transition-duration", "1",
            "--transition-pos", "center"];
        let known = false;
        for (let i = 0; i < Quickshell.screens.length; i++) {
            if (Quickshell.screens[i].name === output)
                known = true;
        }
        if (output !== "" && known)
            args.push("--outputs", output);
        args.push(path);
        Quickshell.execDetached(args);
        // Before the settings write, so the settings handler sees no change.
        root.current = path;
        root.store(target, path);
        // The shell owns the wallpaper (per-output, its own transition), so
        // matugen only regenerates the palette — see services/Matugen.qml.
        Matugen.applyImage(path);
    }

    // Show the active theme's wallpaper (theme switch, boot, settings edit).
    function applyTheme(output: string): void {
        const path = root.pathFor(root.mode);
        if (path === "" || !root.isImage(path) || path === root.current)
            return;
        root.apply(path, output, root.mode);
    }

    function openPanel(mode: string): void {
        Panels.toggleWallpaper(Compositor.focusedOutput, mode);
    }

    function boot(): void {
        if (root.started)
            return;
        root.started = true;
        root.scan();
        queryProc.running = true;
    }

    // Accumulates bfd output until the process exits.
    property var pending: []

    Process {
        id: listProc

        // bfd (blood fd): "" is the match-everything pattern, the dir is the root.
        command: ["bfd", "-H", "-I", "-t", "f",
            "-e", "jpg", "-e", "jpeg", "-e", "png",
            "-e", "webp", "-e", "bmp", "-e", "gif", "", root.directory]

        stdout: SplitParser {
            onRead: line => {
                if (line !== "")
                    root.pending.push(line);
            }
        }

        onExited: {
            root.pending.sort((a, b) => a.localeCompare(b));
            root.files = root.pending;
            root.pending = [];
            root.scanning = false;
        }
    }

    // awww remembers what it displays; adopt it when settings have nothing yet.
    Process {
        id: queryProc

        command: ["awww", "query"]

        stdout: SplitParser {
            onRead: line => {
                const match = line.match(/currently displaying: image: (.+)$/);
                if (!match)
                    return;
                const shown = match[1].trim();
                if (root.current === "" && shown !== "")
                    root.current = shown;
                // First run: whatever awww shows becomes this theme's pick.
                if (shown !== "" && root.pathFor(root.mode) === "")
                    root.store(root.mode, shown);
                // A day shell on a night wallpaper (or the other way round).
                root.applyTheme("");
            }
        }
    }

    Connections {
        target: Settings

        function onThemeModeChanged(): void {
            root.applyTheme("");
        }

        function onWallpaperNightChanged(): void {
            if (root.mode === "night")
                root.applyTheme("");
        }

        function onWallpaperDayChanged(): void {
            if (root.mode === "day")
                root.applyTheme("");
        }

        function onWallpaperDirChanged(): void {
            root.scan();
        }
    }
}
