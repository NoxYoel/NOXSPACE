import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    property var server: null
    property var mediaPlayer: null
    property bool dndOn: false
    property var currentItem: null
    property var queue: []

    signal activated()
    signal mediaActivated()

    Theme { id: theme }

    screen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    visible: currentItem !== null && !dndOn
    color: "transparent"
    surfaceFormat.opaque: false
    implicitWidth: 380
    implicitHeight: Math.max(1, toastLoader.item ? toastLoader.item.implicitHeight : 1)
    anchors {
        top: true
        right: true
    }
    margins {
        top: 52
        right: 24
    }
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    focusable: false
    aboveWindows: true
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "haku-notification-toast"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    BackgroundEffect.blurRegion: Region {
        item: toastBody
        radius: 15
    }

    onDndOnChanged: {
        if (dndOn) {
            autoHide.stop();
            nextTimer.stop();
            queue = [];
            currentItem = null;
        }
    }

    function isMediaPlayerNotification(notification): bool {
        if (!notification || !mediaPlayer)
            return false;

        const notificationEntry = (notification.desktopEntry || "").toLowerCase();
        const playerEntry = (mediaPlayer.desktopEntry || "").toLowerCase();
        return notificationEntry.length > 0 && notificationEntry === playerEntry;
    }

    function enqueue(notification): void {
        if (!notification)
            return;

        // The active player already sends its own "now playing" notification.
        // Replace that entry with the media toast so it does not appear twice.
        if (isMediaPlayerNotification(notification)) {
            notification.tracked = false;
            notification.dismiss();
            return;
        }

        if (dndOn)
            return;

        enqueueItem({ kind: "notification", value: notification });
    }

    function enqueueMedia(player): void {
        if (!player || dndOn)
            return;

        const item = { kind: "media", value: player };

        if (currentItem !== null && currentItem.kind === "media") {
            currentItem = item;
            autoHide.restart();
            return;
        }

        for (let i = 0; i < queue.length; i++) {
            if (queue[i].kind === "media") {
                queue.splice(i, 1);
                break;
            }
        }

        enqueueItem(item);
    }

    function enqueueItem(item): void {
        if (!item)
            return;
        if (currentItem === null) {
            showItem(item);
            return;
        }
        if (queue.length >= 5)
            queue.shift();
        queue.push(item);
    }

    function showItem(item): void {
        currentItem = item;
        autoHide.restart();
    }

    function finish(): void {
        autoHide.stop();
        currentItem = null;
        if (queue.length > 0)
            nextTimer.restart();
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.currentItem !== null && root.currentItem.kind === "media")
                root.mediaActivated();
            else
                root.activated();
            root.finish();
        }
        onContainsMouseChanged: {
            if (containsMouse)
                autoHide.stop();
            else if (root.currentItem !== null)
                autoHide.restart();
        }
    }

    Item {
        id: toastBody
        anchors.fill: parent

        Loader {
            id: toastLoader
            anchors.fill: parent
            sourceComponent: root.currentItem
                ? (root.currentItem.kind === "media" ? mediaComponent : notificationComponent)
                : null
        }
    }

    Component {
        id: notificationComponent

        NotificationItem {
            theme: theme
            notification: root.currentItem ? root.currentItem.value : null
            onDismissed: root.finish()
            onActionInvoked: root.finish()
        }
    }

    Component {
        id: mediaComponent

        MediaNotification {
            theme: theme
            player: root.currentItem ? root.currentItem.value : null
            onDismissed: root.finish()
        }
    }

    Connections {
        target: root.server

        function onNotification(notification) {
            root.enqueue(notification);
        }
    }

    Timer {
        id: autoHide
        interval: 6000
        repeat: false
        onTriggered: root.finish()
    }

    Timer {
        id: nextTimer
        interval: 140
        repeat: false
        onTriggered: {
            if (root.currentItem === null && root.queue.length > 0)
                root.showItem(root.queue.shift());
        }
    }
}
