import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var theme: null
    property var server: null
    property bool dndOn: false
    property int volume: 0
    property bool muted: false
    property int brightness: 0
    property date currentDate: new Date()

    signal overviewRequested()
    signal dndToggled()
    signal muteToggled()
    signal volumeMoved(real value)
    signal brightnessMoved(real value)
    signal clearRequested()

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.surface : "#0b0b0b"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"

    readonly property var notifications: server ? server.trackedNotifications.values : []
    readonly property int notificationCount: notifications.length

    RowLayout {
        anchors.fill: parent
        spacing: 16

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 11

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                IconButton {
                    icon: "󰁍"
                    theme: root.theme
                    onClicked: root.overviewRequested()
                }

                Text {
                    text: "NOTIFICATIONS"
                    color: root.textColor
                    font.family: root.fontFamily
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 1.4
                }

                Rectangle {
                    implicitWidth: countLabel.implicitWidth + 14
                    implicitHeight: 20
                    radius: 10
                    color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.16)
                    border.width: 1
                    border.color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.35)

                    Text {
                        id: countLabel
                        anchors.centerIn: parent
                        text: root.notificationCount
                        color: root.accentColor
                        font.family: root.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                    }
                }

                Item { Layout.fillWidth: true }

                IconButton {
                    icon: "󰆴"
                    theme: root.theme
                    enabled: root.notificationCount > 0
                    onClicked: root.clearRequested()
                }

                IconButton {
                    icon: root.dndOn ? "󰂛" : "󰂚"
                    theme: root.theme
                    active: root.dndOn
                    onClicked: root.dndToggled()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 18
                color: root.surfaceColor
                border.width: 1
                border.color: root.borderColor

                Flickable {
                    id: notificationFlick
                    anchors.fill: parent
                    anchors.margins: 14
                    contentWidth: width
                    contentHeight: notificationColumn.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: notificationColumn
                        width: notificationFlick.width
                        spacing: 9

                        Repeater {
                            model: root.notifications

                            delegate: NotificationItem {
                                width: notificationColumn.width
                                theme: root.theme
                                notification: modelData
                            }
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    visible: root.notificationCount === 0

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.dndOn ? "󰂛" : "󰂚"
                        color: root.mutedColor
                        font.family: root.fontFamily
                        font.pixelSize: 30
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.dndOn ? "Notifications are paused" : "You're all caught up"
                        color: root.mutedColor
                        font.family: root.fontFamily
                        font.pixelSize: 12
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.dndOn
                            ? "Turn off do not disturb to receive new notifications"
                            : "New notifications will appear here"
                        color: Qt.rgba(root.mutedColor.r, root.mutedColor.g, root.mutedColor.b, 0.68)
                        font.family: root.fontFamily
                        font.pixelSize: 10
                    }
                }
            }
        }

        ColumnLayout {
            Layout.preferredWidth: 320
            Layout.minimumWidth: 320
            Layout.maximumWidth: 320
            Layout.fillHeight: true
            spacing: 12

            CalendarCard {
                Layout.fillWidth: true
                Layout.preferredHeight: 292
                theme: root.theme
                currentDate: root.currentDate
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 96
                radius: 18
                color: root.surfaceColor
                border.width: 1
                border.color: root.borderColor

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 7

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "SOUND"
                            color: root.accentColor
                            font.family: root.fontFamily
                            font.pixelSize: 9
                            font.bold: true
                            font.letterSpacing: 1.4
                        }

                        Item { Layout.fillWidth: true }

                        Item {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24

                            Text {
                                anchors.centerIn: parent
                                text: root.muted ? "󰖁" : "󰕾"
                                color: muteMouse.containsMouse ? root.accentColor : (root.muted ? root.accentColor : root.mutedColor)
                                font.family: root.fontFamily
                                font.pixelSize: 16
                            }

                            MouseArea {
                                id: muteMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.muteToggled()
                            }
                        }

                        Text {
                            text: root.muted ? "MUTED" : root.volume + "%"
                            color: root.muted ? root.accentColor : root.textColor
                            font.family: root.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }

                    LevelSlider {
                        Layout.fillWidth: true
                        theme: root.theme
                        value: root.volume / 100
                        onMoved: function(value) { root.volumeMoved(value) }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 84
                radius: 18
                color: root.surfaceColor
                border.width: 1
                border.color: root.borderColor

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 7

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "DISPLAY"
                            color: root.accentColor
                            font.family: root.fontFamily
                            font.pixelSize: 9
                            font.bold: true
                            font.letterSpacing: 1.4
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: root.brightness + "%"
                            color: root.textColor
                            font.family: root.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }

                    LevelSlider {
                        Layout.fillWidth: true
                        theme: root.theme
                        value: root.brightness / 100
                        onMoved: function(value) { root.brightnessMoved(value) }
                    }
                }
            }
        }
    }
}
