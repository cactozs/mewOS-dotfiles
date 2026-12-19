import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Network: NetworkManager over Quickshell.Networking. The list of visible
// networks connects with one click when the key is stored, and asks for a
// password for a new secured one. Keys go straight to NetworkManager.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    property var pending: null
    property bool failed: false

    function choose(entry): void {
        if (entry.connected) {
            Network.disconnectNetwork(entry.network);
            return;
        }
        if (entry.secured && !entry.known) {
            root.pending = entry;
            root.failed = false;
            root.retryPassword();
            return;
        }
        root.pending = null;
        Network.connectNetwork(entry.network, "");
    }

    function retryPassword(): void {
        password.text = "";
        focusTimer.restart();
    }

    function submitPassword(): void {
        if (!root.pending)
            return;
        if (password.text === "") {
            root.failed = true;
            return;
        }
        Network.connectNetwork(root.pending.network, password.text);
        root.pending = null;
        root.failed = false;
    }

    function stateText(entry): string {
        if (entry.connected)
            return "подключено";
        if (entry.changing)
            return "подключаюсь…";
        if (entry.secured && !entry.known)
            return "нужен пароль";
        if (entry.secured)
            return "есть ключ";
        return "открыта";
    }

    Component.onCompleted: Network.setScanning(true)
    Component.onDestruction: Network.setScanning(false)

    Timer {
        id: focusTimer
        interval: 40
        onTriggered: password.forceFocus()
    }

    SettingsCard {
        width: root.width
        title: "wi-fi"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "беспроводная сеть"
                icon: "wifi"
                value: Network.wifiEnabled ? "вкл" : "выкл"
                checked: Network.wifiEnabled
                onToggled: Network.setWifiEnabled(!Network.wifiEnabled)
            }

            InfoRow {
                width: parent.width
                label: "состояние"
                icon: Network.online ? "wifi" : "wifiOff"
                value: Network.online ? "подключено" : "нет сети"
            }

            CardNote {
                width: parent.width
                text: "клик по сети подключает её, клик по подключённой — отключает"
            }
        }
    }

    SettingsCard {
        width: root.width
        visible: Network.wifiEnabled
        title: "сети"

        Column {
            width: parent.width

            Repeater {
                model: Network.networks

                delegate: PanelRow {
                    required property var modelData

                    width: parent.width
                    label: modelData.name
                    icon: modelData.connected ? "check"
                        : modelData.secured ? "lock" : "wifi"
                    value: root.stateText(modelData)
                    marked: modelData.connected
                    onClicked: root.choose(modelData)
                }
            }

            CardNote {
                width: parent.width
                visible: Network.networks.length === 0
                text: "ищу сети…"
            }
        }
    }

    SettingsCard {
        width: root.width
        visible: root.pending !== null
        title: root.pending !== null ? "пароль · " + root.pending.name : ""

        Column {
            width: parent.width
            spacing: Theme.s2

            PixelInput {
                id: password

                width: parent.width
                password: true
                placeholder: root.failed ? "не подошло, ещё раз" : "пароль wi-fi"
                onAccepted: root.submitPassword()
                onEscapePressed: root.pending = null
            }

            Row {
                width: parent.width
                spacing: Theme.s2

                PixelButton {
                    width: Theme.cellWidth(parent.width, 2, Theme.s2)
                    text: "подключить"
                    active: true
                    onClicked: root.submitPassword()
                }

                PixelButton {
                    width: Theme.cellWidth(parent.width, 2, Theme.s2)
                    text: "отмена"
                    onClicked: root.pending = null
                }
            }

            CardNote {
                width: parent.width
                text: "ключ уходит в NetworkManager и в оболочке не хранится"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "устройства"

        Column {
            width: parent.width

            Repeater {
                model: Network.devices

                delegate: InfoRow {
                    required property var modelData

                    width: parent.width
                    label: modelData.name ?? "устройство"
                    value: modelData.connected ? "подключено" : "—"
                    icon: modelData.connected ? "check" : ""
                }
            }

            CardNote {
                width: parent.width
                visible: Network.devices.length === 0
                text: "NetworkManager не отдал ни одного устройства"
            }
        }
    }
}
