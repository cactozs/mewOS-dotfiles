import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Bluetooth: adapter switch, discovery and the device list. Pairing and
// connecting go through BlueZ; the shell only sends connect/disconnect/pair.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    function deviceState(entry): string {
        if (entry.connected)
            return entry.battery >= 0 ? entry.battery + "%" : "подключено";
        if (entry.paired)
            return "спарено";
        return "не спарено";
    }

    SettingsCard {
        width: root.width
        title: "адаптер"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "bluetooth"
                icon: "bluetooth"
                value: !BluetoothState.available ? "нет адаптера"
                    : BluetoothState.enabled ? "вкл" : "выкл"
                checked: BluetoothState.enabled
                onToggled: BluetoothState.toggle()
            }

            SettingRow {
                width: parent.width
                visible: BluetoothState.available && BluetoothState.enabled
                label: "поиск устройств"
                icon: "search"
                value: BluetoothState.discovering ? "ищу…" : ""
                checked: BluetoothState.discovering
                onToggled: BluetoothState.setDiscovering(!BluetoothState.discovering)
            }

            CardNote {
                width: parent.width
                text: !BluetoothState.available
                    ? "BlueZ не отдал адаптер: проверь bluetooth.service"
                    : "выключенный адаптер не жрёт батарею и не отвечает на запросы"
            }
        }
    }

    SettingsCard {
        width: root.width
        visible: BluetoothState.available && BluetoothState.enabled
        title: "устройства"

        Column {
            width: parent.width

            Repeater {
                model: BluetoothState.devices

                delegate: PanelRow {
                    required property var modelData

                    width: parent.width
                    label: modelData.name
                    icon: "bluetooth"
                    value: root.deviceState(modelData)
                    marked: modelData.connected
                    onClicked: BluetoothState.toggleDevice(modelData)
                }
            }

            CardNote {
                width: parent.width
                visible: BluetoothState.devices.length === 0
                text: BluetoothState.discovering
                    ? "ищу устройства…"
                    : "устройств не видно — включи поиск и держи гаджет рядом"
            }
        }
    }
}
