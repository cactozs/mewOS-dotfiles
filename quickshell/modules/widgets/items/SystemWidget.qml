import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"
import ".."

// CPU / RAM / disk / battery with coloured bars and an uptime line, in the
// spirit of a retro system monitor.
Item {
    id: root

    anchors.fill: parent
    anchors.margins: Theme.s3

    component MetricRow: Item {
        id: row

        property string label: ""
        property string value: ""
        property real fraction: 0
        property color color: Theme.accent

        implicitHeight: 28

        PixelText {
            anchors.left: parent.left
            anchors.top: parent.top
            text: row.label
            family: Theme.monoFont
            pixelSize: Theme.micro
            color: Theme.muted
        }

        PixelText {
            anchors.right: parent.right
            anchors.top: parent.top
            text: row.value
            family: Theme.monoFont
            pixelSize: Theme.micro
            color: Theme.text
            horizontalAlignment: Text.AlignRight
        }

        MeterBar {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 6
            value: row.fraction
            color: row.color
        }
    }

    function percent(value: real): string {
        return Math.round(Math.max(0, Math.min(1, value)) * 100) + "%";
    }

    function gb(value: real): string {
        return value.toFixed(1);
    }

    function uptimeText(seconds: real): string {
        const total = Math.max(0, Math.floor(seconds));
        const h = Math.floor(total / 3600);
        const m = Math.floor((total % 3600) / 60);
        if (h > 0)
            return "аптайм " + h + " ч " + m + " мин";
        return "аптайм " + m + " мин";
    }

    Column {
        anchors.fill: parent
        spacing: Theme.s2

        MetricRow {
            width: parent.width
            label: "ЦП"
            value: root.percent(SystemStats.cpu)
            fraction: SystemStats.cpu
            color: Theme.alert
        }

        MetricRow {
            width: parent.width
            label: "ОЗУ"
            value: root.gb(SystemStats.ramUsedGb) + "/" + root.gb(SystemStats.ramTotalGb) + " гб"
            fraction: SystemStats.ram
            color: Theme.accent
        }

        MetricRow {
            width: parent.width
            label: "ДИСК"
            value: root.gb(SystemStats.diskUsedGb) + "/" + root.gb(SystemStats.diskTotalGb) + " гб"
            fraction: SystemStats.disk
            color: Theme.p.mint
        }

        MetricRow {
            width: parent.width
            label: "БАТ"
            value: Battery.present
                ? Math.round(Battery.percent) + "%" + (Battery.charging ? " ↑" : "")
                : "—"
            fraction: Battery.present ? Battery.percent / 100 : 0
            color: Theme.signal
        }

        Rule {
            width: parent.width
        }

        Row {
            width: parent.width
            spacing: Theme.s2

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 8
                height: 8
                color: Battery.present && Battery.charging ? Theme.signal : Theme.p.mint
            }

            PixelText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.uptimeText(SystemStats.uptime)
                family: Theme.monoFont
                pixelSize: Theme.micro
                color: Theme.muted
            }
        }
    }
}
