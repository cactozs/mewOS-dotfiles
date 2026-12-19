pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Which popup is open on which output. The bar and the niri keybinds both go
// through this singleton, so the IPC contract stays the same as the old
// config: launcher / quicksettings / notifs.
Singleton {
    id: root

    property string launcherScreen: ""
    property string quickSettingsScreen: ""
    property string notificationsScreen: ""
    property string clipboardScreen: ""
    property string calendarScreen: ""
    property string powerMenuScreen: ""
    property string settingsScreen: ""
    // Which page the settings app shows. The app validates it against its own
    // list, so an unknown name just falls back to the first page.
    property string settingsPage: "appearance"
    property string wallpaperScreen: ""
    // Which theme the open wallpaper picker edits: night | day.
    property string wallpaperMode: ""
    // "YYYY-MM-DD" the calendar opens on; empty means today's month, no day.
    property string calendarDate: ""

    readonly property bool launcherShown: root.launcherScreen !== ""
    readonly property bool quickSettingsShown: root.quickSettingsScreen !== ""
    readonly property bool notificationsShown: root.notificationsScreen !== ""
    readonly property bool clipboardShown: root.clipboardScreen !== ""
    readonly property bool calendarShown: root.calendarScreen !== ""
    readonly property bool powerMenuShown: root.powerMenuScreen !== ""
    readonly property bool settingsShown: root.settingsScreen !== ""
    readonly property bool wallpaperShown: root.wallpaperScreen !== ""

    function closeAll(): void {
        root.launcherScreen = "";
        root.quickSettingsScreen = "";
        root.notificationsScreen = "";
        root.clipboardScreen = "";
        root.calendarScreen = "";
        root.calendarDate = "";
        root.powerMenuScreen = "";
        root.settingsScreen = "";
        root.wallpaperScreen = "";
    }

    function toggleLauncher(screen: string): void {
        const next = root.launcherScreen === screen ? "" : screen;
        root.closeAll();
        root.launcherScreen = next;
    }

    function toggleQuickSettings(screen: string): void {
        const next = root.quickSettingsScreen === screen ? "" : screen;
        root.closeAll();
        root.quickSettingsScreen = next;
    }

    function toggleNotifications(screen: string): void {
        const next = root.notificationsScreen === screen ? "" : screen;
        root.closeAll();
        root.notificationsScreen = next;
    }

    function toggleClipboard(screen: string): void {
        const next = root.clipboardScreen === screen ? "" : screen;
        root.closeAll();
        root.clipboardScreen = next;
    }

    function toggleCalendar(screen: string): void {
        const next = root.calendarScreen === screen ? "" : screen;
        root.closeAll();
        root.calendarScreen = next;
    }

    // Day clicked in the desktop widget: open the calendar on that day's note.
    function openCalendarDay(screen: string, key: string): void {
        root.closeAll();
        root.calendarDate = key;
        root.calendarScreen = screen;
    }

    function togglePowerMenu(screen: string): void {
        const next = root.powerMenuScreen === screen ? "" : screen;
        root.closeAll();
        root.powerMenuScreen = next;
    }

    function toggleSettings(screen: string): void {
        const next = root.settingsScreen === screen ? "" : screen;
        root.closeAll();
        root.settingsScreen = next;
    }

    // Open the settings app on a named page (IPC and the quick settings
    // button both use this so a page can be linked directly).
    function openSettings(screen: string, page: string): void {
        root.closeAll();
        if (page !== "")
            root.settingsPage = page;
        root.settingsScreen = screen;
    }

    function toggleWallpaper(screen: string, mode: string): void {
        const next = root.wallpaperScreen === screen ? "" : screen;
        root.closeAll();
        root.wallpaperScreen = next;
        root.wallpaperMode = next === "" ? "" : (mode === "day" || mode === "night" ? mode : Wallpaper.mode);
    }

    // The bar hides through a setting, not through Panels state: it has to
    // survive a shell restart, and the bar is built per screen from Settings.
    IpcHandler {
        target: "bar"

        function toggle(): void { Settings.barHidden = !Settings.barHidden; }
        // enable/disable rather than show/hide: `qs ipc call bar show` is
        // rejected by the CLI (the name collides with its own subcommands).
        function enable(): void { Settings.barHidden = false; }
        function disable(): void { Settings.barHidden = true; }
        function status(): string { return Settings.barHidden ? "hidden" : "shown"; }
    }

    IpcHandler {
        target: "launcher"

        function toggleOn(screen: string): void { root.toggleLauncher(screen); }
        function toggle(): void { root.toggleLauncher(Compositor.focusedOutput); }
        function close(): void { root.launcherScreen = ""; }
    }

    IpcHandler {
        target: "quicksettings"

        function toggleOn(screen: string): void { root.toggleQuickSettings(screen); }
        function toggle(): void { root.toggleQuickSettings(Compositor.focusedOutput); }
        function close(): void { root.quickSettingsScreen = ""; }
    }


    IpcHandler {
        target: "calendar"

        function toggleOn(screen: string): void { root.toggleCalendar(screen); }
        function toggle(): void { root.toggleCalendar(Compositor.focusedOutput); }
        function close(): void { root.calendarScreen = ""; }
    }

    IpcHandler {
        target: "notifications"

        function toggleOn(screen: string): void { root.toggleNotifications(screen); }
        function toggle(): void { root.toggleNotifications(Compositor.focusedOutput); }
        function close(): void { root.notificationsScreen = ""; }
    }

    IpcHandler {
        target: "clipboard"

        function toggleOn(screen: string): void { root.toggleClipboard(screen); }
        function toggle(): void { root.toggleClipboard(Compositor.focusedOutput); }
        function close(): void { root.clipboardScreen = ""; }
        function wipe(): void { Clipboard.wipe(); }
    }

    IpcHandler {
        target: "powermenu"

        function toggleOn(screen: string): void { root.togglePowerMenu(screen); }
        function toggle(): void { root.togglePowerMenu(Compositor.focusedOutput); }
        function close(): void { root.powerMenuScreen = ""; }
    }

    IpcHandler {
        target: "settings"

        function toggleOn(screen: string): void { root.toggleSettings(screen); }
        function toggle(): void { root.toggleSettings(Compositor.focusedOutput); }
        function open(page: string): void { root.openSettings(Compositor.focusedOutput, page); }
        function page(name: string): void { root.settingsPage = name; }
        function close(): void { root.settingsScreen = ""; }
        // `export` is a reserved word in QML JS, hence the longer names.
        function exportCopy(): void { Settings.exportSettings(); }
        function resetDefaults(): void { Settings.resetToDefaults(); }
    }

    IpcHandler {
        target: "wallpaper"

        function toggleOn(screen: string): void { root.toggleWallpaper(screen); }
        function toggle(): void { root.toggleWallpaper(Compositor.focusedOutput); }
        function close(): void { root.wallpaperScreen = ""; }
        function set(path: string): void { Wallpaper.apply(path, Compositor.focusedOutput, ""); }
        function setFor(mode: string, path: string): void { Wallpaper.apply(path, Compositor.focusedOutput, mode); }
        // Open the picker on one theme's list: night | day.
        function pick(mode: string): void {
            root.toggleWallpaper(Compositor.focusedOutput, mode);
        }
    }
}
