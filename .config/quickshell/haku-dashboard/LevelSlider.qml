import QtQuick

Item {
    id: root

    property var theme: null
    property real value: 0
    property bool enabled: true
    signal moved(real value)

    readonly property color accentColor: theme ? theme.accent : "#638a97"
    readonly property color borderColor: theme ? theme.border : "#2a2a2a"
    readonly property color trackColor: theme ? theme.surfaceAlt : "#161616"
    readonly property real clampedValue: Math.max(0, Math.min(1, value || 0))

    implicitHeight: 22
    opacity: enabled ? 1 : 0.4

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: 6
        radius: 3
        color: root.trackColor

        Rectangle {
            width: parent.width * root.clampedValue
            height: parent.height
            radius: 3
            color: root.accentColor

            Behavior on width {
                NumberAnimation {
                    duration: 100
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Rectangle {
        x: Math.max(0, Math.min(root.width - width, root.clampedValue * root.width - width / 2))
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: root.accentColor
        border.width: 3
        border.color: root.theme ? root.theme.glassBorder : "#2a2a2a"

        Behavior on x {
            NumberAnimation {
                duration: 100
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.topMargin: -8
        anchors.bottomMargin: -8
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        function apply(mouse) {
            const ratio = Math.max(0, Math.min(1, mouse.x / root.width));
            root.moved(ratio);
        }

        onPressed: function(mouse) { apply(mouse); }
        onPositionChanged: function(mouse) { if (pressed) apply(mouse); }
        onReleased: function(mouse) { apply(mouse); }
    }
}
