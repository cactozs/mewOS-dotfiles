pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Niri IPC bridge: workspaces, keyboard layouts and focused output.
Singleton {
    id: root

    property var workspaces: []
    property var keyboardLayouts: ({ names: [], currentIdx: 0 })

    // Focused window, for the bar's fullscreen auto-hide. niri does not flag
    // fullscreen directly; a fullscreen window loses its gaps and the bar's
    // exclusive zone, so its tile size matches the output's logical size.
    property var focusedWindow: null
    property bool focusDirty: false

    readonly property bool focusedFullscreen: {
        const w = root.focusedWindow;
        if (!w || w.is_floating || !w.layout || !Array.isArray(w.layout.tile_size))
            return false;
        const ws = root.workspaces.find(item => item.id === w.workspace_id);
        const output = ws ? ws.output : root.focusedOutput;
        let screen = null;
        for (let i = 0; i < Quickshell.screens.length; i++) {
            if (Quickshell.screens[i].name === output)
                screen = Quickshell.screens[i];
        }
        if (!screen)
            return false;
        const tile = w.layout.tile_size;
        return Math.abs(tile[0] - screen.width) <= 2
            && Math.abs(tile[1] - screen.height) <= 2;
    }

    readonly property string focusedOutput: {
        const focused = root.workspaces.find(w => w.is_focused);
        if (focused)
            return focused.output;
        const active = root.workspaces.find(w => w.is_active);
        if (active)
            return active.output;
        return Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "";
    }

    readonly property string currentLayout: root.layoutShortName(
        root.keyboardLayouts.names[root.keyboardLayouts.currentIdx] ?? "")

    readonly property var quitCommand: ["niri", "msg", "action", "quit",
        "--skip-confirmation"]

    property int reconnectDelay: 1000
    property bool wsDirty: false
    property bool kbDirty: false

    function layoutShortName(name: string): string {
        if (name === "")
            return "";
        const known = { "English (US)": "us", "Russian": "ru" };
        return known[name] ?? name.slice(0, 2).toLowerCase();
    }

    function workspacesFor(output: string): var {
        return root.workspaces
            .filter(w => w.output === output)
            .sort((a, b) => a.idx - b.idx);
    }

    function focusWorkspace(idx: int, output: string): void {
        const focused = root.workspaces.find(w => w.is_focused);
        if (focused && focused.output === output) {
            Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(idx)]);
            return;
        }
        Quickshell.execDetached(["sh", "-c",
            "niri msg action focus-monitor \"$0\" && niri msg action focus-workspace \"$1\"",
            output, String(idx)]);
    }

    function handleLine(line: string): void {
        if (line === "")
            return;
        let ev = null;
        try {
            ev = JSON.parse(line);
        } catch (e) {
            return;
        }
        if (!ev || typeof ev !== "object")
            return;
        root.reconnectDelay = 1000;

        if (ev.WorkspacesChanged) {
            const ws = ev.WorkspacesChanged?.workspaces;
            if (Array.isArray(ws))
                root.workspaces = ws;
        } else if (ev.WorkspaceActivated || ev.WorkspaceUrgencyChanged) {
            root.refreshWorkspaces();
        } else if (ev.WindowsChanged) {
            const windows = ev.WindowsChanged?.windows;
            if (Array.isArray(windows))
                root.focusedWindow = windows.find(w => w && w.is_focused) ?? null;
        } else if (ev.WindowFocusChanged || ev.WindowLayoutsChanged
                || ev.WindowOpenedOrChanged || ev.WindowClosed) {
            root.refreshFocused();
        } else if (ev.KeyboardLayoutsChanged) {
            const kl = ev.KeyboardLayoutsChanged?.keyboard_layouts;
            if (kl && typeof kl === "object") {
                root.keyboardLayouts = {
                    names: Array.isArray(kl.names) ? kl.names : [],
                    currentIdx: Number.isFinite(kl.current_idx) ? kl.current_idx : 0
                };
            }
        } else if (ev.KeyboardLayoutSwitched) {
            const idx = ev.KeyboardLayoutSwitched?.idx;
            if (!Number.isFinite(idx))
                return;
            const changed = idx !== root.keyboardLayouts.currentIdx;
            root.keyboardLayouts = {
                names: root.keyboardLayouts.names,
                currentIdx: idx
            };
            if (changed && root.keyboardLayouts.names.length > 0)
                Osd.show("layout", -1, root.currentLayout);
        }
    }

    function refreshWorkspaces(): void {
        if (wsProc.running)
            root.wsDirty = true;
        else
            wsProc.running = true;
    }

    function refreshKeyboardLayouts(): void {
        if (kbProc.running)
            root.kbDirty = true;
        else
            kbProc.running = true;
    }

    function refreshFocused(): void {
        if (focusProc.running)
            root.focusDirty = true;
        else
            focusProc.running = true;
    }

    function scheduleReconnect(): void {
        if (restartTimer.running) {
            restartTimer.restart();
            return;
        }
        restartTimer.interval = root.reconnectDelay;
        restartTimer.restart();
        root.reconnectDelay = Math.min(root.reconnectDelay * 2, 10000);
    }

    Process {
        id: streamProc

        command: ["niri", "msg", "-j", "event-stream"]
        running: true

        stdout: SplitParser {
            onRead: line => root.handleLine(line)
        }

        onExited: root.scheduleReconnect()
        onRunningChanged: {
            if (!streamProc.running && !restartTimer.running)
                root.scheduleReconnect();
        }
    }

    Timer {
        id: restartTimer
        interval: 1000
        onTriggered: streamProc.running = true
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: {
            if (!streamProc.running && !restartTimer.running)
                root.scheduleReconnect();
        }
    }

    Process {
        id: wsProc

        command: ["niri", "msg", "-j", "workspaces"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.workspaces = JSON.parse(text);
                } catch (e) {
                    console.warn("mew.aqua: niri workspaces parse failed:", e);
                }
            }
        }

        onExited: {
            if (!root.wsDirty)
                return;
            root.wsDirty = false;
            wsProc.running = true;
        }
    }

    Process {
        id: focusProc

        command: ["niri", "msg", "-j", "focused-window"]

        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim();
                if (raw === "") {
                    root.focusedWindow = null;
                    return;
                }
                try {
                    root.focusedWindow = JSON.parse(raw);
                } catch (e) {
                    root.focusedWindow = null;
                }
            }
        }

        onExited: {
            if (!root.focusDirty)
                return;
            root.focusDirty = false;
            focusProc.running = true;
        }
    }

    // No poll here: a fullscreen toggle arrives as WindowLayoutsChanged, which
    // already calls refreshFocused().
    Process {
        id: kbProc

        command: ["niri", "msg", "-j", "keyboard-layouts"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const kl = JSON.parse(text);
                    root.keyboardLayouts = {
                        names: kl.names ?? [],
                        currentIdx: kl.current_idx ?? 0
                    };
                } catch (e) {
                    console.warn("mew.aqua: niri keyboard layouts parse failed:", e);
                }
            }
        }

        onExited: {
            if (!root.kbDirty)
                return;
            root.kbDirty = false;
            kbProc.running = true;
        }
    }

    Component.onCompleted: {
        root.refreshWorkspaces();
        root.refreshKeyboardLayouts();
        root.refreshFocused();
    }
}
