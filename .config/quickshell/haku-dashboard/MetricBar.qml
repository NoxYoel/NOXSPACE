import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root

    property var theme: null
    property string icon: ""
    property string label: ""
    property string valueText: ""
    property real value: 0

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color trackColor: theme
        ? theme.glassBorder
        : Qt.rgba(1, 1, 1, 0.10)
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"
    readonly property real clampedValue: Math.max(0, Math.min(1, root.value || 0))

    spacing: 7

    RowLayout {
        Layout.fillWidth: true
        spacing: 7

        Text {
            text: root.icon
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: 15
        }

        Text {
            text: root.label
            color: root.textColor
            font.family: root.fontFamily
            font.pixelSize: 12
            font.bold: true
        }

        Item { Layout.fillWidth: true }

        Text {
            text: root.valueText
            color: root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: 11
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 6
        radius: 3
        color: root.trackColor

        Rectangle {
            width: parent.width * root.clampedValue
            height: parent.height
            radius: 3
            color: root.accentColor

            Behavior on width {
                NumberAnimation {
                    duration: 280
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
