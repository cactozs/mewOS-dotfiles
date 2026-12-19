import Quickshell
import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"
import ".."

// Sunrise and sunset from the weather service's wttr.in astronomy block,
// with a daylight bar and a marker for the current time of day.
Item {
    id: root

    anchors.fill: parent
    anchors.margins: Theme.s3

    readonly property var astro: Weather.astronomy
    readonly property real rise: root.parseMinutes(root.astro ? root.astro.sunrise : "")
    readonly property real set: root.parseMinutes(root.astro ? root.astro.sunset : "")
    readonly property real dayLength: root.set > root.rise ? root.set - root.rise : 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property real nowMinutes: clock.date.getHours() * 60 + clock.date.getMinutes()
    readonly property real progress: {
        if (root.dayLength <= 0)
            return 0;
        return Math.max(0, Math.min(1, (root.nowMinutes - root.rise) / root.dayLength));
    }
    readonly property bool hasTimes: root.rise >= 0 && root.set >= 0 && root.dayLength > 0

    function parseMinutes(value: string): real {
        const m = /^(\d{1,2}):(\d{2})\s*(AM|PM)?$/i.exec(String(value).trim());
        if (!m)
            return -1;
        let h = parseInt(m[1], 10);
        const min = parseInt(m[2], 10);
        const ap = (m[3] ?? "").toUpperCase();
        if (ap === "AM") {
            if (h === 12)
                h = 0;
        } else if (ap === "PM") {
            if (h < 12)
                h += 12;
        }
        return h * 60 + min;
    }

    function clockText(minutes: real): string {
        if (minutes < 0)
            return "—";
        const h = Math.floor(minutes / 60);
        const m = Math.floor(minutes % 60);
        return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m;
    }

    function duration(minutes: real): string {
        const total = Math.max(0, Math.round(minutes));
        const h = Math.floor(total / 60);
        const m = total % 60;
        if (h > 0)
            return h + " ч " + (m < 10 ? "0" + m : m) + " мин";
        return m + " мин";
    }

    function remainingText(): string {
        if (!root.hasTimes)
            return "";
        if (root.nowMinutes < root.rise)
            return "до восхода " + root.duration(root.rise - root.nowMinutes);
        if (root.nowMinutes >= root.set)
            return "ночь";
        return "до заката " + root.duration(root.set - root.nowMinutes);
    }

    Column {
        anchors.fill: parent
        spacing: Theme.s2

        Item {
            width: parent.width
            height: 52

            Column {
                anchors.left: parent.left
                anchors.top: parent.top
                spacing: Theme.s1

                PixelText {
                    text: "восход"
                    family: Theme.monoFont
                    pixelSize: Theme.micro
                    color: Theme.muted
                }

                Row {
                    spacing: Theme.s1

                    PixelIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "sun"
                        color: Theme.signal
                        accent: Theme.signal
                        pixelSize: 2
                    }

                    PixelText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.clockText(root.rise)
                        family: Theme.displayFont
                        pixelSize: Theme.clock
                        color: Theme.signal
                    }
                }
            }

            Column {
                anchors.right: parent.right
                anchors.top: parent.top
                spacing: Theme.s1

                PixelText {
                    anchors.right: parent.right
                    text: "закат"
                    family: Theme.monoFont
                    pixelSize: Theme.micro
                    color: Theme.muted
                }

                Row {
                    anchors.right: parent.right
                    spacing: Theme.s1

                    PixelIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "moon"
                        color: Theme.accent
                        accent: Theme.accent
                        pixelSize: 2
                    }

                    PixelText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.clockText(root.set)
                        family: Theme.displayFont
                        pixelSize: Theme.clock
                        color: Theme.accent
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: 10

            MeterBar {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 6
                value: root.progress
                color: Theme.signal
            }

            Rectangle {
                visible: root.hasTimes
                width: 8
                height: 10
                x: Math.round((parent.width - 8) * root.progress / Theme.unit) * Theme.unit
                color: Theme.clockColor
            }
        }

        Item {
            width: parent.width
            height: 14

            PixelText {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.hasTimes ? "день " + root.duration(root.dayLength) : "нет данных о солнце"
                family: Theme.monoFont
                pixelSize: Theme.micro
                color: Theme.muted
            }

            PixelText {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.remainingText()
                family: Theme.monoFont
                pixelSize: Theme.micro
                color: Theme.text
            }
        }
    }
}
