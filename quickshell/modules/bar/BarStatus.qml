import QtQuick
import "../../components"
import "../../services"
import "../../theme"

// Status readouts are bare. Only volume is a control, so only it grows a
// hover fill. Numbers are mono, the rest is quiet.
Row {
    id: root

    spacing: Theme.s3

    PixelIcon {
        anchors.verticalCenter: parent.verticalCenter
        visible: Caffeine.enabled
        name: "coffee"
        color: Theme.signal
        accent: Theme.signal
        pixelSize: 2
    }

    PixelIcon {
        anchors.verticalCenter: parent.verticalCenter
        visible: BluetoothState.available && BluetoothState.enabled
        name: "bluetooth"
        color: BluetoothState.connected ? Theme.accent : Theme.muted
        accent: BluetoothState.connected ? Theme.accent : Theme.muted
        pixelSize: 2
    }

    PixelIcon {
        anchors.verticalCenter: parent.verticalCenter
        name: Network.online ? "wifi" : "wifiOff"
        color: Network.online ? Theme.accent : Theme.disabled
        accent: Network.online ? Theme.accent : Theme.disabled
        pixelSize: 2
    }

    Item {
        id: volume

        anchors.verticalCenter: parent.verticalCenter
        width: Theme.control
        height: Theme.control

        property bool hovered: false

        Rectangle {
            anchors.fill: parent
            color: volume.hovered ? Theme.raised : "transparent"

            Behavior on color {
                enabled: Theme.motion
                ColorAnimation { duration: Theme.animFast }
            }
        }

        PixelIcon {
            anchors.centerIn: parent
            name: Audio.effectiveMuted ? "volumeOff" : "volume"
            color: Audio.effectiveMuted ? Theme.disabled : Theme.text
            accent: Audio.effectiveMuted ? Theme.disabled : Theme.accent
            pixelSize: 2
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: volume.hovered = true
            onExited: volume.hovered = false
            onClicked: Audio.toggleMute()
            onWheel: wheel => {
                Audio.setVolume(Audio.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05));
            }
        }
    }

    Item {
        id: battery

        anchors.verticalCenter: parent.verticalCenter
        visible: Battery.present
        implicitWidth: batteryRow.implicitWidth
        implicitHeight: Theme.control

        property bool hovered: false

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: -Theme.s1
            anchors.rightMargin: -Theme.s1
            color: battery.hovered ? Theme.raised : "transparent"

            Behavior on color {
                enabled: Theme.motion
                ColorAnimation { duration: Theme.animFast }
            }
        }

        Row {
            id: batteryRow

            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s1

            PixelIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: Battery.plugged ? "bolt" : "battery"
                color: Battery.plugged ? Theme.accent
                    : Battery.percent < 0.2 ? Theme.alert
                    : Theme.muted
                accent: Battery.plugged ? Theme.accent : Theme.muted
                pixelSize: 2
            }

            PixelText {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Battery.percent * 100) + "%"
                family: Theme.monoFont
                pixelSize: Theme.micro
                color: Theme.text
            }

            PixelText {
                anchors.verticalCenter: parent.verticalCenter
                visible: Battery.statusShort !== ""
                text: Battery.statusShort
                family: Theme.monoFont
                pixelSize: Theme.micro
                color: Theme.muted
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: battery.hovered = true
            onExited: battery.hovered = false
            onClicked: Panels.openSettings(Compositor.focusedOutput, "power")
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.s2
        visible: SystemStats.ready

        MiniMeter {
            anchors.verticalCenter: parent.verticalCenter
            value: SystemStats.cpu
            color: Theme.accent
            icon: "cpu"
        }

        MiniMeter {
            anchors.verticalCenter: parent.verticalCenter
            value: SystemStats.ram
            color: Theme.cool
            icon: "ram"
        }
    }

    PixelText {
        anchors.verticalCenter: parent.verticalCenter
        visible: Compositor.currentLayout !== ""
        text: Compositor.currentLayout
        family: Theme.monoFont
        pixelSize: Theme.micro
        color: Theme.muted
    }
}
