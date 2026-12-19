import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Weather: wttr.in current conditions and a three-day outlook. The city is a
// preference; empty lets wttr.in pick the place by IP. Weather caches the last
// answer in state/weather.json, so the page opens with something to show.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    function applyCity(): void {
        const next = cityField.text.trim();
        if (next === Settings.weatherCity) {
            Weather.refresh();
            return;
        }
        Settings.weatherCity = next;
    }

    function clock(ms: real): string {
        if (!ms)
            return "";
        const d = new Date(ms);
        const pad = n => (n < 10 ? "0" : "") + n;
        return pad(d.getHours()) + ":" + pad(d.getMinutes());
    }

    Component.onCompleted: cityField.text = Settings.weatherCity

    SettingsCard {
        width: root.width
        title: "город"

        Column {
            width: parent.width

            Item {
                width: parent.width
                height: 44

                PixelInput {
                    id: cityField

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: Theme.s2
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    placeholder: "пусто — по сети, или город"

                    onAccepted: root.applyCity()
                    onEscapePressed: cityField.text = Settings.weatherCity
                }
            }

            PanelRow {
                width: parent.width
                label: Weather.loading ? "обновляю…" : "обновить погоду"
                icon: "restart"
                value: Weather.updatedAt > 0 ? root.clock(Weather.updatedAt) : ""
                onClicked: Weather.refresh()
            }

            InfoRow {
                width: parent.width
                label: "место"
                icon: "sun"
                value: Weather.place !== ""
                    ? Weather.place
                    : (Weather.loading ? "…" : "—")
            }

            CardNote {
                width: parent.width
                text: "город хранится в настройках; пустое поле — wttr.in ищет место "
                    + "по сети. enter применяет город, ответ кэшируется в state/weather.json"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "сейчас"

        Column {
            width: parent.width
            spacing: Theme.s1

            Item {
                visible: Weather.hasData
                width: parent.width
                height: visible ? 76 : 0

                PixelIcon {
                    id: weatherIcon

                    anchors.left: parent.left
                    anchors.leftMargin: Theme.s3
                    anchors.verticalCenter: parent.verticalCenter
                    name: Weather.iconFor(Weather.current ? Weather.current.code : 0)
                    color: Theme.signal
                    accent: Theme.accent
                    pixelSize: 4
                }

                PixelText {
                    id: bigTemp

                    anchors.left: weatherIcon.right
                    anchors.leftMargin: Theme.s3
                    anchors.verticalCenter: parent.verticalCenter
                    text: Weather.current ? Weather.current.temp + "°" : ""
                    family: Theme.monoFont
                    pixelSize: Theme.hero
                    bold: true
                    color: Theme.clockColor
                }

                Column {
                    anchors.left: bigTemp.right
                    anchors.leftMargin: Theme.s3
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.s3
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    PixelText {
                        width: parent.width
                        text: Weather.current ? Weather.current.desc : ""
                        pixelSize: Theme.title
                        color: Theme.text
                        elide: Text.ElideRight
                    }

                    PixelText {
                        width: parent.width
                        visible: Weather.days.length > 0
                        text: Weather.days.length > 0
                            ? "от " + Weather.days[0].min + "° до " + Weather.days[0].max + "°"
                            : ""
                        family: Theme.monoFont
                        pixelSize: Theme.micro
                        color: Theme.muted
                    }
                }
            }

            InfoRow {
                width: parent.width
                visible: Weather.hasData
                label: "ощущается"
                icon: "sun"
                value: Weather.current ? Weather.current.feels + "°" : ""
            }

            InfoRow {
                width: parent.width
                visible: Weather.hasData
                label: "влажность"
                icon: "drop"
                value: Weather.current ? Weather.current.humidity + "%" : ""
            }

            InfoRow {
                width: parent.width
                visible: Weather.hasData
                label: "ветер"
                icon: "bubble"
                value: Weather.current
                    ? Weather.current.wind + " км/ч " + Weather.current.windDir
                    : ""
            }

            CardNote {
                width: parent.width
                visible: !Weather.hasData && Weather.loading
                text: "спрашиваю wttr.in…"
            }

            CardNote {
                width: parent.width
                visible: Weather.error !== ""
                color: Theme.alert
                text: Weather.error
            }

            CardNote {
                width: parent.width
                visible: Weather.updatedAt > 0
                text: "обновлено " + root.clock(Weather.updatedAt)
            }
        }
    }

    SettingsCard {
        width: root.width
        visible: Weather.days.length > 0
        title: "на три дня"

        Column {
            width: parent.width

            Repeater {
                model: Weather.days

                delegate: Item {
                    id: dayRow

                    required property var modelData
                    required property int index

                    width: parent.width
                    height: Theme.listRow

                    PixelIcon {
                        id: dayIcon

                        anchors.left: parent.left
                        anchors.leftMargin: Theme.s2
                        anchors.verticalCenter: parent.verticalCenter
                        name: Weather.iconFor(dayRow.modelData.code)
                        color: dayRow.index === 0 ? Theme.signal : Theme.muted
                        accent: Theme.accent
                        pixelSize: 2
                    }

                    Column {
                        anchors.left: dayIcon.right
                        anchors.leftMargin: Theme.s2
                        anchors.right: dayRange.left
                        anchors.rightMargin: Theme.s2
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 0

                        PixelText {
                            width: parent.width
                            text: Weather.dayLabel(dayRow.modelData.date)
                            pixelSize: Theme.body
                            bold: dayRow.index === 0
                            color: Theme.text
                        }

                        PixelText {
                            width: parent.width
                            visible: dayRow.modelData.desc !== ""
                            text: dayRow.modelData.desc
                            pixelSize: Theme.micro
                            color: Theme.muted
                            elide: Text.ElideRight
                        }
                    }

                    PixelText {
                        id: dayRange

                        anchors.right: parent.right
                        anchors.rightMargin: Theme.s2
                        anchors.verticalCenter: parent.verticalCenter
                        text: dayRow.modelData.min + "° / " + dayRow.modelData.max + "°"
                        family: Theme.monoFont
                        pixelSize: Theme.micro
                        color: Theme.text
                    }

                    Rule {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        visible: dayRow.index !== Weather.days.length - 1
                        color: Theme.alpha(Theme.line, 0.45)
                    }
                }
            }
        }
    }
}
