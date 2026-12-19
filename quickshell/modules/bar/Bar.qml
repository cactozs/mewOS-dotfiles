import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../components"
import "../../services"
import "../../theme"
import "."

// Full-width bottom bar, 44 logical pixels tall. One plate, a top rule, three
// groups and the cat on the edge. Only the plate takes input.
PanelWindow {
    id: root

    required property ShellScreen modelData

    readonly property int plateHeight: Theme.barHeight
    // The cat hangs over the plate; the rest is headroom for hearts.
    readonly property int catOverhang: 54
    readonly property string screenName: root.modelData.name

    screen: root.modelData
    // Mod+P (`qs ipc call bar toggle`) unmaps the bar: no exclusive zone, no
    // input. A fullscreen window does the same, so the bar never sits on top
    // of a video. The idle inhibitor lives in IdleKeeper, not here, so
    // caffeine survives both cases.
    visible: !Settings.barHidden && !Compositor.focusedFullscreen

    anchors {
        bottom: true
        left: true
        right: true
    }

    implicitWidth: root.modelData.width
    implicitHeight: root.plateHeight + root.catOverhang
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: root.plateHeight
    color: "transparent"

    WlrLayershell.namespace: "quickshell:mew-bar"

    // The plate takes the bar's input; the cat sits above it and takes its own,
    // so hovering and petting it work.
    mask: Region {
        Region { item: plate }
        Region { item: cat }
    }

    Item {
        id: plate

        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }

        height: root.plateHeight

        Rectangle {
            anchors.fill: parent
            color: Theme.plate
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: Theme.border
            color: Theme.line
        }

        Row {
            id: leftCluster

            anchors.left: parent.left
            anchors.leftMargin: Theme.barPadding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s2

            BarButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: "tank"
                active: Panels.launcherShown && Panels.launcherScreen === root.screenName
                onClicked: Panels.toggleLauncher(root.screenName)
            }

            Rule {
                anchors.verticalCenter: parent.verticalCenter
                vertical: true
                implicitHeight: Theme.control
            }

            BarWorkspaces {
                anchors.verticalCenter: parent.verticalCenter
                screenName: root.screenName
                visible: root.width > 720
            }
        }

        BarClock {
            anchors.centerIn: parent
            onClicked: Panels.toggleCalendar(root.screenName)
        }

        Row {
            id: rightCluster

            anchors.right: parent.right
            anchors.rightMargin: Theme.barPadding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s2

            BarAquarium {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.width > 1100 && Settings.barFish
                variant: "gold"
            }

            BarMedia {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.width > 1040 && Media.hasTrack
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.s3
                visible: root.width > 860

                BarStatus {
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Rule {
                anchors.verticalCenter: parent.verticalCenter
                vertical: true
                implicitHeight: Theme.control
                visible: root.width > 860
            }

            BarTray {
                anchors.verticalCenter: parent.verticalCenter
                screen: root.modelData
            }

            BarButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: "bell"

                readonly property bool waiting: Notifs.unread > 0 && !Settings.dnd

                active: Panels.notificationsShown
                    && Panels.notificationsScreen === root.screenName
                tint: Settings.dnd ? Theme.disabled : Theme.muted
                onClicked: Panels.toggleNotifications(root.screenName)

                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    width: 4
                    height: 4
                    color: Theme.dot
                    visible: parent.waiting
                }
            }

            BarButton {
                anchors.verticalCenter: parent.verticalCenter
                icon: "gear"
                active: Panels.quickSettingsShown
                    && Panels.quickSettingsScreen === root.screenName
                onClicked: Panels.toggleQuickSettings(root.screenName)
            }
        }

        BarCat {
            id: cat

            x: 16
            visible: Settings.barCat
            y: -height + cat.bottomGap + cat.dip
            awake: Caffeine.enabled
        }
    }

    Component.onCompleted: {
        // Quickshell singletons are lazy: touch the ones the bar itself does
        // not bind to so their timers and IPC handlers come alive.
        Audio.volume;
        Brightness.percent;
        CapsLock.capsOn;
        SystemStats.cpu;
        Media.title;
        BluetoothState.enabled;
    }
}
