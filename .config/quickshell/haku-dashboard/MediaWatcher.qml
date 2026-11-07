import QtQuick
import Quickshell.Services.Mpris

Item {
    id: root

    visible: false
    width: 0
    height: 0

    property bool enabled: true
    property bool initialized: false
    property string lastTrackKey: ""

    signal trackChanged(var player)

    readonly property var player: {
        const players = Mpris.players.values;
        if (!players || players.length === 0)
            return null;

        for (let i = 0; i < players.length; i++) {
            const candidate = players[i];
            if (candidate && candidate.isPlaying)
                return candidate;
        }

        return players[0];
    }

    function trackKey(candidate): string {
        if (!candidate)
            return "";

        const title = candidate.trackTitle || "";
        if (!title)
            return "";

        return [
            candidate.dbusName || "",
            title,
            candidate.trackArtist || "",
            candidate.trackAlbum || ""
        ].join("|");
    }

    function handleTrack(): void {
        if (!root.player)
            return;

        const key = trackKey(root.player);
        if (!key)
            return;

        if (!root.initialized) {
            root.initialized = true;
            root.lastTrackKey = key;
            return;
        }

        if (key === root.lastTrackKey)
            return;

        root.lastTrackKey = key;
        if (root.enabled)
            root.trackChanged(root.player);
    }

    onPlayerChanged: {
        root.initialized = false;
        root.lastTrackKey = "";
        debounce.stop();

        if (root.player) {
            const key = trackKey(root.player);
            if (key) {
                root.initialized = true;
                root.lastTrackKey = key;
            }
        }
    }

    Connections {
        target: root.player

        function onTrackChanged() {
            debounce.restart();
        }

        function onMetadataChanged() {
            debounce.restart();
        }
    }

    Timer {
        id: debounce
        interval: 300
        repeat: false
        onTriggered: root.handleTrack()
    }
}
