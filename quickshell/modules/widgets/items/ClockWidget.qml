import Quickshell
import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Big pixel clock, current temperature in the accent colour and the date with
// a pink heart, centred in the card.
Item {
    id: root

    anchors.fill: parent
    anchors.margins: Theme.s3

    readonly property var weekdays: [
        "воскресенье", "понедельник", "вторник", "среда",
        "четверг", "пятница", "суббота"
    ]
    readonly property var months: [
        "января", "февраля", "марта", "апреля", "мая", "июня",
        "июля", "августа", "сентября", "октября", "ноября", "декабря"
    ]

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property string timeText: Qt.formatDateTime(clock.date,
        Settings.clock24h ? "HH:mm" : "h:mm AP")
    readonly property string dateText: root.weekdays[clock.date.getDay()] + ", "
        + clock.date.getDate() + " " + root.months[clock.date.getMonth()]

    Column {
        anchors.centerIn: parent
        spacing: Theme.s2

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.s3

            PixelText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.timeText
                family: Theme.displayFont
                pixelSize: Theme.hero
                color: Theme.clockColor
                shadow: true
                shadowColor: Theme.shadow
                shadowOffset: Theme.unit
            }

            PixelText {
                anchors.verticalCenter: parent.verticalCenter
                visible: Weather.hasData
                text: Weather.hasData && Weather.current ? Weather.current.temp + "°" : ""
                family: Theme.displayFont
                pixelSize: Theme.clock
                color: Theme.accent
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.s2

            PixelIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: "heart"
                color: Theme.dot
                accent: Theme.dot
                dark: Theme.dot
                pixelSize: 2
            }

            PixelText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.dateText
                family: Theme.monoFont
                pixelSize: Theme.body
                color: Theme.text
            }
        }
    }
}
