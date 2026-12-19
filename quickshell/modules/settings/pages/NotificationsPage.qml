import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Notifications: do-not-disturb, the history size and the way back to the
// bell's centre.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    SettingsCard {
        width: root.width
        title: "режим"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "не беспокоить"
                icon: "bellOff"
                value: Settings.dnd ? "тихо" : "вкл"
                checked: Settings.dnd
                onToggled: Settings.dnd = !Settings.dnd
            }

            CardNote {
                width: parent.width
                text: "в «не беспокоить» всплывашки не появляются, "
                    + "но уведомления всё равно попадают в центр"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "история"

        Column {
            width: parent.width

            PanelRow {
                width: parent.width
                label: "уведомлений в центре"
                icon: "bell"
                value: Notifs.unread + " шт."
                marked: Notifs.unread > 0
                onClicked: Panels.toggleNotifications(Panels.settingsScreen !== ""
                    ? Panels.settingsScreen : Compositor.focusedOutput)
            }

            PanelRow {
                width: parent.width
                label: "очистить историю"
                icon: "close"
                value: Notifs.unread > 0 ? "без возврата" : ""
                danger: Notifs.unread > 0
                onClicked: Notifs.clear()
            }

            CardNote {
                width: parent.width
                text: "история переживает перезапуск оболочки: она лежит в state/notifications.json"
            }
        }
    }
}
