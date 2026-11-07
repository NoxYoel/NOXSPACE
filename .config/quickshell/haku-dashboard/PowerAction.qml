import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme: null
    property string icon: ""
    property string label: ""
    property bool danger: false
    property bool armed: false
    signal clicked()

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.surfaceAlt : "#161616"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"
    readonly property color dangerColor: "#ff7a7a"

    implicitHeight: 44
    radius: 12
    color: armed
        ? Qt.rgba(1.0, 0.34, 0.34, 0.18)
        : (mouse.containsMouse ? surfaceColor : "transparent")
    border.width: 1
    border.color: armed
        ? dangerColor
        : (danger ? Qt.rgba(1.0, 0.42, 0.42, 0.35) : borderColor)

    Behavior on color {
        ColorAnimation { duration: 120 }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Text {
            text: root.icon
            color: (root.danger || root.armed) ? root.dangerColor : root.mutedColor
            font.family: root.fontFamily
            font.pixelSize: 17
        }

        Text {
            text: root.armed ? "Click again to " + root.label.toLowerCase() : root.label
            color: root.armed ? root.dangerColor : root.textColor
            font.family: root.fontFamily
            font.pixelSize: 12
            font.bold: true
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        Text {
            visible: root.armed
            text: "!"
            color: root.dangerColor
            font.family: root.fontFamily
            font.pixelSize: 15
            font.bold: true
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
