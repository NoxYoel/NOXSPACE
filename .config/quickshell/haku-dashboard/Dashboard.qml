import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import Quickshell.Services.UPower
import Quickshell.Wayland

PanelWindow {
    id: root

    property bool opened: false
    property string armedPower: ""
    property string pendingAction: ""
    property bool wifiOn: false
    property bool btOn: false
    property bool dndOn: false
    property bool nightOn: false
    property bool audioMuted: false
    property int audioVolume: 0
    property int brightness: 0
    property string view: "overview"
    property real cpuUsage: 0
    property real memUsed: 0
    property real memTotal: 0
    property var previousCpu: null
    property string currentLayout: "dwindle"
    property bool layoutBusy: false

    property var mediaPlayer: null
    readonly property var player: mediaPlayer ? mediaPlayer : (Mpris.players.values.length > 0 ? Mpris.players.values[0] : null)
    readonly property var battery: UPower.displayDevice

    property string notificationBackend: ""
    property var notificationServer: null
    readonly property var notifications: notificationServer
        ? notificationServer.trackedNotifications.values
        : []
    readonly property int notificationCount: notifications.length

    readonly property string greeting: {
        const hour = clock.hours;
        if (hour < 5)
            return "Good night";
        if (hour < 12)
            return "Good morning";
        if (hour < 18)
            return "Good afternoon";
        return "Good evening";
    }

    readonly property string batteryText:
        battery && battery.ready ? Math.round(battery.percentage) + "%" : "N/A"

    readonly property string batteryIcon: {
        if (!battery || !battery.ready)
            return "󰂑";
        if (battery.state === UPowerDeviceState.Charging)
            return "󰂄";
        if (battery.percentage >= 90)
            return "󰁹";
        if (battery.percentage >= 60)
            return "󰂀";
        if (battery.percentage >= 40)
            return "󰁾";
        if (battery.percentage >= 20)
            return "󰁼";
        return "󰂃";
    }

    readonly property string batteryDetail: {
        if (!battery || !battery.ready)
            return "No battery detected";
        if (battery.state === UPowerDeviceState.Charging)
            return "Charging";
        if (battery.state === UPowerDeviceState.Discharging)
            return "Discharging";
        if (battery.state === UPowerDeviceState.FullyCharged)
            return "Fully charged";
        return UPower.onBattery ? "On battery" : "On AC";
    }

    readonly property string batteryTime: {
        if (!battery || !battery.ready)
            return "";
        if (battery.state === UPowerDeviceState.Charging && battery.timeToFull > 0)
            return formatDuration(battery.timeToFull);
        if (battery.state === UPowerDeviceState.Discharging && battery.timeToEmpty > 0)
            return formatDuration(battery.timeToEmpty);
        return "";
    }

    screen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    visible: opened
    color: "transparent"
    surfaceFormat.opaque: false
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    focusable: true
    aboveWindows: true
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "haku-dashboard"
    WlrLayershell.keyboardFocus: opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    BackgroundEffect.blurRegion: Region {
        item: card
        radius: 26
    }

    onOpenedChanged: {
        if (opened) {
            keyCatcher.forceActiveFocus();
            refreshAll();
        } else {
            armedPower = "";
            view = "overview";
        }
    }

    Component.onCompleted: refreshAll()

    function show(): void {
        opened = true;
    }

    function hide(): void {
        opened = false;
    }

    function toggle(): void {
        if (opened)
            hide();
        else
            show();
    }

    function showOverview(): void {
        view = "overview";
    }

    function showNotifications(): void {
        show();
        view = "notifications";
    }

    function toggleNotifications(): void {
        if (opened && view === "notifications") {
            hide();
        } else {
            showNotifications();
        }
    }

    function clearNotifications(): void {
        if (!notificationServer)
            return;
        const items = notificationServer.trackedNotifications.values;
        for (let i = items.length - 1; i >= 0; i--)
            items[i].dismiss();
    }

    function notificationStatus(): string {
        const count = notificationCount;
        const alt = dndOn
            ? (count > 0 ? "dnd-notification" : "dnd-none")
            : (count > 0 ? "notification" : "none");
        return JSON.stringify({
            text: String(count),
            alt: alt,
            tooltip: dndOn ? "Notifications paused" : count + " notification" + (count === 1 ? "" : "s"),
            class: dndOn ? "dnd" : "none"
        });
    }

    function formatDuration(seconds): string {
        const total = Math.max(0, Math.round(seconds));
        const hours = Math.floor(total / 3600);
        const minutes = Math.floor((total % 3600) / 60);
        return hours > 0 ? hours + "h " + minutes + "m" : minutes + "m";
    }

    function startProcess(process): void {
        if (process.running)
            process.running = false;
        process.running = true;
    }

    function refreshAll(): void {
        startProcess(layoutState);
        if (!opened)
            return;
        startProcess(wifiState);
        startProcess(bluetoothState);
        if (notificationBackend === "swaync")
            startProcess(dndState);
        startProcess(nightState);
        startProcess(audioState);
        startProcess(brightnessState);
        startProcess(statsProcess);
    }

    function updateStats(output): void {
        if (!output)
            return;

        const lines = output.trim().split("\n");
        if (lines.length < 2)
            return;

        const cpu = lines[0].trim().split(/\s+/).map(Number);
        const memory = lines[1].trim().split(/\s+/).map(Number);

        if (cpu.length >= 2 && isFinite(cpu[0]) && isFinite(cpu[1])) {
            if (previousCpu && cpu[0] > previousCpu[0]) {
                const totalDelta = cpu[0] - previousCpu[0];
                const idleDelta = cpu[1] - previousCpu[1];
                cpuUsage = Math.max(0, Math.min(100, 100 * (1 - idleDelta / totalDelta)));
            }
            previousCpu = cpu;
        }

        if (memory.length >= 2 && memory[0] > 0) {
            memTotal = memory[0] / 1048576;
            memUsed = (memory[0] - memory[1]) / 1048576;
        }
    }

    function runAction(kind, args): void {
        pendingAction = kind;
        actionProcess.exec(args);
    }

    function toggleWifi(): void {
        const command =
            "state=$(nmcli -t -f WIFI g 2>/dev/null); " +
            "if [ \"$state\" = enabled ]; then nmcli radio wifi off; else nmcli radio wifi on; fi";
        runAction("wifi", ["sh", "-c", command]);
    }

    function toggleBluetooth(): void {
        const command =
            "if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; " +
            "then bluetoothctl power off; else bluetoothctl power on; fi";
        runAction("bluetooth", ["sh", "-c", command]);
    }

    function toggleDnd(): void {
        if (notificationBackend !== "swaync") {
            dndOn = !dndOn;
            return;
        }
        runAction("dnd", ["swaync-client", "-d"]);
    }

    function setVolume(value): void {
        audioVolume = Math.round(Math.max(0, Math.min(1, value)) * 100);
        volumeTimer.restart();
    }

    function setBrightness(value): void {
        brightness = Math.round(Math.max(0, Math.min(1, value)) * 100);
        brightnessTimer.restart();
    }

    function toggleNightLight(): void {
        runAction("nightlight", ["sh", "-c", "$HOME/.local/bin/nightlight_toggle.sh"]);
    }

    function toggleAudio(): void {
        runAction("audio", ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
    }

    function setLayout(mode): void {
        if (layoutBusy || !mode)
            return;
        if (mode === currentLayout) {
            startProcess(layoutState);
            return;
        }
        layoutBusy = true;
        currentLayout = mode;
        layoutProcess.exec([Quickshell.env("HOME") + "/.local/bin/layout_manager.sh", mode]);
    }

    function powerAction(kind): void {
        if (kind === "reboot" || kind === "shutdown") {
            if (armedPower !== kind) {
                armedPower = kind;
                disarmTimer.restart();
                return;
            }
            armedPower = "";
        }

        hide();
        const commands = {
            lock: ["sh", "-c", "$HOME/.local/bin/lock.sh"],
            logout: ["hyprctl", "dispatch", "exit"],
            suspend: ["systemctl", "suspend"],
            reboot: ["systemctl", "reboot"],
            shutdown: ["systemctl", "poweroff"]
        };
        if (commands[kind])
            powerProcess.exec(commands[kind]);
    }

    Theme { id: theme }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Process {
        id: statsProcess
        command: ["sh", "-c", "awk '/^cpu / {print $2+$3+$4+$5+$6+$7+$8, $5+$6}' /proc/stat; awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {a=$2} END {print t, a}' /proc/meminfo"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.updateStats(this.text)
        }
    }

    Process {
        id: wifiState
        command: ["nmcli", "-t", "-f", "WIFI", "g"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.wifiOn = this.text.trim().startsWith("enabled")
        }
    }

    Process {
        id: bluetoothState
        command: ["bluetoothctl", "show"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                const match = this.text.match(/Powered:\s*(yes|no)/);
                root.btOn = !!match && match[1] === "yes";
            }
        }
    }

    Process {
        id: dndState
        command: ["swaync-client", "-D"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.dndOn = this.text.trim() === "true"
        }
    }

    Process {
        id: nightState
        command: ["pgrep", "-x", "hyprsunset"]
        onExited: function(exitCode, exitStatus) {
            root.nightOn = exitCode === 0;
        }
    }

    Process {
        id: audioState
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                const output = this.text;
                const volume = output.match(/Volume:\s*([0-9.]+)/);
                root.audioMuted = output.includes("[MUTED]");
                root.audioVolume = volume ? Math.round(parseFloat(volume[1]) * 100) : 0;
            }
        }
    }

    Process {
        id: brightnessState
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                const fields = this.text.trim().split(",");
                const percent = fields.length > 3 ? parseInt(fields[3].replace("%", "")) : 0;
                root.brightness = isFinite(percent) ? Math.max(0, Math.min(100, percent)) : 0;
            }
        }
    }

    Process {
        id: layoutState
        command: ["hyprctl", "activeworkspace", "-j"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                try {
                    const workspace = JSON.parse(this.text);
                    if (workspace && workspace.tiledLayout)
                        root.currentLayout = workspace.tiledLayout;
                } catch (error) {}
            }
        }
    }

    Process {
        id: layoutProcess
        onExited: {
            root.layoutBusy = false;
            root.startProcess(layoutState);
            delayedRefresh.start();
        }
    }

    Process {
        id: volumeProcess
        onExited: delayedRefresh.start()
    }

    Process {
        id: brightnessProcess
        onExited: delayedRefresh.start()
    }

    Process {
        id: actionProcess
        onExited: {
            root.pendingAction = "";
            delayedRefresh.start();
        }
    }

    Process { id: powerProcess }

    Timer {
        id: statsTimer
        interval: 1000
        repeat: true
        running: root.opened
        onTriggered: if (!statsProcess.running) statsProcess.running = true
    }

    Timer {
        id: delayedRefresh
        interval: 500
        repeat: false
        onTriggered: root.refreshAll()
    }

    Timer {
        id: volumeTimer
        interval: 90
        repeat: false
        onTriggered: {
            if (volumeProcess.running)
                volumeTimer.restart();
            else
                volumeProcess.exec(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (root.audioVolume / 100).toFixed(2)]);
        }
    }

    Timer {
        id: brightnessTimer
        interval: 90
        repeat: false
        onTriggered: {
            if (brightnessProcess.running)
                brightnessTimer.restart();
            else
                brightnessProcess.exec(["brightnessctl", "set", root.brightness + "%"]);
        }
    }

    Timer {
        id: disarmTimer
        interval: 3200
        repeat: false
        onTriggered: root.armedPower = ""
    }


    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.34)

        MouseArea {
            anchors.fill: parent
            onClicked: root.hide()
        }
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: root.opened
        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape) {
                root.hide();
                event.accepted = true;
            } else if (event.key === Qt.Key_1) {
                root.setLayout("dwindle");
                event.accepted = true;
            } else if (event.key === Qt.Key_2) {
                root.setLayout("master");
                event.accepted = true;
            } else if (event.key === Qt.Key_3) {
                root.setLayout("scrolling");
                event.accepted = true;
            }
        }
    }

    Rectangle {
        id: card
        width: Math.min(1080, root.width - 64)
        height: Math.min(760, root.height - 64)
        anchors.centerIn: parent
        radius: 26
        color: theme.glassStrong
        border.width: 1
        border.color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.35)
        opacity: root.opened ? 1 : 0
        scale: root.opened ? 1 : 0.985

        Behavior on opacity {
            NumberAnimation { duration: 150 }
        }
        Behavior on scale {
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 18

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        text: root.greeting.toUpperCase()
                        color: theme.accent
                        font.family: theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: 1.8
                    }

                    Text {
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: theme.text
                        font.family: theme.fontFamily
                        font.pixelSize: 64
                        font.bold: true
                        font.letterSpacing: -1.5
                    }

                    Text {
                        text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
                        color: theme.muted
                        font.family: theme.fontFamily
                        font.pixelSize: 13
                    }
                }

                Item { Layout.fillWidth: true }

                RowLayout {
                    Layout.alignment: Qt.AlignTop
                    spacing: 8

                    Item {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40

                        IconButton {
                            anchors.fill: parent
                            icon: root.view === "notifications" ? "󰂛" : "󰂚"
                            theme: theme
                            active: root.view === "notifications"
                            onClicked: {
                                if (root.view === "notifications")
                                    root.showOverview();
                                else
                                    root.showNotifications();
                            }
                        }

                        Rectangle {
                            visible: root.notificationCount > 0
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.rightMargin: -3
                            anchors.topMargin: -3
                            width: 17
                            height: 17
                            radius: 9
                            color: theme.accent
                            border.width: 2
                            border.color: theme.glassBorder

                            Text {
                                anchors.centerIn: parent
                                text: root.notificationCount > 9 ? "9+" : root.notificationCount
                                color: theme.background
                                font.family: theme.fontFamily
                                font.pixelSize: 8
                                font.bold: true
                            }
                        }
                    }

                    StatusChip {
                        theme: theme
                        icon: "󰖩"
                        label: root.wifiOn ? "ONLINE" : "OFFLINE"
                        active: root.wifiOn
                    }

                    StatusChip {
                        theme: theme
                        icon: "󰂯"
                        label: root.btOn ? "BLUETOOTH" : "BT OFF"
                        active: root.btOn
                    }

                    StatusChip {
                        theme: theme
                        icon: root.batteryIcon
                        label: root.batteryText
                        active: UPower.onBattery
                    }

                    IconButton {
                        icon: "󰅖"
                        theme: theme
                        onClicked: root.hide()
                    }
                }
            }

            RowLayout {
                id: mainRow
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.view === "overview"
                spacing: 18

                ColumnLayout {
                    id: leftColumn
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 16

                    MediaCard {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        theme: theme
                        player: root.player
                    }

                    GridLayout {
                        id: toggleGrid
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 10

                        ToggleTile {
                            Layout.fillWidth: true
                            theme: theme
                            icon: "󰖩"
                            label: "Wi-Fi"
                            detail: root.wifiOn ? "Connected" : "Disabled"
                            active: root.wifiOn
                            busy: root.pendingAction === "wifi"
                            onClicked: root.toggleWifi()
                        }

                        ToggleTile {
                            Layout.fillWidth: true
                            theme: theme
                            icon: "󰂯"
                            label: "Bluetooth"
                            detail: root.btOn ? "Powered on" : "Powered off"
                            active: root.btOn
                            busy: root.pendingAction === "bluetooth"
                            onClicked: root.toggleBluetooth()
                        }

                        ToggleTile {
                            Layout.fillWidth: true
                            theme: theme
                            icon: "󰂛"
                            label: "Do not disturb"
                            detail: root.dndOn ? "Notifications paused" : "Notifications on"
                            active: root.dndOn
                            busy: root.pendingAction === "dnd"
                            onClicked: root.toggleDnd()
                        }

                        ToggleTile {
                            Layout.fillWidth: true
                            theme: theme
                            icon: "󰔏"
                            label: "Night light"
                            detail: root.nightOn ? "Warm screen" : "Neutral screen"
                            active: root.nightOn
                            busy: root.pendingAction === "nightlight"
                            onClicked: root.toggleNightLight()
                        }

                        ToggleTile {
                            Layout.fillWidth: true
                            Layout.columnSpan: 2
                            theme: theme
                            icon: root.audioMuted ? "󰖁" : "󰕾"
                            label: "Audio"
                            detail: root.audioMuted ? "Muted" : root.audioVolume + "% volume"
                            active: root.audioMuted
                            busy: root.pendingAction === "audio"
                            onClicked: root.toggleAudio()
                        }
                    }

                    LayoutSelector {
                        Layout.fillWidth: true
                        theme: theme
                        currentLayout: root.currentLayout
                        busy: root.layoutBusy
                        onSelected: function(mode) { root.setLayout(mode); }
                    }
                }

                ColumnLayout {
                    id: rightColumn
                    Layout.fillWidth: false
                    Layout.minimumWidth: 360
                    Layout.maximumWidth: 360
                    Layout.preferredWidth: 360
                    Layout.fillHeight: true
                    spacing: 16

                    Rectangle {
                        id: statsCard
                        Layout.fillWidth: true
                        Layout.preferredHeight: systemColumn.implicitHeight + 40
                        radius: 18
                        color: theme.surface
                        border.width: 1
                        border.color: theme.border

                        ColumnLayout {
                            id: systemColumn
                            anchors.fill: parent
                            anchors.margins: 20
                            spacing: 14

                            Text {
                                text: "SYSTEM"
                                color: theme.accent
                                font.family: theme.fontFamily
                                font.pixelSize: 10
                                font.bold: true
                                font.letterSpacing: 1.6
                            }

                            MetricBar {
                                Layout.fillWidth: true
                                theme: theme
                                icon: "󰻠"
                                label: "CPU"
                                value: root.cpuUsage / 100
                                valueText: Math.round(root.cpuUsage) + "%"
                            }

                            MetricBar {
                                Layout.fillWidth: true
                                theme: theme
                                icon: "󰍛"
                                label: "Memory"
                                value: root.memTotal > 0 ? root.memUsed / root.memTotal : 0
                                valueText: root.memTotal > 0
                                    ? root.memUsed.toFixed(1) + " / " + root.memTotal.toFixed(1) + " GB"
                                    : "—"
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 1
                                color: theme.border
                            }

                            MetricBar {
                                Layout.fillWidth: true
                                theme: theme
                                icon: root.batteryIcon
                                label: "Battery"
                                value: root.battery && root.battery.ready ? root.battery.percentage / 100 : 0
                                valueText: root.batteryText
                            }

                            Text {
                                text: root.batteryDetail + (root.batteryTime ? "  ·  " + root.batteryTime : "")
                                color: theme.muted
                                font.family: theme.fontFamily
                                font.pixelSize: 11
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Rectangle {
                        id: powerCard
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 18
                        color: theme.surface
                        border.width: 1
                        border.color: theme.border

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 20
                            spacing: 10

                            Text {
                                text: "POWER"
                                color: theme.accent
                                font.family: theme.fontFamily
                                font.pixelSize: 10
                                font.bold: true
                                font.letterSpacing: 1.6
                            }

                            Text {
                                text: "Session actions"
                                color: theme.muted
                                font.family: theme.fontFamily
                                font.pixelSize: 11
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                columns: 2
                                columnSpacing: 10
                                rowSpacing: 10

                                PowerAction {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    theme: theme
                                    icon: "󰌾"
                                    label: "Lock"
                                    onClicked: root.powerAction("lock")
                                }

                                PowerAction {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    theme: theme
                                    icon: "󰍃"
                                    label: "Log out"
                                    onClicked: root.powerAction("logout")
                                }

                                PowerAction {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    theme: theme
                                    icon: "󰒲"
                                    label: "Suspend"
                                    onClicked: root.powerAction("suspend")
                                }

                                PowerAction {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    theme: theme
                                    icon: "󰜉"
                                    label: "Reboot"
                                    danger: true
                                    armed: root.armedPower === "reboot"
                                    onClicked: root.powerAction("reboot")
                                }

                                PowerAction {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    Layout.columnSpan: 2
                                    theme: theme
                                    icon: "󰐥"
                                    label: "Shutdown"
                                    danger: true
                                    armed: root.armedPower === "shutdown"
                                    onClicked: root.powerAction("shutdown")
                                }
                            }
                        }
                    }
                }
            }

            NotificationView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.view === "notifications"
                theme: theme
                server: root.notificationServer
                dndOn: root.dndOn
                volume: root.audioVolume
                muted: root.audioMuted
                brightness: root.brightness
                currentDate: clock.date
                onOverviewRequested: root.showOverview()
                onDndToggled: root.toggleDnd()
                onMuteToggled: root.toggleAudio()
                onVolumeMoved: function(value) { root.setVolume(value) }
                onBrightnessMoved: function(value) { root.setBrightness(value) }
                onClearRequested: root.clearNotifications()
            }
        }
    }

    IpcHandler {
        target: "dashboard"

        function toggle(): void { root.toggle(); }
        function open(): void { root.show(); }
        function close(): void { root.hide(); }
        function isOpen(): bool { return root.opened; }
        function refresh(): void { root.refreshAll(); }
        function showNotifications(): void { root.showNotifications(); }
        function showOverview(): void { root.showOverview(); }
        function toggleNotifications(): void { root.toggleNotifications(); }
        function toggleDnd(): void { root.toggleDnd(); }
        function setLayout(mode: string): void { root.setLayout(mode); }
        function currentLayoutName(): string { return root.currentLayout; }
        function setVolume(value: real): void { root.setVolume(value); }
        function setBrightness(value: real): void { root.setBrightness(value); }
        function clearNotifications(): void { root.clearNotifications(); }
        function notificationCount(): int { return root.notificationCount; }
        function notificationBackendName(): string { return root.notificationBackend; }
        function notificationStatus(): string { return root.notificationStatus(); }
    }
}
