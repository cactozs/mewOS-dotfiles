import QtQuick
import Quickshell
import Quickshell.Io
import "../../../components"
import "../../../services"
import "../../../theme"

// About: what this shell is running on. One shell call gathers the text so the
// page does not hammer dbus or /proc for a static readout.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    property var info: []
    property bool confirmReset: false

    function resetAll(): void {
        if (!root.confirmReset) {
            root.confirmReset = true;
            return;
        }
        root.confirmReset = false;
        Settings.resetToDefaults();
    }

    function load(): void {
        if (infoProc.running)
            return;
        infoProc.running = true;
    }

    Component.onCompleted: root.load()

    Process {
        id: infoProc

        command: ["sh", "-c",
            "printf 'хост\\t%s\\n' \"$(uname -n)\"; "
            + "printf 'система\\t%s\\n' \"$(bgrep --no-config -m 1 '^PRETTY_NAME' /etc/os-release"
            + " | cut -d= -f2- | tr -d '\\\"')\"; "
            + "printf 'ядро\\t%s\\n' \"$(uname -r)\"; "
            + "printf 'uptime\\t%s\\n' \"$(uptime -p 2>/dev/null | sed 's/^up //')\"; "
            + "printf 'сессия\\t%s\\n' \"$XDG_CURRENT_DESKTOP · $XDG_SESSION_TYPE\"; "
            + "printf 'оболочка\\t%s\\n' \"mew.aqua · Quickshell\"; "
            + "printf 'niri\\t%s\\n' \"$(niri --version 2>/dev/null | head -1)\""]

        stdout: StdioCollector {
            onStreamFinished: {
                const rows = [];
                for (const line of text.split("\n")) {
                    if (line.trim() === "")
                        continue;
                    const parts = line.split("\t");
                    rows.push({
                        label: parts[0] ?? "",
                        value: (parts[1] ?? "").trim()
                    });
                }
                root.info = rows;
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "система"

        Column {
            width: parent.width

            Repeater {
                model: root.info

                delegate: InfoRow {
                    required property var modelData

                    width: parent.width
                    label: modelData.label
                    value: modelData.value !== "" ? modelData.value : "—"
                }
            }

            CardNote {
                width: parent.width
                visible: root.info.length === 0
                text: "собираю сведения о системе…"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "нагрузка"

        Column {
            width: parent.width

            Item {
                width: parent.width
                height: Theme.listRow

                Row {
                    x: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s2

                    Item {
                        width: 26
                        height: Theme.listRow

                        MiniMeter {
                            anchors.verticalCenter: parent.verticalCenter
                            icon: "cpu"
                            value: SystemStats.cpu
                            color: Theme.accent
                        }
                    }

                    PixelText {
                        width: 88
                        height: Theme.listRow
                        verticalAlignment: Text.AlignVCenter
                        text: "cpu " + Math.round(SystemStats.cpu * 100) + "%"
                        family: Theme.monoFont
                        pixelSize: Theme.micro
                        color: Theme.muted
                    }

                    Item {
                        width: 26
                        height: Theme.listRow

                        MiniMeter {
                            anchors.verticalCenter: parent.verticalCenter
                            icon: "ram"
                            value: SystemStats.ram
                            color: Theme.signal
                        }
                    }

                    PixelText {
                        width: 88
                        height: Theme.listRow
                        verticalAlignment: Text.AlignVCenter
                        text: "ram " + Math.round(SystemStats.ram * 100) + "%"
                        family: Theme.monoFont
                        pixelSize: Theme.micro
                        color: Theme.muted
                    }
                }
            }

            PanelRow {
                width: parent.width
                label: "перекрасить всё заново"
                icon: "drop"
                value: "matugen"
                onClicked: SystemTheme.applyAll()
            }

            CardNote {
                width: parent.width
                text: "mew.aqua: пиксельный аквариум для niri; цвета считаются из обоев, "
                    + "состояние лежит в state/settings.json"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "настройки"

        Column {
            width: parent.width

            PanelRow {
                width: parent.width
                label: "сохранить копию"
                icon: "clipboard"
                value: "state/settings-export.json"
                onClicked: Settings.exportSettings()
            }

            PanelRow {
                width: parent.width
                label: root.confirmReset ? "точно сбросить всё?" : "сбросить настройки"
                icon: "restart"
                value: root.confirmReset ? "ещё раз" : ""
                danger: root.confirmReset
                onClicked: root.resetAll()
            }

            CardNote {
                width: parent.width
                text: "копия ложится рядом с settings.json; сброс возвращает тему, панель, "
                    + "обои, таймауты, звук и ночной свет к дефолтам"
            }
        }
    }
}
