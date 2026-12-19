import Quickshell
import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Month grid with today marked in the accent colour. Arrows flip months,
// Monday is the first column. A note marks its day with a dot, and clicking a
// day opens that day in the calendar popup.
Item {
    id: root

    anchors.fill: parent
    anchors.margins: Theme.s3

    property int monthOffset: 0
    // Set by the widget frame: the popup opens on the screen the widget is on.
    property string screenName: ""

    readonly property var months: [
        "январь", "февраль", "март", "апрель", "май", "июнь",
        "июль", "август", "сентябрь", "октябрь", "ноябрь", "декабрь"
    ]

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property date shownDate: {
        const now = clock.date;
        return new Date(now.getFullYear(), now.getMonth() + root.monthOffset, 1);
    }
    readonly property int shownYear: root.shownDate.getFullYear()
    readonly property int shownMonth: root.shownDate.getMonth()
    readonly property string monthTitle: root.months[root.shownMonth] + " " + root.shownYear

    readonly property int cellW: Math.floor(grid.width / 7)
    readonly property int rowH: 22

    readonly property var cells: {
        const today = clock.date;
        const first = new Date(root.shownYear, root.shownMonth, 1);
        const startDay = (first.getDay() + 6) % 7; // monday = 0
        const daysInMonth = new Date(root.shownYear, root.shownMonth + 1, 0).getDate();
        const daysInPrev = new Date(root.shownYear, root.shownMonth, 0).getDate();
        const items = [];
        for (let i = 0; i < 42; i++) {
            const dayNumber = i - startDay + 1;
            let label = "";
            let inMonth = false;
            let isToday = false;
            if (dayNumber < 1) {
                label = String(daysInPrev + dayNumber);
            } else if (dayNumber > daysInMonth) {
                label = String(dayNumber - daysInMonth);
            } else {
                label = String(dayNumber);
                inMonth = true;
                isToday = today.getFullYear() === root.shownYear
                    && today.getMonth() === root.shownMonth
                    && today.getDate() === dayNumber;
            }
            items.push({
                label: label,
                inMonth: inMonth,
                isToday: isToday,
                weekend: i % 7 >= 5,
                key: CalendarNotes.key(new Date(root.shownYear, root.shownMonth, dayNumber))
            });
        }
        return items;
    }

    Column {
        anchors.fill: parent
        spacing: Theme.s1

        Item {
            width: parent.width
            height: 20

            PixelText {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.monthTitle
                pixelSize: Theme.body
                bold: true
                color: Theme.text
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.s1

                PixelButton {
                    width: 20
                    height: 20
                    icon: "arrowLeft"
                    onClicked: root.monthOffset -= 1
                }

                PixelButton {
                    width: 20
                    height: 20
                    icon: "arrowRight"
                    onClicked: root.monthOffset += 1
                }
            }
        }

        Item {
            width: parent.width
            height: 14

            Row {
                anchors.fill: parent

                Repeater {
                    model: ["пн", "вт", "ср", "чт", "пт", "сб", "вс"]

                    Item {
                        required property string modelData

                        width: root.cellW
                        height: 14

                        PixelText {
                            anchors.centerIn: parent
                            text: parent.modelData
                            family: Theme.monoFont
                            pixelSize: Theme.micro
                            color: Theme.muted
                        }
                    }
                }
            }
        }

        Grid {
            id: grid

            width: parent.width
            columns: 7
            rowSpacing: 0
            columnSpacing: 0

            Repeater {
                model: root.cells

                Item {
                    id: cell

                    required property var modelData

                    width: root.cellW
                    height: root.rowH

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        visible: cell.modelData.isToday
                        color: Theme.accent
                    }

                    PixelText {
                        anchors.centerIn: parent
                        text: cell.modelData.label
                        family: Theme.monoFont
                        pixelSize: Theme.body
                        color: cell.modelData.isToday
                            ? Theme.ink
                            : (cell.modelData.inMonth
                                ? (cell.modelData.weekend ? Theme.muted : Theme.text)
                                : Theme.disabled)
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 2
                        width: 4
                        height: 4
                        color: cell.modelData.isToday ? Theme.ink : Theme.accent
                        visible: CalendarNotes.has(cell.modelData.key)
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: cell.modelData.inMonth
                            ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            if (cell.modelData.inMonth)
                                Panels.openCalendarDay(root.screenName, cell.modelData.key);
                        }
                    }
                }
            }
        }
    }
}
