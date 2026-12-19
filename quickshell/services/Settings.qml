pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// User-facing shell settings. Runtime state (notifications, launcher counts)
// lives in separate files; this is the source of truth for preferences.
Singleton {
    id: root

    property bool ready: false

    property string themeMode: "night"          // night | day
    property bool autoTheme: false                // theme follows the clock
    property string dayStart: "08:00"             // HH:MM
    property string nightStart: "20:00"           // HH:MM
    property bool clock24h: true
    property bool motion: true
    property bool barCat: true
    property bool barFish: true
    property bool barHidden: false                 // Mod+P hides the whole bar
    property int barHeight: 44
    // Wallpapers per theme: the shell shows the one for Settings.themeMode.
    property string wallpaperNight: ""
    property string wallpaperDay: ""
    property string wallpaperDir: ""             // empty = ~/Pictures/Wallpapers
    property bool dnd: false

    property bool systemTheme: true
    property bool lockEnabled: true
    property int lockTimeout: 300               // seconds
    property int monitorOffTimeout: 450         // seconds
    property bool caffeine: false                 // keep the session awake
    property int nightLightTemp: 4200            // kelvin
    property string audioSink: ""                 // pactl sink name, empty = system pick
    property string audioSource: ""               // pactl source name
    property string weatherCity: ""               // empty = wttr.in picks by IP

    function queueSave(): void {
        if (!root.ready)
            return;
        saveTimer.restart();
    }

    function payload(): var {
        return {
            themeMode: root.themeMode,
            autoTheme: root.autoTheme,
            dayStart: root.dayStart,
            nightStart: root.nightStart,
            clock24h: root.clock24h,
            motion: root.motion,
            barCat: root.barCat,
            barFish: root.barFish,
            barHidden: root.barHidden,
            barHeight: root.barHeight,
            wallpaperNight: root.wallpaperNight,
            wallpaperDay: root.wallpaperDay,
            wallpaperDir: root.wallpaperDir,
            dnd: root.dnd,
            systemTheme: root.systemTheme,
            lockEnabled: root.lockEnabled,
            lockTimeout: root.lockTimeout,
            monitorOffTimeout: root.monitorOffTimeout,
            caffeine: root.caffeine,
            nightLightTemp: root.nightLightTemp,
            audioSink: root.audioSink,
            audioSource: root.audioSource,
            weatherCity: root.weatherCity
        };
    }

    function write(): void {
        if (!root.ready)
            return;
        store.setText(JSON.stringify(root.payload(), null, 2));
    }

    // A copy of settings.json the user can keep before a reset or a reinstall.
    function exportSettings(): void {
        if (!root.ready)
            return;
        exporter.setText(JSON.stringify(root.payload(), null, 2));
    }

    function resetToDefaults(): void {
        root.themeMode = "night";
        root.autoTheme = false;
        root.dayStart = "08:00";
        root.nightStart = "20:00";
        root.clock24h = true;
        root.motion = true;
        root.barCat = true;
        root.barFish = true;
        root.barHidden = false;
        root.barHeight = 44;
        root.wallpaperNight = "";
        root.wallpaperDay = "";
        root.wallpaperDir = "";
        root.dnd = false;
        root.systemTheme = true;
        root.lockEnabled = true;
        root.lockTimeout = 300;
        root.monitorOffTimeout = 450;
        root.caffeine = false;
        root.nightLightTemp = 4200;
        root.audioSink = "";
        root.audioSource = "";
        root.weatherCity = "";
        root.write();
    }

    FileView {
        id: store

        path: Qt.resolvedUrl("../state/settings.json")
        preload: true
        printErrors: false

        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (typeof data.themeMode === "string")
                    root.themeMode = data.themeMode;
                if (typeof data.autoTheme === "boolean")
                    root.autoTheme = data.autoTheme;
                if (typeof data.dayStart === "string" && /^\d{1,2}:\d{2}$/.test(data.dayStart))
                    root.dayStart = data.dayStart;
                if (typeof data.nightStart === "string" && /^\d{1,2}:\d{2}$/.test(data.nightStart))
                    root.nightStart = data.nightStart;
                if (typeof data.clock24h === "boolean")
                    root.clock24h = data.clock24h;
                if (typeof data.motion === "boolean")
                    root.motion = data.motion;
                if (typeof data.barCat === "boolean")
                    root.barCat = data.barCat;
                if (typeof data.barFish === "boolean")
                    root.barFish = data.barFish;
                if (typeof data.barHidden === "boolean")
                    root.barHidden = data.barHidden;
                if (Number.isFinite(data.barHeight))
                    root.barHeight = Math.max(36, Math.min(64, data.barHeight));
                if (typeof data.wallpaperNight === "string")
                    root.wallpaperNight = data.wallpaperNight;
                if (typeof data.wallpaperDay === "string")
                    root.wallpaperDay = data.wallpaperDay;
                if (typeof data.wallpaperDir === "string")
                    root.wallpaperDir = data.wallpaperDir;
                // Older builds kept one wallpaper; use it for both themes.
                if (typeof data.wallpaperPath === "string" && data.wallpaperPath !== "") {
                    if (root.wallpaperNight === "")
                        root.wallpaperNight = data.wallpaperPath;
                    if (root.wallpaperDay === "")
                        root.wallpaperDay = data.wallpaperPath;
                }
                if (typeof data.dnd === "boolean")
                    root.dnd = data.dnd;
                if (typeof data.systemTheme === "boolean")
                    root.systemTheme = data.systemTheme;
                if (typeof data.lockEnabled === "boolean")
                    root.lockEnabled = data.lockEnabled;
                if (Number.isFinite(data.lockTimeout))
                    root.lockTimeout = Math.max(30, Math.min(3600, data.lockTimeout));
                if (Number.isFinite(data.monitorOffTimeout))
                    root.monitorOffTimeout = Math.max(60, Math.min(7200, data.monitorOffTimeout));
                if (typeof data.caffeine === "boolean")
                    root.caffeine = data.caffeine;
                if (Number.isFinite(data.nightLightTemp))
                    root.nightLightTemp = Math.max(2500, Math.min(6500, data.nightLightTemp));
                if (typeof data.audioSink === "string")
                    root.audioSink = data.audioSink;
                if (typeof data.audioSource === "string")
                    root.audioSource = data.audioSource;
                if (typeof data.weatherCity === "string")
                    root.weatherCity = data.weatherCity;
            } catch (e) {
                console.warn("mew.aqua: settings parse failed:", e);
            }
            root.ready = true;
        }

        onLoadFailed: {
            root.ready = true;
            root.write();
        }
    }

    FileView {
        id: exporter

        path: Qt.resolvedUrl("../state/settings-export.json")
        printErrors: false
    }

    Timer {
        id: saveTimer
        interval: 250
        onTriggered: root.write()
    }

    onThemeModeChanged: {
        root.queueSave();
        if (root.ready)
            Osd.show("theme", root.themeMode === "day" ? 1 : 0,
                root.themeMode === "day" ? "день" : "ночь");
    }
    onAutoThemeChanged: root.queueSave()
    onDayStartChanged: root.queueSave()
    onNightStartChanged: root.queueSave()
    onClock24hChanged: root.queueSave()
    onMotionChanged: root.queueSave()
    onBarCatChanged: root.queueSave()
    onBarFishChanged: root.queueSave()
    onBarHiddenChanged: root.queueSave()
    onBarHeightChanged: root.queueSave()
    onWallpaperNightChanged: root.queueSave()
    onWallpaperDayChanged: root.queueSave()
    onWallpaperDirChanged: root.queueSave()
    onDndChanged: {
        root.queueSave();
        if (root.ready)
            Osd.show("dnd", root.dnd ? 1 : 0, root.dnd ? "вкл" : "выкл");
    }
    onSystemThemeChanged: root.queueSave()
    onLockEnabledChanged: root.queueSave()
    onLockTimeoutChanged: root.queueSave()
    onMonitorOffTimeoutChanged: root.queueSave()
    onCaffeineChanged: root.queueSave()
    onNightLightTempChanged: root.queueSave()
    onAudioSinkChanged: root.queueSave()
    onAudioSourceChanged: root.queueSave()
    onWeatherCityChanged: root.queueSave()

    IpcHandler {
        target: "theme"

        function set(mode: string): void {
            root.themeMode = mode === "day" ? "day" : "night";
        }
        function toggle(): void {
            root.themeMode = root.themeMode === "day" ? "night" : "day";
        }
        function status(): string { return root.themeMode; }
    }

    IpcHandler {
        target: "dnd"

        function toggle(): void { root.dnd = !root.dnd; }
        function enable(): void { root.dnd = true; }
        function disable(): void { root.dnd = false; }
        function status(): string { return root.dnd ? "on" : "off"; }
    }
}
