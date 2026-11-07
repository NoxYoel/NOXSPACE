#!/usr/bin/env bash
# Switch between the Quickshell and SwayNC notification backends.
# Restart Quickshell when switching so only one daemon owns notifications.

set -uo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/hakuspace"
STATE_FILE="$STATE_DIR/notification_backend"
QS_CONFIG="${QS_CONFIG:-haku-dashboard}"
QS_SHELL="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/$QS_CONFIG/shell.qml"

mkdir -p "$STATE_DIR"

backend() {
    local value
    value="$(cat "$STATE_FILE" 2>/dev/null || true)"
    case "$value" in
        swaync) printf 'swaync\n' ;;
        *) printf 'quickshell\n' ;;
    esac
}

set_backend() {
    printf '%s\n' "$1" > "$STATE_FILE"
}

qs_running() {
    qs list --all 2>/dev/null | grep -Fq "Config path: $QS_SHELL"
}

notif_owner() {
    busctl --user list 2>/dev/null | awk '$1 == "org.freedesktop.Notifications" { print $3 }'
}

stop_qs() {
    qs kill -c "$QS_CONFIG" >/dev/null 2>&1 || true
    local i
    for i in $(seq 1 30); do
        qs_running || return 0
        sleep 0.1
    done
}

stop_swaync() {
    if command -v systemctl >/dev/null 2>&1; then
        systemctl --user stop swaync >/dev/null 2>&1 || true
        systemctl --user reset-failed swaync >/dev/null 2>&1 || true
    fi
    pkill -x swaync >/dev/null 2>&1 || true
}

start_swaync() {
    if command -v systemctl >/dev/null 2>&1; then
        systemctl --user reset-failed swaync >/dev/null 2>&1 || true
        systemctl --user start swaync >/dev/null 2>&1 || true
    fi
    if ! pgrep -x swaync >/dev/null 2>&1; then
        setsid swaync >/dev/null 2>&1 < /dev/null &
    fi
}

start_qs() {
    if ! qs_running; then
        qs -c "$QS_CONFIG" -d >/dev/null 2>&1 || true
    fi
}

wait_for_qs_owner() {
    local i
    for i in $(seq 1 30); do
        [[ "$(notif_owner)" == "qs" ]] && return 0
        sleep 0.1
    done
    return 1
}

wait_until_qs_releases() {
    local i
    for i in $(seq 1 30); do
        [[ "$(notif_owner)" != "qs" ]] && return 0
        sleep 0.1
    done
    return 1
}

use_quickshell() {
    set_backend quickshell
    stop_swaync
    stop_qs
    start_qs
    wait_for_qs_owner >/dev/null 2>&1 || true
}

use_swaync() {
    set_backend swaync
    stop_qs
    wait_until_qs_releases >/dev/null 2>&1 || true
    start_swaync
    start_qs
}

json_none() {
    printf '{"text":"0","alt":"none","tooltip":"","class":"none"}\n'
}

status_json() {
    local output
    if [[ "$(backend)" == "swaync" ]]; then
        output="$(timeout 2 swaync-client -swb 2>/dev/null || true)"
        if [[ -n "$output" ]]; then
            printf '%s\n' "$output"
            return
        fi
    fi

    if qs_running; then
        output="$(timeout 2 qs ipc -c "$QS_CONFIG" call dashboard notificationStatus 2>/dev/null || true)"
        if [[ -n "$output" ]]; then
            printf '%s\n' "$output"
            return
        fi
    fi

    json_none
}

toggle_panel() {
    if [[ "$(backend)" == "swaync" ]]; then
        timeout 2 swaync-client -t -sw >/dev/null 2>&1 || true
        return
    fi
    qs ipc -c "$QS_CONFIG" call dashboard toggleNotifications >/dev/null 2>&1 || true
}

toggle_dnd() {
    if [[ "$(backend)" == "swaync" ]]; then
        timeout 2 swaync-client -d -sw >/dev/null 2>&1 || true
        return
    fi
    qs ipc -c "$QS_CONFIG" call dashboard toggleDnd >/dev/null 2>&1 || true
}

autostart() {
    if [[ "$(backend)" == "swaync" ]]; then
        start_swaync
    else
        stop_swaync
    fi
}

case "${1:-status}" in
    status)
        backend
        ;;
    status-json)
        status_json
        ;;
    toggle)
        toggle_panel
        ;;
    dnd)
        toggle_dnd
        ;;
    quickshell | qs)
        use_quickshell
        ;;
    swaync)
        use_swaync
        ;;
    autostart)
        autostart
        ;;
    *)
        echo "usage: ${0##*/} [status|status-json|toggle|dnd|quickshell|swaync|autostart]" >&2
        exit 2
        ;;
esac
