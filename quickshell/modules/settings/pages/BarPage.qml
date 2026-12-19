import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// The bottom bar: its height is the one stored number, plus the preset steps
// the bar was designed around.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    SettingsCard {
        width: root.width
        title: "высота"

        Column {
            width: parent.width

            StepperRow {
                width: parent.width
                label: "высота панели"
                value: Settings.barHeight + " px"
                onMinus: Settings.barHeight = Math.max(36, Settings.barHeight - 4)
                onPlus: Settings.barHeight = Math.min(64, Settings.barHeight + 4)
            }

            Item {
                width: parent.width
                height: Theme.listRow

                Row {
                    x: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s1

                    Repeater {
                        model: [36, 40, 44, 52, 64]

                        delegate: PixelButton {
                            required property int modelData

                            width: 52
                            height: Theme.control
                            text: String(modelData)
                            active: Settings.barHeight === modelData
                            onClicked: Settings.barHeight = modelData
                        }
                    }
                }
            }

            CardNote {
                width: parent.width
                text: "панель считается снизу: 44 — стандарт, ниже 36 кот не помещается, "
                    + "выше 64 оболочка не пускает"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "что на панели"
        note: "слева вода и воркспейсы, справа статус и кнопки — их не выключить"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "панель на экране"
                icon: "layout"
                value: Settings.barHidden ? "скрыта" : "видна"
                checked: !Settings.barHidden
                onToggled: Settings.barHidden = !Settings.barHidden
            }

            SettingRow {
                width: parent.width
                label: "кот на кромке"
                icon: "paw"
                value: Settings.barCat ? "вкл" : "выкл"
                checked: Settings.barCat
                onToggled: Settings.barCat = !Settings.barCat
            }

            SettingRow {
                width: parent.width
                label: "рыбы в аквариуме"
                icon: "fish"
                value: Settings.barFish ? "вкл" : "выкл"
                checked: Settings.barFish
                onToggled: Settings.barFish = !Settings.barFish
            }

            CardNote {
                width: parent.width
                text: "лончер-аквариум · воркспейсы niri · часы · аквариум "
                    + "· нагрузка · трей · уведомления · быстрые настройки"
            }

            CardNote {
                width: parent.width
                text: "Mod+P прячет и возвращает панель целиком; состояние живёт "
                    + "в state/settings.json и переживает перезапуск оболочки"
            }
        }
    }
}
