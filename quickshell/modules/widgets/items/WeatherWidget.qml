import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Current weather from wttr.in: big icon and temperature, condition and
// feels-like, then today and the next two days with min/max.
Item {
    id: root

    anchors.fill: parent
    anchors.margins: Theme.s3

    readonly property var cur: Weather.current
    readonly property var days: Array.isArray(Weather.days) ? Weather.days : []
    readonly property int cellWidth: Math.floor((root.width - Theme.s2 * 2) / 3)

    Column {
        anchors.fill: parent
        spacing: Theme.s2

        Item {
            width: parent.width
            height: 64

            PixelIcon {
                id: weatherIcon

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                visible: Weather.hasData
                name: Weather.iconFor(root.cur ? root.cur.code : 0)
                color: Theme.signal
                accent: Theme.accent
                pixelSize: 4
            }

            PixelText {
                id: temp

                anchors.left: weatherIcon.visible ? weatherIcon.right : parent.left
                anchors.leftMargin: weatherIcon.visible ? Theme.s3 : 0
                anchors.verticalCenter: parent.verticalCenter
                text: Weather.hasData && root.cur ? root.cur.temp + "°" : "—"
                family: Theme.displayFont
                pixelSize: Theme.hero
                color: Theme.accent
                shadow: true
                shadowColor: Theme.shadow
                shadowOffset: Theme.unit
            }

            Column {
                anchors.left: temp.right
                anchors.leftMargin: Theme.s3
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                PixelText {
                    width: parent.width
                    text: Weather.hasData && root.cur
                        ? root.cur.desc
                        : (Weather.loading ? "обновляю…" : "нет данных")
                    pixelSize: Theme.body
                    color: Theme.text
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                PixelText {
                    width: parent.width
                    text: Weather.hasData && root.cur
                        ? "ощущ. " + root.cur.feels + "°"
                        : (Weather.error !== "" ? "сеть недоступна" : "")
                    family: Theme.monoFont
                    pixelSize: Theme.micro
                    color: Theme.muted
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }
        }

        Rule {
            width: parent.width
        }

        Row {
            width: parent.width
            spacing: Theme.s2
            visible: root.days.length > 0

            Repeater {
                model: root.days.slice(0, 3)

                Item {
                    id: dayCell

                    required property var modelData

                    width: root.cellWidth
                    height: 34

                    Column {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        PixelText {
                            text: Weather.dayLabel(dayCell.modelData.date)
                            family: Theme.monoFont
                            pixelSize: Theme.micro
                            color: Theme.muted
                        }

                        PixelText {
                            text: dayCell.modelData.min + "° / " + dayCell.modelData.max + "°"
                            pixelSize: Theme.body
                            color: Theme.text
                        }
                    }
                }
            }
        }

        PixelText {
            visible: root.days.length === 0
            text: "прогноз появится после обновления"
            family: Theme.monoFont
            pixelSize: Theme.micro
            color: Theme.muted
        }
    }
}
