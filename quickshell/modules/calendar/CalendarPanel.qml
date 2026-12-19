import Quickshell
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

PixelPopup {
    id: root

    open: Panels.calendarScreen === root.screenName
    panelWidth: 360
    // Six week rows plus the optional "back to today" row: the plate measures
    // itself instead of leaving a strip of empty water at the bottom.
    autoHeight: true
    panelNamespace: "quickshell:mew-calendar"
    onCloseRequested: Panels.closeAll()

    property int monthOffset: 0
    // "YYYY-MM-DD" of the day whose note is open; empty hides the editor.
    property string selectedKey: ""

    readonly property var shownDate: {
        const now = new Date();
        return new Date(now.getFullYear(), now.getMonth() + root.monthOffset, 1);
    }
    readonly property int shownYear: shownDate.getFullYear()
    readonly property int shownMonth: shownDate.getMonth()
    readonly property string monthName: {
        const names = [
            "январь", "февраль", "март", "апрель", "май", "июнь",
            "июль", "август", "сентябрь", "октябрь", "ноябрь", "декабрь"
        ];
        return names[root.shownMonth];
    }

    readonly property string selectedTitle: {
        if (root.selectedKey === "")
            return "";
        const genitive = [
            "января", "февраля", "марта", "апреля", "мая", "июня",
            "июля", "августа", "сентября", "октября", "ноября", "декабря"
        ];
        const parts = root.selectedKey.split("-");
        return Number(parts[2]) + " " + genitive[Number(parts[1]) - 1] + " " + parts[0];
    }

    readonly property var cells: {
        const first = new Date(root.shownYear, root.shownMonth, 1);
        let startDay = first.getDay(); // 0 sun
        startDay = (startDay + 6) % 7; // monday = 0
        const daysInMonth = new Date(root.shownYear, root.shownMonth + 1, 0).getDate();
        const daysInPrev = new Date(root.shownYear, root.shownMonth, 0).getDate();
        const today = new Date();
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
                key: CalendarNotes.key(new Date(root.shownYear, root.shownMonth, dayNumber))
            });
        }
        return items;
    }

    function offsetFor(k: string): int {
        const parts = k.split("-");
        const now = new Date();
        return (Number(parts[0]) - now.getFullYear()) * 12
            + (Number(parts[1]) - 1 - now.getMonth());
    }

    function selectDay(k: string): void {
        root.selectedKey = k;
        noteEdit.text = CalendarNotes.note(k);
    }

    onOpenChanged: {
        if (!root.open)
            return;
        if (Panels.calendarDate === "") {
            root.monthOffset = 0;
            root.selectedKey = "";
            noteEdit.text = "";
            return;
        }
        root.monthOffset = root.offsetFor(Panels.calendarDate);
        root.selectDay(Panels.calendarDate);
    }

    PanelTitle {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        title: "календарь"
        icon: "calendar"
    }

    Item {
        id: nav

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.topMargin: Theme.s2
        height: 24

        PixelText {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: root.monthName + " " + root.shownYear
            pixelSize: Theme.title
            bold: true
            color: Theme.text
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s1

            PixelButton {
                width: 24
                height: 24
                icon: "arrowLeft"
                onClicked: root.monthOffset -= 1
            }

            PixelButton {
                width: 24
                height: 24
                icon: "arrowRight"
                onClicked: root.monthOffset += 1
            }
        }
    }

    Grid {
        id: weekdays

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: nav.bottom
        anchors.topMargin: Theme.s2
        columns: 7
        columnSpacing: Theme.s1
        rowSpacing: Theme.s1

        Repeater {
            model: ["пн", "вт", "ср", "чт", "пт", "сб", "вс"]

            Item {
                required property string modelData

                width: Theme.cellWidth(weekdays.width, 7, Theme.s1)
                height: 16

                PixelText {
                    anchors.centerIn: parent
                    text: modelData
                    pixelSize: Theme.micro
                    color: modelData === "сб" || modelData === "вс"
                        ? Theme.dot : Theme.muted
                }
            }
        }
    }

    Grid {
        id: days

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: weekdays.bottom
        anchors.topMargin: Theme.s1
        columns: 7
        columnSpacing: Theme.s1
        rowSpacing: Theme.s1

        Repeater {
            model: root.cells

            Item {
                id: day

                required property var modelData

                width: Theme.cellWidth(days.width, 7, Theme.s1)
                height: 32

                property bool hovered: false
                readonly property bool selected: root.selectedKey === day.modelData.key

                Rectangle {
                    anchors.fill: parent
                    color: day.selected ? Theme.line
                        : day.hovered ? Theme.raised : "transparent"

                    Behavior on color {
                        enabled: Theme.motion
                        ColorAnimation { duration: Theme.animFast }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: Theme.border
                    color: Theme.signal
                    visible: day.modelData.isToday
                }

                // A note on the day.
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: Theme.border * 2
                    width: Theme.border
                    height: Theme.border
                    color: Theme.accent
                    visible: CalendarNotes.has(day.modelData.key)
                }

                PixelText {
                    anchors.centerIn: parent
                    text: day.modelData.label
                    family: Theme.monoFont
                    pixelSize: Theme.micro
                    bold: day.modelData.isToday
                    color: day.modelData.isToday ? Theme.signal
                        : day.modelData.inMonth ? Theme.text
                        : Theme.disabled
                    horizontalAlignment: Text.AlignHCenter
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: day.modelData.inMonth ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onEntered: day.hovered = true
                    onExited: day.hovered = false
                    onClicked: {
                        if (day.modelData.inMonth)
                            root.selectDay(day.modelData.key);
                    }
                }
            }
        }
    }

    Row {
        id: todayRow

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: days.bottom
        anchors.topMargin: Theme.s2
        // Shown only when browsing another month; height 0 keeps the plate
        // from measuring an invisible row.
        visible: root.monthOffset !== 0
        height: root.monthOffset !== 0 ? Theme.control : 0

        PixelButton {
            width: 96
            height: Theme.control
            text: "сегодня"
            onClicked: root.monthOffset = 0
        }
    }

    Column {
        id: editor

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: todayRow.bottom
        anchors.topMargin: Theme.s2
        // Height 0 keeps the plate from measuring a hidden editor.
        visible: root.selectedKey !== ""
        height: root.selectedKey !== "" ? implicitHeight : 0
        spacing: Theme.s1

        Item {
            width: parent.width
            height: 20

            PixelText {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.selectedTitle
                pixelSize: Theme.body
                bold: true
                color: Theme.text
            }

            PixelButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: 20
                text: "очистить"
                onClicked: noteEdit.text = ""
            }
        }

        Flickable {
            id: view

            width: parent.width
            height: 96
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentWidth: width
            contentHeight: noteEdit.contentHeight

            PixelText {
                visible: noteEdit.text === ""
                text: "заметка в markdown…"
                pixelSize: Theme.body
                color: Theme.muted
            }

            TextEdit {
                id: noteEdit

                width: view.width
                height: Math.max(view.height, contentHeight)

                color: Theme.text
                font.family: Theme.monoFont
                font.pixelSize: Theme.body
                font.hintingPreference: Font.PreferFullHinting
                renderType: Text.NativeRendering
                wrapMode: TextEdit.Wrap
                textFormat: TextEdit.PlainText
                selectByMouse: true
                selectionColor: Theme.dot
                selectedTextColor: Theme.ink
                activeFocusOnPress: true

                onTextChanged: {
                    if (root.selectedKey !== ""
                            && noteEdit.text !== CalendarNotes.note(root.selectedKey))
                        CalendarNotes.setNote(root.selectedKey, noteEdit.text);
                }
            }
        }

        Rectangle {
            width: parent.width
            height: Theme.border
            color: noteEdit.activeFocus ? Theme.accent : Theme.line
        }
    }
}
