pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Session caffeine mode: no idle lock and no screen blanking while the user is
// working. The state lives in settings, so it survives a shell restart and a
// reboot. A manual lock releases the inhibitors so the lock screen can still
// turn the display off; unlocking resumes them.
Singleton {
    id: root

    readonly property bool enabled: Settings.caffeine
    readonly property bool active: root.enabled && !LockAuth.locked

    function setEnabled(value: bool): void {
        if (Settings.caffeine === value)
            return;
        Settings.caffeine = value;
        Osd.show("caffeine", value ? 1 : 0, value ? "вкл" : "выкл");
    }

    function toggle(): void {
        root.setEnabled(!root.enabled);
    }

    IpcHandler {
        target: "caffeine"

        function toggle(): void { root.toggle(); }
        function enable(): void { root.setEnabled(true); }
        function disable(): void { root.setEnabled(false); }
        function status(): string { return root.enabled ? "on" : "off"; }
    }
}
