import QtQuick
import "../../../components"
import "../../../services"
import "../../../theme"

// Desktop widgets: which cards are on the table and the layout reset. The
// cards themselves are dragged on the desktop; the grid is 8px.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    SettingsCard {
        width: root.width
        title: "рабочий стол"

        Column {
            width: parent.width

            SettingRow {
                width: parent.width
                label: "виджеты на столе"
                icon: "layout"
                value: DesktopWidgets.shown ? "вкл" : "выкл"
                checked: DesktopWidgets.shown
                onToggled: DesktopWidgets.shown = !DesktopWidgets.shown
            }

            PanelRow {
                width: parent.width
                label: "вернуть раскладку"
                icon: "restart"
                onClicked: DesktopWidgets.reset()
            }

            PanelRow {
                width: parent.width
                visible: DesktopWidgets.hidden.length > 0
                label: "показать скрытые"
                icon: "check"
                onClicked: DesktopWidgets.showAll()
            }

            CardNote {
                width: parent.width
                text: "карточки перетаскиваются мышью по столу и прилипают к сетке 8 px; "
                    + "позиции хранятся по экранам в state/desktop-widgets.json"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "виджеты"

        Column {
            width: parent.width

            Repeater {
                model: DesktopWidgets.items

                SettingRow {
                    id: widgetRow

                    required property var modelData

                    width: parent.width
                    label: widgetRow.modelData.title
                    icon: widgetRow.modelData.icon
                    value: widgetRow.modelData.w + "×" + widgetRow.modelData.h
                    checked: DesktopWidgets.widgetVisible(widgetRow.modelData.id)
                    onToggled: DesktopWidgets.toggleWidget(widgetRow.modelData.id)
                }
            }

            CardNote {
                width: parent.width
                text: "галочка оставляет карточку на рабочем столе или убирает её; "
                    + "часы, погода, солнце, календарь, система и таймер"
            }
        }
    }
}
