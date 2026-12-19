import Quickshell
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

// The lock plate over the wallpaper: state line, clock, password line, hint
// row, and the cat asleep on the rim.
Item {
    id: root

    readonly property var weekdays: [
        "воскресенье", "понедельник", "вторник", "среда",
        "четверг", "пятница", "суббота"
    ]

    readonly property var months: [
        "января", "февраля", "марта", "апреля", "мая", "июня",
        "июля", "августа", "сентября", "октября", "ноября", "декабря"
    ]

    readonly property bool failed: LockAuth.error !== ""
    readonly property bool typing: LockAuth.password.length > 0
    readonly property string catMood: LockAuth.busy || root.failed ? "awake" : "sleep"
    // Locked is obvious from the plate itself; the line greets instead.
    readonly property string greeting: {
        const h = clock.date.getHours();
        if (h < 5)
            return "доброй ночи";
        if (h < 12)
            return "доброе утро";
        if (h < 18)
            return "добрый день";
        return "добрый вечер";
    }
    readonly property string statusLabel: LockAuth.busy
        ? "проверяю…"
        : (root.failed ? "не пускает" : root.greeting)
    readonly property color statusColor: LockAuth.busy
        ? Theme.signal
        : (root.failed ? Theme.alert : Theme.muted)

    // Hopping the plate is the whole error animation: no flashes, no sounds.
    property int nudge: 0

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    // The lock screen shows the water you left, not a second tank: the active
    // wallpaper, dimmed in stepped bands so the plate still reads.
    readonly property string backdropSource: Wallpaper.current !== ""
        ? Wallpaper.current
        : Wallpaper.pathFor(Wallpaper.mode)

    Rectangle {
        anchors.fill: parent
        color: Theme.canvas
    }

    Image {
        id: backdrop

        anchors.fill: parent
        source: root.backdropSource
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        smooth: true
        mipmap: true
        visible: status === Image.Ready
    }

    // Dim: one flat scrim plus two darker bands, top and bottom. No gradient.
    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.scrim, 0.46)
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: Math.round(parent.height * 0.18)
        color: Theme.alpha(Theme.scrim, 0.2)
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Math.round(parent.height * 0.26)
        color: Theme.alpha(Theme.scrim, 0.26)
    }

    SequentialAnimation {
        id: nudgeAnimation

        NumberAnimation { target: root; property: "nudge"; to: 6; duration: 60 }
        NumberAnimation { target: root; property: "nudge"; to: -6; duration: 60 }
        NumberAnimation { target: root; property: "nudge"; to: 3; duration: 60 }
        NumberAnimation { target: root; property: "nudge"; to: 0; duration: 60 }
    }

    PixelPanel {
        id: plate

        readonly property int plateWidth: Math.min(440, root.width - 96)

        anchors.centerIn: parent
        // The cat adds height on top, so the plate sits below the middle to
        // keep cat and plate centered together.
        anchors.horizontalCenterOffset: root.nudge
        anchors.verticalCenterOffset: 40

        width: plateWidth
        height: content.implicitHeight + Theme.s4 * 2
        fillColor: Theme.plate
        borderColor: Theme.line
        notch: Theme.notch
        showShadow: true
        shadowOffset: 4
        padding: Theme.s4

        Column {
            id: content

            anchors.fill: parent
            spacing: Theme.s2

            // ---- state line + layout ------------------------------------------
            Item {
                width: parent.width
                height: 20

                PixelIcon {
                    id: lockIcon

                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    name: "lock"
                    pixelSize: 2
                    color: root.statusColor
                    accent: root.statusColor
                }

                PixelText {
                    anchors.left: lockIcon.right
                    anchors.leftMargin: Theme.s1
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.statusLabel
                    pixelSize: Theme.micro
                    color: root.statusColor
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s3

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Theme.s1
                        visible: Notifs.unread > 0

                        PixelIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "bell"
                            color: Theme.attention
                            accent: Theme.accent
                            pixelSize: 2
                        }

                        PixelText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: String(Notifs.unread)
                            family: Theme.monoFont
                            pixelSize: Theme.micro
                            color: Theme.attention
                            bold: true
                        }
                    }

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Theme.s1
                        visible: Compositor.currentLayout !== ""

                        PixelText {
                            height: 16
                            text: "раскладка"
                            pixelSize: Theme.micro
                            color: Theme.muted
                        }

                        PixelText {
                            height: 16
                            text: Compositor.currentLayout.toUpperCase()
                            pixelSize: Theme.micro
                            color: Theme.accent
                            bold: true
                        }
                    }
                }
            }

            // ---- clock --------------------------------------------------------
            Item {
                width: parent.width
                height: 56

                PixelText {
                    id: bigTime

                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    text: Qt.formatDateTime(clock.date, Settings.clock24h ? "HH:mm" : "h:mm AP")
                    family: Theme.displayFont
                    pixelSize: Theme.hero
                    lineHeight: 1
                    color: Theme.clockColor
                    shadow: true
                    shadowOffset: 2
                }

                PixelText {
                    anchors.left: bigTime.right
                    anchors.leftMargin: Theme.s1
                    anchors.bottom: bigTime.bottom
                    anchors.bottomMargin: 8
                    text: Qt.formatDateTime(clock.date, "ss")
                    family: Theme.monoFont
                    pixelSize: Theme.title
                    color: Theme.muted
                }

                Column {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.topMargin: Theme.s1
                    spacing: 0

                    PixelText {
                        width: 128
                        text: root.weekdays[clock.date.getDay()]
                        pixelSize: Theme.body
                        color: Theme.text
                        horizontalAlignment: Text.AlignRight
                    }

                    PixelText {
                        width: 128
                        text: clock.date.getDate() + " " + root.months[clock.date.getMonth()]
                        family: Theme.monoFont
                        pixelSize: Theme.micro
                        color: Theme.muted
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }

            Rule {
                width: parent.width
            }

            // ---- now playing --------------------------------------------------
            // Reads like the quick settings card: icon, title and artist,
            // transport on the right. Gone when no player reports a track, so
            // the plate keeps its old shape.
            Item {
                id: nowPlaying

                visible: Media.hasTrack
                width: parent.width
                height: 36

                PixelIcon {
                    id: musicIcon

                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    name: "music"
                    color: Media.playing ? Theme.accent : Theme.muted
                    accent: Theme.accent
                    pixelSize: 2
                }

                Column {
                    anchors.left: musicIcon.right
                    anchors.leftMargin: Theme.s2
                    anchors.right: transport.left
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    PixelText {
                        width: parent.width
                        text: Media.title !== "" ? Media.title : "—"
                        pixelSize: Theme.body
                        bold: true
                        color: Theme.text
                        elide: Text.ElideRight
                    }

                    PixelText {
                        width: parent.width
                        visible: Media.subtitle !== ""
                        text: Media.subtitle
                        pixelSize: Theme.micro
                        color: Theme.muted
                        elide: Text.ElideRight
                    }
                }

                Row {
                    id: transport

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s1

                    PixelButton {
                        width: 24
                        height: 24
                        icon: "prev"
                        visible: Media.canPrevious
                        onClicked: Media.previous()
                    }

                    PixelButton {
                        width: 24
                        height: 24
                        icon: Media.playing ? "pause" : "play"
                        visible: Media.canToggle
                        onClicked: Media.togglePlaying()
                    }

                    PixelButton {
                        width: 24
                        height: 24
                        icon: "next"
                        visible: Media.canNext
                        onClicked: Media.next()
                    }
                }
            }

            // ---- password line ------------------------------------------------
            Item {
                id: field

                readonly property bool focused: input.activeFocus

                width: parent.width
                height: 40

                // Recessed fill instead of a frame: controls never draw boxes.
                Rectangle {
                    anchors.fill: parent
                    color: Theme.alpha(Theme.canvas, field.focused ? 0.55 : 0.32)
                }

                PixelIcon {
                    id: fieldIcon

                    anchors.left: parent.left
                    anchors.leftMargin: Theme.s3
                    anchors.verticalCenter: parent.verticalCenter
                    name: "fish"
                    pixelSize: 2
                    color: root.failed ? Theme.alert
                        : (field.focused ? Theme.accent : Theme.muted)
                    accent: color
                }

                PixelText {
                    anchors.left: input.left
                    anchors.leftMargin: Theme.s1
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !root.typing
                    text: "пароль"
                    pixelSize: Theme.body
                    color: Theme.muted
                }

                // Password as a school of fish, clipped if it runs long.
                Item {
                    anchors.left: input.left
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.s2
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    clip: true

                    Row {
                        id: mask

                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Repeater {
                            model: LockAuth.password.length

                            PixelIcon {
                                name: "fish"
                                pixelSize: 1
                                // Match the caret's height so the 8px fish is
                                // centered in the 16px row instead of riding high.
                                height: 16
                                color: Theme.accent
                                accent: Theme.dot
                            }
                        }

                        Rectangle {
                            id: caret

                            property bool lit: true

                            width: 2
                            height: 16
                            color: Theme.accent
                            visible: field.focused && !LockAuth.busy
                            opacity: Theme.motion && !caret.lit ? 0 : 1

                            // Stepped blink, not a fade: pixels have no easing.
                            Timer {
                                interval: 520
                                repeat: true
                                running: caret.visible && Theme.motion
                                onTriggered: caret.lit = !caret.lit
                            }
                        }
                    }
                }

                // The real input: it holds the text, the mask above draws it.
                TextInput {
                    id: input

                    anchors.left: fieldIcon.right
                    anchors.leftMargin: Theme.s2
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.s2
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom

                    color: "transparent"
                    selectionColor: "transparent"
                    selectedTextColor: "transparent"
                    cursorVisible: false
                    // The fish-school caret below is the only cursor: Qt's own
                    // caret would sit on the invisible spaces and show as a
                    // second "|".
                    cursorDelegate: Item {}
                    clip: true
                    echoMode: TextInput.Password
                    passwordCharacter: " "
                    font.family: Theme.uiFont
                    font.pixelSize: Theme.title
                    font.hintingPreference: Font.PreferFullHinting
                    renderType: Text.NativeRendering
                    // readOnly, not disabled: disabling clears active focus and the
                    // next attempt would need a click.
                    readOnly: LockAuth.busy
                    focus: true
                    text: LockAuth.password
                    onTextChanged: LockAuth.password = text

                    Keys.onReturnPressed: LockAuth.tryUnlock()
                    Keys.onEnterPressed: LockAuth.tryUnlock()
                    Keys.onEscapePressed: {
                        if (!LockAuth.busy)
                            LockAuth.password = "";
                    }
                }

                // Focus lives in the fill and the underline, not in a border.
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: Theme.border
                    color: root.failed
                        ? Theme.alert
                        : (field.focused ? Theme.accent : "transparent")
                }
            }

            // ---- hint / error -------------------------------------------------
            Item {
                width: parent.width
                height: 16

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s1

                    KeyCap {
                        text: "enter"
                        visible: !LockAuth.busy && !root.failed
                    }

                    PixelText {
                        height: 16
                        text: LockAuth.busy
                            ? "секунду…"
                            : (root.failed ? LockAuth.error : "чтобы вернуться в аквариум")
                        pixelSize: Theme.micro
                        color: root.failed ? Theme.alert : Theme.muted
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s1
                    visible: CapsLock.capsOn

                    PixelText {
                        height: 16
                        text: "капс вкл"
                        pixelSize: Theme.micro
                        color: Theme.alert
                    }
                }
            }
        }
    }

    // The cat on the rim of the plate: asleep, one eye open when PAM says no.
    CatSprite {
        id: cat

        anchors.horizontalCenter: plate.horizontalCenter
        anchors.horizontalCenterOffset: Math.round(plate.width / 2 - 116) + root.nudge
        y: plate.y - implicitHeight + 4

        pixelSize: 2
        mood: root.catMood
    }

    Connections {
        target: LockAuth

        function onPasswordChanged(): void {
            if (input.text !== LockAuth.password)
                input.text = LockAuth.password;
        }

        function onErrorChanged(): void {
            if (LockAuth.error !== "" && Theme.motion)
                nudgeAnimation.restart();
        }
    }

    Component.onCompleted: input.forceActiveFocus()
}
