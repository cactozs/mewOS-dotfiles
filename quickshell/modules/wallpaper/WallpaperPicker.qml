import QtQuick
import "../../components"
import "../../services"
import "../../theme"

// Wallpaper picker: thumbnails from ~/Pictures/Wallpapers. The switch at the
// top picks which theme the choice belongs to: a pick for the other theme is
// stored and shows up when that theme comes back.
PixelPopup {
    id: root

    open: Panels.wallpaperScreen === root.screenName
    panelWidth: 540
    panelHeight: 520
    panelNamespace: "quickshell:mew-wallpaper"
    onCloseRequested: Panels.closeAll()

    readonly property int columns: 3
    readonly property int gap: Theme.s2

    // Theme being edited. The picker keeps the mode it was opened with, so
    // switching tabs inside it does not reopen the panel.
    readonly property string targetMode: Panels.wallpaperMode === "day" || Panels.wallpaperMode === "night"
        ? Panels.wallpaperMode
        : Wallpaper.mode
    readonly property bool live: root.targetMode === Wallpaper.mode

    PanelTitle {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        title: "обои"
        icon: "image"
        meta: (root.targetMode === "day" ? "дневная" : "ночная") + " · " + Wallpaper.files.length + " шт."
    }

    Item {
        id: toolbar

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.topMargin: Theme.s2
        height: Theme.control

        Row {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s1

            PixelButton {
                width: 80
                height: Theme.control
                text: "ночь"
                active: root.targetMode === "night"
                onClicked: Panels.wallpaperMode = "night"
            }

            PixelButton {
                width: 80
                height: Theme.control
                text: "день"
                active: root.targetMode === "day"
                onClicked: Panels.wallpaperMode = "day"
            }
        }

        PixelButton {
            id: refresh

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 88
            height: Theme.control
            text: "обновить"
            onClicked: Wallpaper.scan()
        }
    }

    GridView {
        id: grid

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: toolbar.bottom
        anchors.topMargin: Theme.s2
        anchors.bottom: hint.top
        anchors.bottomMargin: Theme.s2
        cellWidth: Math.floor((width - root.gap * (root.columns - 1)) / root.columns)
        cellHeight: 116
        model: Wallpaper.files
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        delegate: Item {
            id: cell

            required property string modelData

            readonly property bool selected: Wallpaper.pathFor(root.targetMode) === cell.modelData
            readonly property bool hovered: mouse.containsMouse

            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                anchors.fill: parent
                anchors.margins: root.gap / 2
                color: cell.hovered ? Theme.raised : "transparent"

                Behavior on color {
                    enabled: Theme.motion
                    ColorAnimation { duration: Theme.animFast }
                }
            }

            Rectangle {
                id: thumb

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: root.gap
                anchors.rightMargin: root.gap
                anchors.top: parent.top
                anchors.topMargin: root.gap
                height: 84
                color: Theme.scrim
                border.width: Theme.border
                border.color: cell.selected ? Theme.signal : "transparent"

                Image {
                    anchors.fill: parent
                    anchors.margins: Theme.border
                    source: "file://" + cell.modelData
                    sourceSize.width: thumb.width * 2
                    sourceSize.height: thumb.height * 2
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: Theme.border
                    color: Theme.signal
                    visible: cell.selected
                }
            }

            PixelText {
                anchors.left: thumb.left
                anchors.right: thumb.right
                anchors.top: thumb.bottom
                anchors.topMargin: Theme.s1
                text: cell.modelData.split("/").pop()
                family: Theme.monoFont
                pixelSize: Theme.micro
                color: cell.selected ? Theme.text : Theme.muted
                elide: Text.ElideMiddle
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Wallpaper.apply(cell.modelData, root.screenName, root.targetMode);
                    Panels.closeAll();
                }
            }
        }

        EmptyState {
            anchors.centerIn: parent
            visible: Wallpaper.files.length === 0
            icon: "image"
            title: Wallpaper.scanning ? "ищу обои…" : "в папке нет картинок"
            hint: Wallpaper.scanning ? "" : "положи их в ~/Pictures/Wallpapers"
        }
    }

    Item {
        anchors.right: parent.right
        anchors.rightMargin: -Theme.s1
        anchors.top: grid.top
        anchors.bottom: grid.bottom
        width: Theme.border

        PixelScrollBar {
            anchors.left: parent.left
            anchors.right: parent.right
            flickable: grid
        }
    }

    PixelText {
        id: hint

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        text: root.live
            ? "или перетащи картинку на рабочий стол"
            : "для " + (root.targetMode === "day" ? "дневной" : "ночной") + " темы · применится при переключении"
        family: Theme.monoFont
        pixelSize: Theme.micro
        color: Theme.muted
        horizontalAlignment: Text.AlignHCenter
    }
}
