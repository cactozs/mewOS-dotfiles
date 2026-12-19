pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import "../../components"
import "../../services"
import "../../theme"

// The bar cat switches between hand-editable sleeping and awake pixel poses.
// Petting puffs hearts; notifications briefly wake it.
Item {
    id: root

    property bool awake: false          // outside wake: caffeine, lock unlock
    property bool hovered: false
    property bool petted: false
    property bool stirred: false        // woke up by a notification
    property int heartBurst: 0
    property int lastUnread: Notifs.unread

    readonly property bool alert: root.awake || root.hovered || root.petted || root.stirred
    readonly property string mood: root.petted ? "happy" : (root.alert ? "awake" : "sleep")

    width: 112
    height: 56

    readonly property int bottomGap: 3
    readonly property int dip: 8

    CatSprite {
        id: cat

        anchors.fill: parent
        mood: root.mood
    }

    // Hearts puffed when the cat is petted: three small pixel hearts drift up
    // from the top of the head, staggered and spaced so they never overlap.
    Repeater {
        model: 3

        delegate: PixelSprite {
            id: heart

            required property int index

            readonly property int burst: root.heartBurst

            x: 29 + heart.index * 20
            y: -8
            z: -1
            pixelSize: 2
            animated: false
            opacity: 0
            frames: [[
                ".##.##.",
                "#######",
                "#######",
                ".#####.",
                "..###..",
                "...#..."
            ]]
            palette: ({ "#": heart.index === 1 ? Theme.signal : Theme.dot })

            onBurstChanged: {
                if (burst > 0)
                    puff.restart();
            }

            SequentialAnimation {
                id: puff

                PauseAnimation { duration: heart.index * 110 }
                ParallelAnimation {
                    NumberAnimation {
                        target: heart
                        property: "y"
                        from: -8
                        to: -18
                        duration: 900
                    }
                    NumberAnimation {
                        target: heart
                        property: "opacity"
                        from: 1
                        to: 0
                        duration: 900
                    }
                }
            }
        }
    }

    // The pet reaction: happy face, hearts, then back to whatever it was doing.
    Timer {
        id: petTimer

        interval: 1500
        onTriggered: root.petted = false
    }

    Timer {
        id: stirTimer

        interval: 1400
        onTriggered: root.stirred = false
    }

    // Petting from a key binding: qs ipc call cat pet
    IpcHandler {
        target: "cat"

        function pet(): void { root.pet(); }
    }

    function pet(): void {
        root.petted = true;
        root.heartBurst += 1;
        petTimer.restart();
    }

    Connections {
        target: Notifs

        function onUnreadChanged(): void {
            if (Notifs.unread > root.lastUnread) {
                root.stirred = true;
                stirTimer.restart();
            }
            root.lastUnread = Notifs.unread;
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: root.pet()
    }
}
