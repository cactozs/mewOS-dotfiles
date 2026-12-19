import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Sound: the same wpctl state the bar and the volume keys use, so a change
// here is a change everywhere.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    Component.onCompleted: Audio.refreshDevices()

    SettingsCard {
        width: root.width
        title: "выход"

        Column {
            width: parent.width

            Item {
                width: parent.width
                height: 52

                PixelSlider {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: Theme.s2
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    label: "громкость"
                    icon: "volume"
                    color: Audio.effectiveMuted ? Theme.disabled : Theme.accent
                    value: Audio.volume
                    onMoved: value => Audio.setVolume(value)
                }
            }

            SettingRow {
                width: parent.width
                label: "выключить звук"
                icon: "volumeOff"
                value: Audio.muted ? "mute" : Audio.percent + "%"
                checked: Audio.muted
                onToggled: Audio.toggleMute()
            }

            Item {
                width: parent.width
                height: Theme.listRow

                Row {
                    x: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s1

                    PixelButton {
                        width: 56
                        height: Theme.control
                        text: "0%"
                        onClicked: Audio.setVolume(0)
                    }

                    PixelButton {
                        width: 56
                        height: Theme.control
                        text: "50%"
                        onClicked: Audio.setVolume(0.5)
                    }

                    PixelButton {
                        width: 56
                        height: Theme.control
                        text: "100%"
                        onClicked: Audio.setVolume(1)
                    }
                }
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "вход"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "микрофон"
                icon: "mic"
                value: Audio.micMuted ? "выкл" : "вкл"
                checked: !Audio.micMuted
                onToggled: Audio.toggleMicMute()
            }

            CardNote {
                width: parent.width
                text: "звук идёт через wpctl и слушается pactl, поэтому громкость "
                    + "с клавиш и отсюда — одно и то же значение"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "выход по умолчанию"
        note: "выбор сохраняется и возвращается при следующем запуске"

        Column {
            width: parent.width

            Repeater {
                model: Audio.sinks

                delegate: PanelRow {
                    required property var modelData

                    width: parent.width
                    label: modelData.description
                    icon: "volume"
                    marked: modelData.isDefault
                    value: modelData.isDefault ? "сейчас" : ""
                    onClicked: Audio.setDefaultSink(modelData.name)
                }
            }

            CardNote {
                width: parent.width
                visible: Audio.sinks.length === 0
                text: Audio.devicesRead ? "pactl не нашёл выходов" : "читаю устройства…"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "вход по умолчанию"
        note: "микрофон, в который пишут приложения по умолчанию"

        Column {
            width: parent.width

            Repeater {
                model: Audio.sources

                delegate: PanelRow {
                    required property var modelData

                    width: parent.width
                    label: modelData.description
                    icon: "mic"
                    marked: modelData.isDefault
                    value: modelData.isDefault ? "сейчас" : ""
                    onClicked: Audio.setDefaultSource(modelData.name)
                }
            }

            CardNote {
                width: parent.width
                visible: Audio.sources.length === 0
                text: Audio.devicesRead ? "pactl не нашёл входов" : "читаю устройства…"
            }
        }
    }
}
