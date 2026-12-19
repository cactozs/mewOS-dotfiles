import Quickshell
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

// Clipboard history (cliphist): pick a row with the mouse or arrows and it is
// copied back to the clipboard; the small × forgets one entry.
PixelPopup {
    id: root

    open: Panels.clipboardScreen === root.screenName
    panelWidth: 420
    panelHeight: 480
    panelNamespace: "quickshell:mew-clipboard"
    onCloseRequested: Panels.closeAll()

    property string query: ""
    property int currentIndex: 0
    property bool confirmWipe: false

    readonly property var results: {
        const q = root.query.toLowerCase().trim();
        if (q === "")
            return Clipboard.entries;
        return Clipboard.entries.filter(entry =>
            entry.preview.toLowerCase().indexOf(q) !== -1);
    }

    function moveFocus(delta: int): void {
        if (root.results.length === 0)
            return;
        root.currentIndex = Math.max(0, Math.min(root.results.length - 1,
            root.currentIndex + delta));
        list.positionViewAtIndex(root.currentIndex, ListView.Contain);
    }

    function copy(index: int): void {
        const entry = root.results[index];
        if (!entry)
            return;
        Clipboard.copy(entry);
        Panels.closeAll();
    }

    function forget(index: int): void {
        const entry = root.results[index];
        if (!entry)
            return;
        Clipboard.remove(entry.line);
        root.currentIndex = Math.max(0,
            Math.min(root.results.length - 1, root.currentIndex));
    }

    // Wiping the whole history is destructive: the first press only asks.
    function wipe(): void {
        if (!root.confirmWipe) {
            root.confirmWipe = true;
            return;
        }
        root.confirmWipe = false;
        root.query = "";
        root.currentIndex = 0;
        search.text = "";
        Clipboard.wipe();
    }

    onOpenChanged: {
        if (!root.open)
            return;
        root.query = "";
        root.currentIndex = 0;
        root.confirmWipe = false;
        search.text = "";
        Clipboard.reload();
        focusTimer.restart();
    }

    onResultsChanged: {
        if (root.currentIndex >= root.results.length)
            root.currentIndex = Math.max(0, root.results.length - 1);
    }

    Timer {
        id: focusTimer

        interval: 40
        onTriggered: search.forceFocus()
    }

    PanelTitle {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        title: "буфер обмена"
        icon: "clipboard"
        meta: root.confirmWipe ? "ещё раз" : String(Clipboard.entries.length)
    }

    PixelInput {
        id: search

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.topMargin: Theme.s2
        placeholder: "поиск в истории…"

        onTextChanged: {
            root.query = text;
            root.currentIndex = 0;
        }

        onAccepted: root.copy(root.currentIndex)
        onUpPressed: root.moveFocus(-1)
        onDownPressed: root.moveFocus(1)
        onEscapePressed: Panels.closeAll()
    }

    ListView {
        id: list

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: search.bottom
        anchors.topMargin: Theme.s2
        anchors.bottom: footer.top
        anchors.bottomMargin: Theme.s2
        clip: true
        currentIndex: root.currentIndex
        model: root.results
        boundsBehavior: Flickable.StopAtBounds

        delegate: Item {
            id: row

            required property var modelData
            required property int index

            readonly property bool selected: index === root.currentIndex
            readonly property bool isImage: modelData.image === true
            readonly property string thumb: isImage
                ? (Clipboard.thumbs[modelData.id] ?? "") : ""
            property bool hovered: false

            width: list.width
            height: isImage ? 64 : Theme.listRow

            Component.onCompleted: if (isImage) Clipboard.requestThumb(modelData)

            Rectangle {
                anchors.fill: parent
                color: row.selected || row.hovered ? Theme.raised : "transparent"

                Behavior on color {
                    enabled: Theme.motion
                    ColorAnimation { duration: Theme.animFast }
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Theme.border
                color: Theme.accent
                visible: row.selected
            }

            // Pixel frame around the decoded thumbnail, same as the wallpaper
            // picker uses for its cells.
            Rectangle {
                id: thumbFrame

                anchors.left: parent.left
                anchors.leftMargin: Theme.s2
                anchors.verticalCenter: parent.verticalCenter
                width: 88
                height: 52
                color: Theme.scrim
                border.width: Theme.border
                border.color: Theme.line
                visible: row.isImage

                Image {
                    id: thumbImage

                    anchors.fill: parent
                    anchors.margins: Theme.border
                    source: row.thumb
                    sourceSize.width: width * 2
                    sourceSize.height: height * 2
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    visible: status === Image.Ready
                }

                PixelText {
                    anchors.centerIn: parent
                    visible: !thumbImage.visible
                    text: row.thumb === "" ? "…" : "?"
                    pixelSize: Theme.micro
                    color: Theme.muted
                }
            }

            PixelText {
                anchors.left: row.isImage ? thumbFrame.right : parent.left
                anchors.leftMargin: Theme.s2
                anchors.right: parent.right
                anchors.rightMargin: 28
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.preview
                pixelSize: Theme.body
                color: row.modelData.binary ? Theme.muted : Theme.text
                elide: Text.ElideRight
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: {
                    row.hovered = true;
                    root.currentIndex = row.index;
                }
                onExited: row.hovered = false
                onClicked: root.copy(row.index)
            }

            // Sits above the row's click area, so the × forgets instead of
            // copying. Only visible on the row you are on.
            Item {
                id: forgetButton

                anchors.right: parent.right
                anchors.rightMargin: Theme.s1
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 20
                visible: row.hovered || row.selected

                Rectangle {
                    anchors.fill: parent
                    color: forgetMouse.containsMouse ? Theme.raised : "transparent"
                }

                PixelIcon {
                    anchors.centerIn: parent
                    name: "close"
                    pixelSize: 1
                    color: Theme.muted
                    dark: Theme.muted
                }

                MouseArea {
                    id: forgetMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.forget(row.index)
                }
            }
        }

        EmptyState {
            anchors.centerIn: parent
            visible: root.results.length === 0
            icon: !Clipboard.available ? "clipboard" : "fish"
            title: !Clipboard.available ? "cliphist не найден"
                : root.query !== "" ? "mew?"
                : "пусто, как в миске"
            hint: !Clipboard.available ? "поставь cliphist и wl-clipboard"
                : root.query !== "" ? "ничего не нашлось"
                : "скопируй текст или картинку"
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

    Row {
        id: footer

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 28
        spacing: Theme.s2

        PixelButton {
            height: parent.height
            text: root.confirmWipe ? "точно?" : "очистить"
            active: root.confirmWipe
            onClicked: root.wipe()
        }

        PixelText {
            anchors.verticalCenter: parent.verticalCenter
            text: "enter копировать · esc закрыть"
            family: Theme.monoFont
            pixelSize: Theme.micro
            color: Theme.muted
        }
    }
}
