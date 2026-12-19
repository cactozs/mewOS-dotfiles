pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick

// Switches night/day by the clock while Settings.autoTheme is on. The day
// window is [dayStart, nightStart); when nightStart is earlier it wraps past
// midnight (e.g. day from 20:00 to 08:00).
Singleton {
    id: root

    readonly property bool enabled: Settings.autoTheme

    function minutes(hhmm: string): int {
        const parts = String(hhmm).split(":");
        const h = parseInt(parts[0], 10);
        const m = parseInt(parts[1], 10);
        return (isNaN(h) ? 0 : h) * 60 + (isNaN(m) ? 0 : m);
    }

    function isDay(): bool {
        const now = new Date();
        const minute = now.getHours() * 60 + now.getMinutes();
        const start = root.minutes(Settings.dayStart);
        const end = root.minutes(Settings.nightStart);
        return start <= end ? minute >= start && minute < end
                            : minute >= start || minute < end;
    }

    function apply(): void {
        if (!root.enabled)
            return;
        const next = root.isDay() ? "day" : "night";
        if (Settings.themeMode !== next)
            Settings.themeMode = next;
    }

    Component.onCompleted: root.apply()

    Timer {
        interval: 30000
        repeat: true
        running: root.enabled
        onTriggered: root.apply()
    }

    Connections {
        target: Settings

        function onAutoThemeChanged(): void { root.apply(); }
        function onDayStartChanged(): void { root.apply(); }
        function onNightStartChanged(): void { root.apply(); }
    }
}
