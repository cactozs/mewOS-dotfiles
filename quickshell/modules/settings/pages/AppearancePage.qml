import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Appearance: the shell's own look. Everything here is a stored preference,
// written straight into state/settings.json by services/Settings.qml.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    // Steps an "HH:MM" string by `delta` minutes, wrapping at midnight.
    function shift(hhmm: string, delta: int): string {
        const parts = String(hhmm).split(":");
        const now = parseInt(parts[0], 10) * 60 + parseInt(parts[1], 10);
        const total = ((now + delta) % 1440 + 1440) % 1440;
        const h = Math.floor(total / 60);
        const m = total % 60;
        return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m;
    }

    SettingsCard {
        width: root.width
        title: "тема"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "дневная тема"
                icon: "sun"
                value: Settings.themeMode === "day" ? "день" : "ночь"
                checked: Settings.themeMode === "day"
                onToggled: {
                    Settings.autoTheme = false;
                    Settings.themeMode = Settings.themeMode === "day" ? "night" : "day";
                }
            }

            SettingRow {
                width: parent.width
                label: "тема по расписанию"
                icon: "moon"
                value: Settings.autoTheme
                    ? Settings.dayStart + "–" + Settings.nightStart : "выкл"
                checked: Settings.autoTheme
                onToggled: Settings.autoTheme = !Settings.autoTheme
            }

            StepperRow {
                width: parent.width
                visible: Settings.autoTheme
                label: "день с"
                value: Settings.dayStart
                onMinus: Settings.dayStart = root.shift(Settings.dayStart, -30)
                onPlus: Settings.dayStart = root.shift(Settings.dayStart, 30)
            }

            StepperRow {
                width: parent.width
                visible: Settings.autoTheme
                label: "ночь с"
                value: Settings.nightStart
                onMinus: Settings.nightStart = root.shift(Settings.nightStart, -30)
                onPlus: Settings.nightStart = root.shift(Settings.nightStart, 30)
            }

            SettingRow {
                width: parent.width
                label: "24-часовой формат"
                icon: "calendar"
                value: Settings.clock24h ? "18:40" : "6:40 PM"
                checked: Settings.clock24h
                onToggled: Settings.clock24h = !Settings.clock24h
            }

            SettingRow {
                width: parent.width
                label: "анимации"
                icon: "bubble"
                value: Settings.motion ? "вкл" : "выкл"
                checked: Settings.motion
                onToggled: Settings.motion = !Settings.motion
            }

            SettingRow {
                width: parent.width
                label: "окрашивать систему"
                icon: "drop"
                value: "gtk · qt · foot"
                checked: Settings.systemTheme
                onToggled: {
                    Settings.systemTheme = !Settings.systemTheme;
                    SystemTheme.applyAll();
                }
            }

            PanelRow {
                width: parent.width
                label: "перекрасить системные темы"
                icon: "restart"
                value: "сейчас"
                onClicked: SystemTheme.applyAll()
            }

            CardNote {
                width: parent.width
                text: "палитру считает matugen из обоев; дневная и ночная темы красят "
                    + "niri, foot, gtk, qt и bat вместе"
            }
        }
    }
}
