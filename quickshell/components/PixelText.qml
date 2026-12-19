import QtQuick
import "../theme"

// Text with integer sizing, full hinting and an optional hard pixel shadow.
// Keep pixelSize even and come from Theme's scale.
Item {
    id: root

    property string text: ""
    property color color: Theme.text
    property color shadowColor: Theme.ink
    property int pixelSize: Theme.body
    property string family: Theme.uiFont
    property bool bold: false
    property bool shadow: false
    property int shadowOffset: 2
    property int horizontalAlignment: Text.AlignLeft
    property int verticalAlignment: Text.AlignVCenter
    property int wrapMode: Text.NoWrap
    property int elide: Text.ElideNone
    property int maximumLineCount: 0
    property real lineHeight: 0.92

    implicitWidth: main.implicitWidth
    implicitHeight: main.implicitHeight

    Text {
        id: shadowText

        visible: root.shadow
        x: root.shadowOffset
        y: root.shadowOffset
        width: main.width
        height: main.height
        text: root.text
        color: root.shadowColor
        opacity: 0.72
        font.family: root.family
        font.pixelSize: root.pixelSize
        font.weight: root.bold ? Font.Bold : Font.Normal
        font.hintingPreference: Font.PreferFullHinting
        renderType: Text.NativeRendering
        horizontalAlignment: root.horizontalAlignment
        verticalAlignment: root.verticalAlignment
        wrapMode: root.wrapMode
        elide: root.elide
        maximumLineCount: root.maximumLineCount
        lineHeight: root.lineHeight
        lineHeightMode: Text.ProportionalHeight
        textFormat: Text.PlainText
    }

    Text {
        id: main

        anchors.fill: parent
        text: root.text
        color: root.color
        font.family: root.family
        font.pixelSize: root.pixelSize
        font.weight: root.bold ? Font.Bold : Font.Normal
        font.hintingPreference: Font.PreferFullHinting
        renderType: Text.NativeRendering
        horizontalAlignment: root.horizontalAlignment
        verticalAlignment: root.verticalAlignment
        wrapMode: root.wrapMode
        elide: root.elide
        maximumLineCount: root.maximumLineCount
        lineHeight: root.lineHeight
        lineHeightMode: Text.ProportionalHeight
        textFormat: Text.PlainText
    }
}
