pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick

// The one place the shell asks "where is the compositor state?". niri only:
// the shell used to also carry a mmsg (mango) bridge, removed as dead weight.
Singleton {
    id: root

    readonly property var workspaces: Niri.workspaces
    readonly property var keyboardLayouts: Niri.keyboardLayouts
    readonly property string focusedOutput: Niri.focusedOutput
    readonly property string currentLayout: Niri.currentLayout
    readonly property var quitCommand: Niri.quitCommand
    readonly property bool focusedFullscreen: Niri.focusedFullscreen

    function workspacesFor(output: string): var {
        return Niri.workspacesFor(output);
    }

    function focusWorkspace(idx: int, output: string): void {
        Niri.focusWorkspace(idx, output);
    }

    function powerOffMonitors(): void {
        Niri.powerOffMonitors();
    }

    function quit(): void {
        Niri.quit();
    }
}
