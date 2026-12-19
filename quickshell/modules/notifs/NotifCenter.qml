import Quickshell
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

PixelPopup {
    id: root

    open: Panels.notificationsScreen === root.screenName
    panelWidth: 420
    panelHeight: 480
    panelNamespace: "quickshell:mew-notifs"
    anchorSide: "right"
    onCloseRequested: Panels.closeAll()

    PanelTitle {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        title: "уведомления"
        icon: "bell"
        meta: Notifs.unread > 0 ? String(Notifs.unread) : ""
    }

    Row {
        id: actions

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.topMargin: Theme.s2
        spacing: Theme.s2

        PixelButton {
            width: Theme.cellWidth(actions.width, 2, Theme.s2)
            text: Settings.dnd ? "днд: вкл" : "днд: выкл"
            active: Settings.dnd
            onClicked: Settings.dnd = !Settings.dnd
        }

        PixelButton {
            width: Theme.cellWidth(actions.width, 2, Theme.s2)
            text: "очистить"
            onClicked: Notifs.clear()
        }
    }

    Rule {
        id: actionRule

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: actions.bottom
        anchors.topMargin: Theme.s2
    }

    ListView {
        id: list

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: actionRule.bottom
        anchors.bottom: parent.bottom
        clip: true
        model: Notifs.list
        boundsBehavior: Flickable.StopAtBounds

        delegate: NotifRow {
            required property var modelData
            required property int index

            width: list.width
            notification: modelData
            last: index === list.count - 1
            onDismissed: Notifs.dismiss(modelData)
        }

        EmptyState {
            anchors.centerIn: parent
            visible: Notifs.list.length === 0
            icon: "bell"
            title: "тихо"
            hint: "кот спит, ничего не пришло"
        }
    }

    Item {
        anchors.right: parent.right
        anchors.rightMargin: -Theme.s1
        anchors.top: list.top
        anchors.bottom: list.bottom
        width: Theme.border

        PixelScrollBar {
            anchors.left: parent.left
            anchors.right: parent.right
            flickable: list
        }
    }
}

