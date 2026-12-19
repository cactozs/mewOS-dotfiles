import Quickshell
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

PixelPopup {
    id: root

    open: Panels.powerMenuScreen === root.screenName
    panelWidth: 340
    // The list is five rows and a hint: let the plate fit them instead of
    // carrying 40px of empty water at the bottom.
    autoHeight: true
    panelNamespace: "quickshell:mew-powermenu"
    onCloseRequested: {
        root.confirmAction = "";
        Panels.closeAll();
    }

    property string confirmAction: ""

    readonly property var actions: [
        {
            id: "lock",
            label: "заблокировать",
            icon: "lock",
            dangerous: false,
            command: ["qs", "ipc", "call", "lock", "lock"]
        },
        {
            id: "sleep",
            label: "сон",
            icon: "moon",
            dangerous: false,
            command: ["systemctl", "suspend"]
        },
        {
            id: "logout",
            label: "выйти",
            icon: "logout",
            dangerous: true,
            command: Compositor.quitCommand
        },
        {
            id: "reboot",
            label: "перезагрузка",
            icon: "restart",
            dangerous: true,
            command: ["systemctl", "reboot"]
        },
        {
            id: "shutdown",
            label: "выключить",
            icon: "power",
            dangerous: true,
            command: ["systemctl", "poweroff"]
        }
    ]

    function runAction(action): void {
        if (action.dangerous && root.confirmAction !== action.id) {
            root.confirmAction = action.id;
            return;
        }
        root.confirmAction = "";
        Panels.closeAll();
        Quickshell.execDetached(action.command);
    }

    onOpenChanged: {
        if (root.open)
            root.confirmAction = "";
    }

    Column {
        id: page

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Theme.s2

        PanelTitle {
            id: header

            width: parent.width
            title: "питание"
            icon: "power"
            meta: root.confirmAction === "" ? "" : "ещё раз"
        }

        Column {
            id: actionsColumn

            width: parent.width
            spacing: 0

            Repeater {
                model: root.actions

                PanelRow {
                    required property var modelData

                    width: actionsColumn.width
                    rowHeight: Theme.rowHLoose
                    label: modelData.label
                    icon: modelData.icon
                    danger: modelData.dangerous && root.confirmAction === modelData.id
                    marked: root.confirmAction === modelData.id
                    value: modelData.dangerous && root.confirmAction === modelData.id ? "?" : ""
                    onClicked: root.runAction(modelData)
                }
            }
        }

        PixelText {
            width: parent.width
            text: root.confirmAction === ""
                ? "выбери действие"
                : "нажми ещё раз, чтобы подтвердить"
            pixelSize: Theme.micro
            color: root.confirmAction === "" ? Theme.muted : Theme.alert
        }
    }
}
