import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme: null
    property string icon: ""
    property string label: ""
    property string detail: ""
    property bool active: false
    property bool busy: false
    signal clicked()

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.surface : "#0b0b0b"
    readonly property color hoverColor: theme ? theme.surfaceAlt : "#161616"
    readonly property color background: theme ? theme.background : "#000000"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"

    implicitHeight: 76
    radius: 14
    color: active
        ? Qt.rgba(accentColor.r, accentColor.g, accentColor.b, 0.18)
        : (mouse.containsMouse ? hoverColor : surfaceColor)
    border.width: 1
    border.color: active ? accentColor : borderColor
    opacity: busy ? 0.62 : 1

    Behavior on color {
        ColorAnimation { duration: 140 }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 12

        Rectangle {
            Layout.preferredWidth: 38
            Layout.preferredHeight: 38
            radius: 12
            color: root.active
                ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.20)
                : root.background

            Text {
                anchors.centerIn: parent
                text: root.icon
                color: root.active ? root.accentColor : root.mutedColor
                font.family: root.fontFamily
                font.pixelSize: 19
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                text: root.label
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 13
                font.bold: true
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: root.busy ? "Updating..." : root.detail
                color: root.mutedColor
                font.family: root.fontFamily
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 8
            Layout.alignment: Qt.AlignVCenter
            radius: 4
            color: root.active ? root.accentColor : root.borderColor
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (!root.busy) root.clicked()
    }
}
