import QtQuick
import Quickshell
import "../../../components"
import "../../../services"
import "../../../theme"

// Wallpapers: the night and day picks, side by side as a thumbnail grid.
// A pick for the theme that is not showing right now is only stored; it comes
// up when that theme returns.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    // Theme being edited. Starts on the active one and stays where the user
    // leaves it while the page is open.
    property string targetMode: Wallpaper.mode
    readonly property bool live: root.targetMode === Wallpaper.mode
    readonly property string selectedPath: Wallpaper.pathFor(root.targetMode)

    Component.onCompleted: Wallpaper.scan()

    SettingsCard {
        width: root.width
        title: "какая тема"

        Column {
            width: parent.width

            Item {
                width: parent.width
                height: Theme.listRow

                Row {
                    x: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s1

                    PixelButton {
                        width: 88
                        height: Theme.control
                        text: "ночь"
                        active: root.targetMode === "night"
                        onClicked: root.targetMode = "night"
                    }

                    PixelButton {
                        width: 88
                        height: Theme.control
                        text: "день"
                        active: root.targetMode === "day"
                        onClicked: root.targetMode = "day"
                    }
                }

                PixelText {
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.live ? "показаны сейчас" : "появятся с темой"
                    family: Theme.monoFont
                    pixelSize: Theme.micro
                    color: root.live ? Theme.muted : Theme.disabled
                }
            }

            CardNote {
                width: parent.width
                text: "клик по миниатюре ставит обои на все выходы; палитра оболочки "
                    + "пересчитывается из новой картинки сама"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "картинки · " + Wallpaper.files.length + " шт."

        Column {
            width: parent.width
            spacing: Theme.s1

            Item {
                width: parent.width
                height: 44

                PixelInput {
                    id: folderInput

                    anchors.left: parent.left
                    anchors.leftMargin: Theme.s2
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    placeholder: "~/Pictures/Wallpapers"
                    text: Wallpaper.directory.replace(Quickshell.env("HOME") ?? "", "~")
                    onAccepted: {
                        Settings.wallpaperDir = folderInput.text.trim();
                        Wallpaper.scan();
                    }
                    onEscapePressed: folderInput.text = Wallpaper.directory.replace(
                        Quickshell.env("HOME") ?? "", "~")
                }
            }

            Item {
                width: parent.width
                height: Theme.listRow

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s1

                    PixelButton {
                        width: 88
                        height: Theme.control
                        text: Wallpaper.scanning ? "скан…" : "обновить"
                        onClicked: Wallpaper.scan()
                    }

                    PixelButton {
                        width: 96
                        height: Theme.control
                        text: "папка"
                        onClicked: Quickshell.execDetached(["xdg-open", Wallpaper.directory])
                    }
                }
            }

            Flow {
                id: grid

                width: parent.width
                spacing: Theme.s1

                Repeater {
                    model: Wallpaper.files

                    delegate: Item {
                        id: cell

                        required property string modelData

                        readonly property bool selected: cell.modelData === root.selectedPath
                        readonly property bool hovered: cellMouse.containsMouse

                        width: Math.floor((grid.width - Theme.s1 * 2) / 3)
                        height: 88

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 2
                            color: cell.hovered ? Theme.raised : "transparent"
                        }

                        Item {
                            id: thumb

                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 4
                            height: 62

                            Rectangle {
                                anchors.fill: parent
                                color: Theme.alpha(Theme.canvas, 0.7)
                                border.width: Theme.border
                                border.color: cell.selected ? Theme.signal : Theme.line
                            }

                            Image {
                                anchors.fill: parent
                                anchors.margins: Theme.border
                                source: "file://" + cell.modelData
                                sourceSize.width: 240
                                sourceSize.height: 140
                                asynchronous: true
                                cache: true
                                fillMode: Image.PreserveAspectCrop
                                clip: true
                            }
                        }

                        PixelText {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: 4
                            anchors.rightMargin: 4
                            text: cell.modelData.split("/").pop()
                            family: Theme.monoFont
                            pixelSize: Theme.micro
                            color: cell.selected ? Theme.text : Theme.muted
                            elide: Text.ElideMiddle
                        }

                        MouseArea {
                            id: cellMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Wallpaper.apply(cell.modelData, "", root.targetMode)
                        }
                    }
                }
            }

            EmptyState {
                width: parent.width
                visible: Wallpaper.files.length === 0
                icon: "image"
                title: Wallpaper.scanning ? "ищу картинки" : "в папке пока пусто"
                hint: "~/Pictures/Wallpapers"
            }
        }
    }
}
