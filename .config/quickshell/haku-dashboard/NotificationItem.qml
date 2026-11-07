import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme: null
    property var notification: null
    signal dismissed()
    signal actionInvoked()

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.glassStrong : "#000000"
    readonly property color backgroundColor: theme ? theme.background : "#000000"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"

    readonly property string appName: notification && notification.appName
        ? notification.appName
        : "Notification"
    readonly property string summary: notification && notification.summary
        ? notification.summary
        : "Untitled"
    readonly property string body: notification && notification.body ? notification.body : ""
    readonly property string imageSource: notification && notification.image ? notification.image : ""
    readonly property var actions: notification && notification.actions ? notification.actions : []

    width: parent ? parent.width : 0
    implicitHeight: content.implicitHeight + 28
    radius: 15
    color: surfaceColor
    border.width: 1
    border.color: borderColor

    RowLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        Rectangle {
            Layout.preferredWidth: 38
            Layout.preferredHeight: 38
            Layout.alignment: Qt.AlignTop
            radius: 11
            color: root.backgroundColor
            clip: true

            Image {
                id: thumbnail
                anchors.fill: parent
                source: root.imageSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                visible: root.imageSource.length > 0
            }

            Text {
                anchors.centerIn: parent
                visible: !thumbnail.visible || thumbnail.status !== Image.Ready
                text: root.appName.length > 0 ? root.appName.charAt(0).toUpperCase() : "?"
                color: root.accentColor
                font.family: root.fontFamily
                font.pixelSize: 17
                font.bold: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: root.appName.toUpperCase()
                    color: root.accentColor
                    font.family: root.fontFamily
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.2
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Item {
                    Layout.preferredWidth: 22
                    Layout.preferredHeight: 22

                    Text {
                        anchors.centerIn: parent
                        text: "󰅖"
                        color: closeMouse.containsMouse ? root.accentColor : root.mutedColor
                        font.family: root.fontFamily
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.notification)
                                root.notification.dismiss();
                            root.dismissed();
                        }
                    }
                }
            }

            Text {
                text: root.summary
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 13
                font.bold: true
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Text {
                visible: root.body.length > 0
                text: root.body
                color: root.mutedColor
                font.family: root.fontFamily
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                maximumLineCount: 4
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 2
                spacing: 6
                visible: root.actions.length > 0

                Repeater {
                    model: root.actions

                    delegate: Rectangle {
                        implicitWidth: actionLabel.implicitWidth + 18
                        implicitHeight: 26
                        radius: 8
                        color: actionMouse.containsMouse
                            ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.20)
                            : "transparent"
                        border.width: 1
                        border.color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.45)

                        Text {
                            id: actionLabel
                            anchors.centerIn: parent
                            text: modelData.text || "Open"
                            color: root.accentColor
                            font.family: root.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                modelData.invoke();
                                root.actionInvoked();
                            }
                        }
                    }
                }

                Item { Layout.fillWidth: true }
            }
        }
    }
}
