import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme: null
    property var player: null

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color textColor: theme ? theme.text : "#d7ddd8"
    readonly property color mutedColor: theme ? theme.muted : "#8a938c"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color surfaceColor: theme ? theme.surface : "#0b0b0b"
    readonly property color background: theme ? theme.background : "#000000"
    readonly property string fontFamily: theme ? theme.fontFamily : "JetBrainsMono Nerd Font"

    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property real progress: {
        if (!hasPlayer || !player.length || player.length <= 0)
            return 0;
        return Math.max(0, Math.min(1, player.position / player.length));
    }

    radius: 20
    color: surfaceColor
    border.width: 1
    border.color: borderColor

    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        Rectangle {
            Layout.preferredWidth: 154
            Layout.preferredHeight: 154
            Layout.alignment: Qt.AlignVCenter
            radius: 16
            color: root.background
            clip: true

            Image {
                id: albumArt
                anchors.fill: parent
                source: root.hasPlayer && root.player.trackArtUrl ? root.player.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
            }

            Text {
                anchors.centerIn: parent
                visible: albumArt.status !== Image.Ready
                text: "󰎆"
                color: root.mutedColor
                font.family: root.fontFamily
                font.pixelSize: 44
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 7

            Text {
                text: "NOW PLAYING"
                color: root.accentColor
                font.family: root.fontFamily
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 1.6
            }

            Text {
                text: root.hasPlayer ? (root.player.trackTitle || "Unknown title") : "Nothing playing"
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 22
                font.bold: true
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text: root.hasPlayer ? (root.player.trackArtist || "Unknown artist") : "Start a media player to see it here"
                color: root.mutedColor
                font.family: root.fontFamily
                font.pixelSize: 13
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Item { Layout.fillHeight: true }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 5
                radius: 3
                color: root.borderColor

                Rectangle {
                    width: parent.width * root.progress
                    height: parent.height
                    radius: 3
                    color: root.accentColor
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Item { Layout.fillWidth: true }

                IconButton {
                    icon: "󰒮"
                    theme: root.theme
                    enabled: root.hasPlayer && root.player.canGoPrevious
                    onClicked: root.player.previous()
                }

                IconButton {
                    icon: root.hasPlayer && root.player.isPlaying ? "󰏤" : "󰐊"
                    theme: root.theme
                    enabled: root.hasPlayer && root.player.canTogglePlaying
                    onClicked: root.player.togglePlaying()
                }

                IconButton {
                    icon: "󰒭"
                    theme: root.theme
                    enabled: root.hasPlayer && root.player.canGoNext
                    onClicked: root.player.next()
                }

                Item { Layout.fillWidth: true }
            }
        }
    }
}
