pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "../../services"

// Built-in lock screen. `qs ipc call lock lock` locks; only PAM unlocks.
QtObject {
    id: root

    // Idle and sleep go through lock(), which honours the auto-lock setting.
    // The IPC handler and the power menu use forceLock() so an explicit lock
    // always works, even when automatic locking is disabled.
    function forceLock(): void {
        if (sessionLock.locked)
            return;
        LockAuth.reset();
        sessionLock.locked = true;
        LockAuth.locked = true;
    }

    function lock(): void {
        if (!Settings.lockEnabled)
            return;
        root.forceLock();
    }

    property WlSessionLock sessionLock: WlSessionLock {
        id: lock

        reloadableId: "mew-aqua-lock"

        surface: Component {
            WlSessionLockSurface {
                LockSurface {
                    anchors.fill: parent
                }
            }
        }
    }

    property IdleMonitor idleLock: IdleMonitor {
        // Caffeine keeps working sessions awake, but never keeps the lock
        // screen itself lit: active is false while LockAuth.locked.
        enabled: Settings.lockEnabled && !Caffeine.active
        timeout: Settings.lockTimeout

        onIsIdleChanged: {
            if (isIdle)
                root.lock();
        }
    }

    property IdleMonitor idleMonitors: IdleMonitor {
        // Screen blanking is independent of auto-lock: disabling the lock
        // screen should not leave the display on forever.
        enabled: !Caffeine.active
        timeout: Settings.monitorOffTimeout

        onIsIdleChanged: {
            if (isIdle)
                Compositor.powerOffMonitors();
        }
    }

    property Process sleepInhibitor: Process {
        command: ["systemd-inhibit", "--what=sleep", "--mode=delay",
            "--who=mew.aqua", "--why=Lock screen", "sleep", "infinity"]
        running: true
    }

    // Processes are normally killed by Quickshell, but a failed/hot-reloaded
    // shell can leave the inhibitor behind. Stop it explicitly on teardown.
    Component.onDestruction: root.sleepInhibitor.running = false

    // A killed shell reparents its helper processes to systemd --user, where
    // they keep blocking suspend or holding a login1 dbus match. Scan once and
    // kill only helpers that are not children of this shell.
    property Process orphanedHelpers: Process {
        command: ["ps", "-eo", "pid=,ppid=,args="]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const own = String(Quickshell.processId);
                for (const raw of text.split("\n")) {
                    const line = raw.trim();
                    if (line === "")
                        continue;
                    const match = line.match(/^(\d+)\s+(\d+)\s+(.*)$/);
                    if (!match || match[2] === own)
                        continue;
                    const args = match[3];
                    const inhibitor = args.includes("systemd-inhibit")
                        && args.includes("--what=sleep")
                        && args.includes("--mode=delay")
                        && (args.includes("--who=mew.aqua")
                            || args.includes("--who=quickshell"));
                    const watcher = args.includes("dbus-monitor")
                        && args.includes("login1.Manager")
                        && args.includes("PrepareForSleep");
                    if (inhibitor || watcher)
                        Quickshell.execDetached(["kill", match[1]]);
                }
            }
        }
    }

    property Process sleepWatcher: Process {
        command: ["stdbuf", "-oL", "dbus-monitor", "--system",
            "type='signal',interface='org.freedesktop.login1.Manager',member='PrepareForSleep'"]
        running: true

        stdout: SplitParser {
            property bool armed: false

            onRead: line => {
                if (line.includes("member=PrepareForSleep")) {
                    armed = true;
                    return;
                }
                if (!armed)
                    return;
                armed = false;
                if (line.trim() === "boolean true") {
                    root.lock();
                    sleepRelease.start();
                } else {
                    sleepInhibitor.running = true;
                }
            }
        }

        onExited: sleepRestart.restart()
    }

    property Timer sleepRelease: Timer {
        interval: 150
        onTriggered: sleepInhibitor.running = false
    }

    property Timer sleepRestart: Timer {
        interval: 2000
        onTriggered: sleepWatcher.running = true
    }

    property IpcHandler ipc: IpcHandler {
        target: "lock"

        function lock(): void {
            root.forceLock();
        }
    }

    property Timer unlockDelay: Timer {
        interval: 200
        onTriggered: {
            sessionLock.locked = false;
            LockAuth.locked = false;
        }
    }

    property Connections auth: Connections {
        target: LockAuth

        function onUnlocked(): void {
            unlockDelay.restart();
        }
    }
}
