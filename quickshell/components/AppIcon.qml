import QtQuick

// One app icon slot: the real theme icon drawn smoothly at native quality.
// `hasIcon` only turns true once the source has actually loaded, so callers
// can fall back to a PixelIcon instead of showing a blank box.
Item {
    id: root

    property string source: ""
    property int size: 20

    readonly property bool hasIcon: root.source !== "" && icon.status === Image.Ready

    implicitWidth: root.size
    implicitHeight: root.size

    Image {
        id: icon

        anchors.fill: parent
        visible: root.hasIcon
        source: root.source
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }
}
