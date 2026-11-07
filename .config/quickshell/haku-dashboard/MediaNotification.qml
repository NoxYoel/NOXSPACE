import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme: null
    property var player: null
    signal dismissed()

    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.glassStrong : "#000000"
    readonly property color backgroundColor: theme ? theme.background : "#000000"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"
    readonly property string title: hasPlayer && player.trackTitle ? player.trackTitle : "Unknown track"
    readonly property string artist: hasPlayer && player.trackArtist ? player.trackArtist : "Unknown artist"
    readonly property string source: hasPlayer && player.identity ? player.identity : "Media"
    readonly property string artSource: hasPlayer && player.trackArtUrl ? player.trackArtUrl : ""
    readonly property real progress: {
        if (!hasPlayer || !player.length || player.length <= 0)
            return 0;
        return Math.max(0, Math.min(1, player.position / player.length));
    }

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
            Layout.preferredWidth: 58
            Layout.preferredHeight: 58
            Layout.alignment: Qt.AlignTop
            radius: 13
            color: root.backgroundColor
            clip: true

            Image {
                id: artwork
                anchors.fill: parent
                source: root.artSource
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                visible: root.artSource.length > 0
            }

            Text {
                anchors.centerIn: parent
                visible: !artwork.visible || artwork.status !== Image.Ready
                text: "󰎆"
                color: root.accentColor
                font.family: root.fontFamily
                font.pixelSize: 24
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "NOW PLAYING"
                    color: root.accentColor
                    font.family: root.fontFamily
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.2
                }

                Text {
                    text: root.source.toUpperCase()
                    color: root.mutedColor
                    font.family: root.fontFamily
                    font.pixelSize: 9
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
                        onClicked: root.dismissed()
                    }
                }
            }

            Text {
                text: root.title
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 13
                font.bold: true
                elide: Text.ElideRight
                maximumLineCount: 1
                Layout.fillWidth: true
            }

            Text {
                text: root.artist
                color: root.mutedColor
                font.family: root.fontFamily
                font.pixelSize: 11
                elide: Text.ElideRight
                maximumLineCount: 1
                Layout.fillWidth: true
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 2
                Layout.topMargin: 2
                radius: 1
                color: Qt.rgba(root.textColor.r, root.textColor.g, root.textColor.b, 0.10)
                visible: root.hasPlayer && root.player.length > 0

                Rectangle {
                    width: parent.width * root.progress
                    height: parent.height
                    radius: parent.radius
                    color: root.accentColor
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 1
                spacing: 4

                Item { Layout.fillWidth: true }

                IconButton {
                    width: 34
                    height: 34
                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34
                    theme: root.theme
                    icon: "󰒮"
                    enabled: root.hasPlayer && root.player.canGoPrevious
                    onClicked: if (root.hasPlayer) root.player.previous()
                }

                IconButton {
                    width: 34
                    height: 34
                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34
                    theme: root.theme
                    icon: root.hasPlayer && root.player.isPlaying ? "󰏤" : "󰐊"
                    enabled: root.hasPlayer && root.player.canTogglePlaying
                    onClicked: if (root.hasPlayer) root.player.togglePlaying()
                }

                IconButton {
                    width: 34
                    height: 34
                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34
                    theme: root.theme
                    icon: "󰒭"
                    enabled: root.hasPlayer && root.player.canGoNext
                    onClicked: if (root.hasPlayer) root.player.next()
                }

                Item { Layout.fillWidth: true }
            }
        }
    }
}
