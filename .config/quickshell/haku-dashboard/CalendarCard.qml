import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme: null
    property date currentDate: new Date()
    property int monthOffset: 0

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.surface : "#0b0b0b"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"

    readonly property date displayDate: new Date(
        currentDate.getFullYear(),
        currentDate.getMonth() + monthOffset,
        1
    )
    readonly property int firstDay: displayDate.getDay()
    readonly property int daysInMonth: new Date(
        displayDate.getFullYear(),
        displayDate.getMonth() + 1,
        0
    ).getDate()
    readonly property bool viewingCurrentMonth: monthOffset === 0

    function dayAt(index) {
        const day = index - firstDay + 1;
        return day >= 1 && day <= daysInMonth ? day : 0;
    }

    implicitHeight: 306
    radius: 18
    color: surfaceColor
    border.width: 1
    border.color: borderColor

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: Qt.formatDateTime(root.displayDate, "MMMM yyyy")
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 13
                font.bold: true
                Layout.fillWidth: true
            }

            Item {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24

                Text {
                    anchors.centerIn: parent
                    text: "󰅁"
                    color: previousMouse.containsMouse ? root.accentColor : root.mutedColor
                    font.family: root.fontFamily
                    font.pixelSize: 15
                }

                MouseArea {
                    id: previousMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.monthOffset -= 1
                }
            }

            Item {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24

                Text {
                    anchors.centerIn: parent
                    text: "󰅂"
                    color: nextMouse.containsMouse ? root.accentColor : root.mutedColor
                    font.family: root.fontFamily
                    font.pixelSize: 15
                }

                MouseArea {
                    id: nextMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.monthOffset += 1
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 0

            Repeater {
                model: ["S", "M", "T", "W", "T", "F", "S"]

                delegate: Text {
                    Layout.fillWidth: true
                    text: modelData
                    color: root.mutedColor
                    font.family: root.fontFamily
                    font.pixelSize: 10
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        Grid {
            id: daysGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 7
            spacing: 2

            readonly property real cellSize: Math.min(
                (width - spacing * 6) / 7,
                (height - spacing * 5) / 6
            )

            Repeater {
                model: 42

                delegate: Item {
                    width: daysGrid.cellSize
                    height: daysGrid.cellSize

                    readonly property int dayNumber: root.dayAt(index)
                    readonly property bool isToday: root.viewingCurrentMonth
                        && dayNumber === root.currentDate.getDate()

                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - 2
                        height: parent.height - 2
                        radius: 8
                        color: parent.isToday
                            ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.22)
                            : "transparent"
                        border.width: parent.isToday ? 1 : 0
                        border.color: root.accentColor

                        Text {
                            anchors.centerIn: parent
                            text: parent.parent.dayNumber > 0 ? parent.parent.dayNumber : ""
                            color: parent.parent.isToday ? root.accentColor : root.textColor
                            font.family: root.fontFamily
                            font.pixelSize: 11
                            font.bold: parent.parent.isToday
                        }
                    }
                }
            }
        }
    }
}
