import QtQuick
import Quickshell
import "../../components"
import "../../services"
import "../../theme"

// Digits only: Silkscreen has no Cyrillic. Date sits in mono next to it.
Item {
    id: root

    signal clicked()

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Theme.s2

        PixelText {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, Settings.clock24h ? "HH:mm" : "h:mm AP")
            family: Theme.displayFont
            pixelSize: Theme.clock
            color: Theme.clockColor
        }

        PixelText {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "dd.MM")
            family: Theme.monoFont
            pixelSize: Theme.micro
            color: Theme.muted
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
