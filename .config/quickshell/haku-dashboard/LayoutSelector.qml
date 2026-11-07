import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme: null
    property string currentLayout: "dwindle"
    property bool busy: false
    signal selected(string layout)

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.surface : "#0b0b0b"
    readonly property color insetColor: theme ? theme.glassInset : "#000000"
    readonly property color hoverColor: theme ? theme.surfaceAlt : "#161616"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"

    readonly property var modes: [
        { id: "dwindle", label: "Dwindle" },
        { id: "master", label: "Master" },
        { id: "scrolling", label: "Scrolling" }
    ]

    implicitHeight: 84
    radius: 14
    color: surfaceColor
    border.width: 1
    border.color: borderColor
    opacity: busy ? 0.62 : 1

    Behavior on opacity {
        NumberAnimation { duration: 140 }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 12
        anchors.bottomMargin: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "LAYOUT"
                color: root.accentColor
                font.family: root.fontFamily
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 1.6
            }

            Item { Layout.fillWidth: true }

            Text {
                text: root.busy ? "Updating..." : root.currentLayout.toUpperCase()
                color: root.mutedColor
                font.family: root.fontFamily
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 0.8
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: root.modes

                delegate: Rectangle {
                    id: button

                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 10
                    color: root.currentLayout === modelData.id
                        ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.20)
                        : (mouse.containsMouse ? root.hoverColor : root.insetColor)
                    border.width: 1
                    border.color: root.currentLayout === modelData.id
                        ? root.accentColor
                        : root.borderColor

                    Behavior on color {
                        ColorAnimation { duration: 120 }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: root.currentLayout === modelData.id ? root.textColor : root.mutedColor
                        font.family: root.fontFamily
                        font.pixelSize: 11
                        font.bold: root.currentLayout === modelData.id
                    }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!root.busy && root.currentLayout !== modelData.id)
                                root.selected(modelData.id);
                        }
                    }
                }
            }
        }
    }
}
