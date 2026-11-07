import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme: null
    property string icon: ""
    property string label: ""
    property bool active: false

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.surface : "#0b0b0b"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"

    implicitWidth: chipRow.implicitWidth + 20
    implicitHeight: 30
    radius: 15
    color: active
        ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.16)
        : surfaceColor
    border.width: 1
    border.color: active ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.45) : borderColor

    RowLayout {
        id: chipRow
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: root.icon
            color: root.active ? root.accentColor : root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: 13
        }

        Text {
            text: root.label
            color: root.active ? root.textColor : root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.6
        }
    }
}
