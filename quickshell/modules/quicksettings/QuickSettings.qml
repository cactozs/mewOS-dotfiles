import Quickshell
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

PixelPopup {
    id: root

    open: Panels.quickSettingsScreen === root.screenName
    panelWidth: 400
    // One slider less when the machine has no backlight: the plate drops that
    // row instead of keeping a hole where the slider used to be. The media
    // block grows the plate only while a player has a track.
    panelHeight: 400 - (Brightness.available ? 0 : 48) + (Media.hasTrack ? 78 : 0)
    panelNamespace: "quickshell:mew-quicksettings"
    // Opens under the gear, not in the middle of the screen.
    anchorSide: "right"
    onCloseRequested: Panels.closeAll()

    function toggleTheme(): void {
        Settings.themeMode = Settings.themeMode === "day" ? "night" : "day";
    }

    readonly property var toggles: {
        const list = [];
        if (BluetoothState.available) {
            list.push({
                label: "bluetooth",
                icon: "bluetooth",
                active: BluetoothState.enabled,
                action: () => BluetoothState.toggle()
            });
        }
        list.push({
            label: "wifi",
            icon: "wifi",
            active: Network.wifiEnabled,
            action: () => Network.setWifiEnabled(!Network.wifiEnabled)
        });
        return list.concat([
        {
            label: "ночной свет",
            icon: "moon",
            active: NightLight.enabled,
            action: () => NightLight.toggle()
        },
        {
            label: "микрофон",
            icon: "mic",
            active: !Audio.micMuted,
            action: () => Audio.toggleMicMute()
        },
        {
            label: "не беспокоить",
            icon: "bellOff",
            active: Settings.dnd,
            action: () => { Settings.dnd = !Settings.dnd; }
        },
        {
            label: "кафеин",
            icon: "coffee",
            active: Caffeine.enabled,
            action: () => Caffeine.toggle()
        },
        {
            label: "дневная тема",
            icon: "sun",
            active: Settings.themeMode === "day",
            action: () => root.toggleTheme()
        },
        {
            label: "анимации",
            icon: "bubble",
            active: Settings.motion,
            action: () => { Settings.motion = !Settings.motion; }
        }
        ]);
    }

    // An odd number of toggles leaves one over. It cannot be a full-width
    // cell inside the Grid: that widens column 0 and pushes the second column
    // out of the panel. So the grid takes the pairs and the leftover gets its
    // own full-width row underneath.
    readonly property var pairedToggles: root.toggles.length % 2 === 0
        ? root.toggles
        : root.toggles.slice(0, root.toggles.length - 1)
    readonly property var lastToggle: root.toggles.length % 2 === 0
        ? null
        : root.toggles[root.toggles.length - 1]

    PanelTitle {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        title: "быстрые настройки"
        icon: "bubble"
    }

    Column {
        id: controls

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.topMargin: Theme.s2
        spacing: Theme.s2

        MediaCard {
            width: parent.width
        }

        PixelSlider {
            width: parent.width
            label: "громкость"
            icon: "volume"
            color: Audio.effectiveMuted ? Theme.disabled : Theme.accent
            value: Audio.volume
            onMoved: value => Audio.setVolume(value)
        }

        PixelSlider {
            width: parent.width
            visible: Brightness.available
            label: "яркость"
            icon: "sun"
            color: Theme.signal
            value: Brightness.percent / 100
            onMoved: value => Brightness.setPercent(value * 100)
        }

        Rule {
            width: parent.width
        }

        Grid {
            id: grid

            width: parent.width
            columns: 2
            columnSpacing: Theme.s2
            rowSpacing: Theme.s1

            Repeater {
                model: root.pairedToggles

                SettingRow {
                    required property var modelData

                    width: Theme.cellWidth(grid.width, 2, Theme.s2)
                    label: modelData.label
                    icon: modelData.icon
                    checked: modelData.active
                    onToggled: modelData.action()
                }
            }
        }

        SettingRow {
            width: parent.width
            visible: root.lastToggle !== null
            height: visible ? implicitHeight : 0
            label: root.lastToggle !== null ? root.lastToggle.label : ""
            icon: root.lastToggle !== null ? root.lastToggle.icon : ""
            checked: root.lastToggle !== null ? root.lastToggle.active : false
            onToggled: {
                if (root.lastToggle !== null)
                    root.lastToggle.action();
            }
        }

        Rule {
            width: parent.width
        }
    }

    PixelText {
        id: status

        anchors.left: parent.left
        anchors.bottom: footer.top
        anchors.bottomMargin: Theme.s2
        text: "mew.aqua · " + (Network.online ? "сеть" : "нет сети")
            + (Battery.present
                ? " · " + Math.round(Battery.percent * 100) + "%"
                    + (Battery.statusShort !== "" ? " · " + Battery.statusShort : "")
                : "")
        family: Theme.monoFont
        pixelSize: Theme.micro
        color: Theme.muted
    }

    Row {
        id: footer

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        spacing: Theme.s2

        PixelButton {
            width: Theme.cellWidth(footer.width, 2, Theme.s2)
            text: "настройки"
            onClicked: {
                Panels.closeAll();
                Panels.toggleSettings(root.screenName);
            }
        }

        PixelButton {
            width: Theme.cellWidth(footer.width, 2, Theme.s2)
            text: "питание"
            onClicked: {
                Panels.closeAll();
                Panels.togglePowerMenu(root.screenName);
            }
        }
    }
}
