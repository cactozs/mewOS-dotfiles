pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Cheap CPU/RAM/disk/uptime sampler for the bar meters and the desktop
// system widget. One shell call gathers everything every two seconds.
Singleton {
    id: root

    property real cpu: 0
    property real ram: 0
    property real ramUsedGb: 0
    property real ramTotalGb: 0
    property real disk: 0
    property real diskUsedGb: 0
    property real diskTotalGb: 0
    property real uptime: 0             // seconds
    property bool ready: false
    property var previous: null

    function sample(): void {
        if (proc.running)
            return;
        proc.running = true;
    }

    Process {
        id: proc

        command: ["sh", "-c",
            "cat /proc/stat; echo @@MEM; cat /proc/meminfo; "
            + "echo @@DF; df -Pk / | tail -n 1; echo @@UP; cat /proc/uptime"]

        stdout: StdioCollector {
            onStreamFinished: {
                const sections = { stat: "", mem: "", df: "", up: "" };
                let current = "stat";
                for (const line of text.split("\n")) {
                    if (line === "@@MEM") {
                        current = "mem";
                        continue;
                    }
                    if (line === "@@DF") {
                        current = "df";
                        continue;
                    }
                    if (line === "@@UP") {
                        current = "up";
                        continue;
                    }
                    sections[current] += line + "\n";
                }

                const statLines = sections.stat.split("\n");
                const cpuLine = statLines.find(line => line.startsWith("cpu "));
                if (cpuLine) {
                    const parts = cpuLine.trim().split(/\s+/).slice(1).map(Number);
                    const idle = (parts[3] ?? 0) + (parts[4] ?? 0);
                    const total = parts.reduce((sum, value) => sum + (Number.isFinite(value) ? value : 0), 0);
                    if (root.previous && total > root.previous.total) {
                        const totalDelta = total - root.previous.total;
                        const idleDelta = idle - root.previous.idle;
                        root.cpu = Math.max(0, Math.min(1, 1 - idleDelta / totalDelta));
                    }
                    root.previous = { total: total, idle: idle };
                }

                let memTotal = 0;
                let memAvailable = 0;
                for (const line of sections.mem.split("\n")) {
                    if (line.startsWith("MemTotal:"))
                        memTotal = parseInt(line.replace(/\D+/g, ""), 10);
                    else if (line.startsWith("MemAvailable:"))
                        memAvailable = parseInt(line.replace(/\D+/g, ""), 10);
                }
                if (memTotal > 0) {
                    root.ram = Math.max(0, Math.min(1, (memTotal - memAvailable) / memTotal));
                    root.ramTotalGb = memTotal / 1048576;
                    root.ramUsedGb = (memTotal - memAvailable) / 1048576;
                }

                const dfParts = sections.df.trim().split(/\s+/);
                if (dfParts.length >= 3) {
                    const totalKb = Number(dfParts[1]);
                    const usedKb = Number(dfParts[2]);
                    if (Number.isFinite(totalKb) && totalKb > 0 && Number.isFinite(usedKb)) {
                        root.disk = Math.max(0, Math.min(1, usedKb / totalKb));
                        root.diskTotalGb = totalKb / 1048576;
                        root.diskUsedGb = usedKb / 1048576;
                    }
                }

                const upText = sections.up.trim().split(/\s+/)[0] ?? "";
                const upValue = Number(upText);
                if (Number.isFinite(upValue))
                    root.uptime = upValue;

                root.ready = true;
            }
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: root.sample()
    }

    Component.onCompleted: root.sample()
}
