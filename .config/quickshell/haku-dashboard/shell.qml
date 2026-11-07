import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

ShellRoot {
    id: shell

    property string notificationBackend: ""
    property var notificationServer: null

    function updateBackend(): void {
        const value = backendFile.text().trim();
        notificationBackend = value === "swaync" ? "swaync" : "quickshell";
    }

    FileView {
        id: backendFile
        path: Quickshell.env("HOME") + "/.local/state/hakuspace/notification_backend"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onTextChanged: shell.updateBackend()
        Component.onCompleted: shell.updateBackend()
    }

    LazyLoader {
        id: notificationServerLoader
        active: shell.notificationBackend === "quickshell"
        onItemChanged: shell.notificationServer = item

        component: Component {
            NotificationServer {
                keepOnReload: true
                persistenceSupported: true
                bodySupported: true
                bodyMarkupSupported: false
                actionsSupported: true
                actionIconsSupported: false
                imageSupported: true
                inlineReplySupported: false

                onNotification: function(notification) {
                    notification.tracked = true;
                }
            }
        }
    }

    Dashboard {
        id: dashboard
        notificationBackend: shell.notificationBackend
        notificationServer: shell.notificationServer
        mediaPlayer: mediaWatcher.player
    }

    NotificationToast {
        id: notificationToast
        server: shell.notificationServer
        mediaPlayer: mediaWatcher.player
        dndOn: dashboard.dndOn
        onActivated: dashboard.showNotifications()
        onMediaActivated: {
            dashboard.show();
            dashboard.showOverview();
        }
    }

    MediaWatcher {
        id: mediaWatcher
        onTrackChanged: function(player) {
            notificationToast.enqueueMedia(player);
        }
    }
}
