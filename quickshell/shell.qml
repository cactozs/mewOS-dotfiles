import Quickshell
import QtQuick
import "components"
import "modules/bar"
import "modules/calendar"
import "modules/clipboard"
import "modules/launcher"
import "modules/lock"
import "modules/notifs"
import "modules/osd"
import "modules/powermenu"
import "modules/quicksettings"
import "modules/settings"
import "modules/wallpaper"
import "modules/widgets"
import "services"

// mew.aqua — pixel aquarium shell for niri.
ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    Variants {
        model: Quickshell.screens

        OsdPill {}
    }

    Variants {
        model: Quickshell.screens

        Launcher {}
    }

    Variants {
        model: Quickshell.screens

        CalendarPanel {}
    }

    Variants {
        model: Quickshell.screens

        PowerMenu {}
    }

    Variants {
        model: Quickshell.screens

        QuickSettings {}
    }

    Variants {
        model: Quickshell.screens

        NotifCenter {}
    }

    Variants {
        model: Quickshell.screens

        ClipboardPanel {}
    }

    Variants {
        model: Quickshell.screens

        SettingsApp {}
    }

    Variants {
        model: Quickshell.screens

        WallpaperPicker {}
    }

    Variants {
        model: Quickshell.screens

        WallpaperDrop {}
    }

    Variants {
        model: Quickshell.screens

        WidgetLayer {}
    }

    NotifToasts {}

    IdleKeeper {}

    LockScreen {}

    // The wallpaper decides the palette, so a fresh start without
    // style/Colors.json regenerates it once awww reports the current image.
    Connections {
        target: Wallpaper

        function onCurrentChanged(): void {
            Matugen.sync(Wallpaper.current);
        }
    }

    Component.onCompleted: {
        // Wake lazy singletons used only by IPC or timers.
        Settings.themeMode;
        AutoTheme.enabled;
        Compositor.workspaces;
        Caffeine.enabled;
        Panels.launcherShown;
        Notifs.unread;
        Wallpaper.boot();
        SystemTheme.applyAll();
        Matugen.sync(Wallpaper.current);
        // New singletons that only show up through bindings inside panels.
        DesktopWidgets.shown;
        Media.title;
        BluetoothState.enabled;
        PowerProfile.current;
    }
}
