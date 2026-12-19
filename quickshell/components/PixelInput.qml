import QtQuick
import "../theme"

// Underlined input: no box, a 2px rule that lights up on focus.
Item {
    id: root

    property alias text: input.text
    property string placeholder: "поиск"
    property color accentColor: Theme.accent
    property bool fieldActive: input.activeFocus
    // Mask the text for password prompts (wi-fi keys).
    property bool password: false

    signal accepted()
    signal escapePressed()
    signal upPressed()
    signal downPressed()

    implicitHeight: 36

    function forceFocus(): void {
        input.forceActiveFocus();
    }

    PixelIcon {
        anchors.left: parent.left
        anchors.verticalCenter: input.verticalCenter
        name: "search"
        color: root.fieldActive ? root.accentColor : Theme.muted
        accent: Theme.accent
        pixelSize: 2
    }

    PixelText {
        anchors.left: input.left
        anchors.verticalCenter: parent.verticalCenter
        visible: input.text.length === 0
        text: root.placeholder
        pixelSize: Theme.body
        color: Theme.muted
    }

    TextInput {
        id: input

        anchors.left: parent.left
        anchors.leftMargin: 26
        anchors.right: parent.right
        anchors.bottom: rule.top
        anchors.bottomMargin: Theme.s1
        height: 22
        clip: true

        color: Theme.text
        echoMode: root.password ? TextInput.Password : TextInput.Normal
        font.family: Theme.uiFont
        font.pixelSize: Theme.title
        font.hintingPreference: Font.PreferFullHinting
        renderType: Text.NativeRendering
        selectByMouse: true
        selectionColor: Theme.dot
        selectedTextColor: Theme.ink
        verticalAlignment: TextInput.AlignVCenter

        onAccepted: root.accepted()
        Keys.onEscapePressed: event => {
            root.escapePressed();
            event.accepted = true;
        }
        Keys.onUpPressed: event => {
            root.upPressed();
            event.accepted = true;
        }
        Keys.onDownPressed: event => {
            root.downPressed();
            event.accepted = true;
        }

        cursorDelegate: Rectangle {
            width: 2
            height: 16
            color: Theme.dot
        }
    }

    Rectangle {
        id: rule

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.border
        color: root.fieldActive ? root.accentColor : Theme.line
    }
}
