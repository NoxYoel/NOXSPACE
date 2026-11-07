import QtQuick

Rectangle {
    id: root

    property var theme: null
    property string icon: ""
    property bool active: false
    signal clicked()

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.surfaceAlt : "#161616"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"

    width: 40
    height: 40
    radius: 20
    color: active
        ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.20)
        : (mouse.containsMouse ? surfaceColor : "transparent")
    border.width: 1
    border.color: active ? accentColor : borderColor
    opacity: enabled ? 1 : 0.35

    Behavior on color {
        ColorAnimation { duration: 120 }
    }

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: root.active ? root.accentColor : root.textColor
        font.family: root.fontFamily
        font.pixelSize: 19
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.enabled) root.clicked()
    }
}
