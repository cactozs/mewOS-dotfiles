import QtQuick
import Quickshell
import "../../../components"
import "../../../services"
import "../../../theme"

// Power: lock, idle timeouts, caffeine and the night light. All of it is
// already wired to services; this page is the place to see it together.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    Component.onCompleted: PowerProfile.refresh()

    function span(seconds: int): string {
        if (seconds < 60)
            return seconds + " с";
        const minutes = Math.floor(seconds / 60);
        const rest = seconds % 60;
        return rest === 0 ? minutes + " мин" : minutes + " мин " + rest + " с";
    }

    SettingsCard {
        width: root.width
        title: "блокировка"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "блокировка экрана"
                icon: "lock"
                value: Settings.lockEnabled ? "вкл" : "выкл"
                checked: Settings.lockEnabled
                onToggled: Settings.lockEnabled = !Settings.lockEnabled
            }

            StepperRow {
                width: parent.width
                label: "лок через"
                value: root.span(Settings.lockTimeout)
                onMinus: Settings.lockTimeout = Math.max(30, Settings.lockTimeout - 30)
                onPlus: Settings.lockTimeout = Math.min(3600, Settings.lockTimeout + 30)
            }

            StepperRow {
                width: parent.width
                label: "экран гаснет"
                value: root.span(Settings.monitorOffTimeout)
                onMinus: Settings.monitorOffTimeout = Math.max(60, Settings.monitorOffTimeout - 60)
                onPlus: Settings.monitorOffTimeout = Math.min(7200, Settings.monitorOffTimeout + 60)
            }

            PanelRow {
                width: parent.width
                label: "заблокировать сейчас"
                icon: "lock"
                value: "pam"
                onClicked: Quickshell.execDetached(["qs", "ipc", "call", "lock", "lock"])
            }

            CardNote {
                width: parent.width
                text: "таймауты соблюдают кафеин: пока он включён, ни лок, ни гашение "
                    + "не срабатывают, а ручная блокировка работает всегда"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "сессия"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "кафеин"
                icon: "coffee"
                value: Caffeine.active ? "держит сессию" : Caffeine.enabled ? "пауза" : ""
                checked: Caffeine.enabled
                onToggled: Caffeine.toggle()
            }

            SettingRow {
                width: parent.width
                label: "ночной свет"
                icon: "moon"
                value: NightLight.enabled ? "wlsunset" : ""
                checked: NightLight.enabled
                onToggled: NightLight.toggle()
            }

            StepperRow {
                width: parent.width
                label: "ночной свет, K"
                value: Settings.nightLightTemp + " K"
                onMinus: Settings.nightLightTemp = Math.max(2500, Settings.nightLightTemp - 100)
                onPlus: Settings.nightLightTemp = Math.min(6500, Settings.nightLightTemp + 100)
            }

            Item {
                width: parent.width
                height: Brightness.available ? 52 : 0
                visible: Brightness.available

                PixelSlider {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: Theme.s2
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    label: "яркость"
                    icon: "sun"
                    color: Theme.signal
                    value: Brightness.percent / 100
                    onMoved: value => Brightness.setPercent(value * 100)
                }
            }

            PanelRow {
                width: parent.width
                label: "погасить экраны"
                icon: "power"
                value: "niri"
                onClicked: Compositor.powerOffMonitors()
            }

            InfoRow {
                width: parent.width
                visible: Battery.present
                label: "батарея"
                icon: "battery"
                value: Math.round(Battery.percent * 100) + "%"
            }

            InfoRow {
                width: parent.width
                visible: Battery.present
                label: "время"
                icon: "battery"
                value: Battery.timeState
            }

            CardNote {
                width: parent.width
                visible: Battery.present && Battery.plugged
                text: "на зарядке время до разрядки не считается: оно появится в панели, "
                    + "как только ноут отключат от сети"
            }
        }
    }

    SettingsCard {
        width: root.width
        visible: PowerProfile.available
        title: "профиль питания"

        Column {
            width: parent.width

            Item {
                width: parent.width
                height: Theme.listRow

                Row {
                    x: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - Theme.s2 * 2
                    spacing: Theme.s1

                    Repeater {
                        model: PowerProfile.profiles

                        delegate: PixelButton {
                            required property string modelData

                            width: Theme.cellWidth(parent.width, 3, Theme.s1)
                            height: Theme.control
                            text: PowerProfile.shortLabel(modelData)
                            active: PowerProfile.current === modelData
                            onClicked: PowerProfile.setProfile(modelData)
                        }
                    }
                }
            }

            CardNote {
                width: parent.width
                text: "power-profiles-daemon ведёт amd_pstate; текущий — "
                    + PowerProfile.label(PowerProfile.current)
            }
        }
    }
}
