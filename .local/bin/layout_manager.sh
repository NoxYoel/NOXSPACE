#!/usr/bin/env bash
# Switch Hyprland's tiling layout and make it survive a reload.
#
# Usage:
#   layout_manager.sh dwindle|master|scrolling   # pick a layout
#   layout_manager.sh --cycle                    # cycle layouts
#   layout_manager.sh --get                      # print current layout
#
# Why a reload? A runtime workspace rule (for example one created by the old
# SUPER+X binding) overrides general:layout. `hyprctl reload config-only`
# clears those stale runtime rules, then re-applies the persisted layout.

set -euo pipefail

LAYOUTS=(dwindle master scrolling)

DOTFILE_LAYOUT="$HOME/.config/hypr/config/layout.lua"
CUSTOM_LUA="$HOME/hakucfg/wm/hyprland-custom.lua"

notify() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send "Hyprland" "Layout: $1" -t 1200 || true
    fi
}

current_layout() {
    local value=""
    value="$(hyprctl activeworkspace -j 2>/dev/null \
        | sed -n 's/.*"tiledLayout"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
        | head -n1)"
    if [[ -z "$value" ]]; then
        value="$(hyprctl getoption general:layout -j 2>/dev/null \
            | sed -n 's/.*"str"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
            | head -n1)"
    fi
    printf '%s' "${value:-dwindle}"
}

persist_layout() {
    local layout="$1"

    if [[ -f "$DOTFILE_LAYOUT" ]] && grep -qE '^[[:space:]]*layout[[:space:]]*=' "$DOTFILE_LAYOUT"; then
        sed -i -E \
            "s|^([[:space:]]*)layout[[:space:]]*=[[:space:]]*\"[^\"]*\"|\1layout = \"$layout\"|" \
            "$DOTFILE_LAYOUT"
        return 0
    fi

    if [[ -f "$CUSTOM_LUA" ]]; then
        if grep -qE '^[[:space:]]*layout[[:space:]]*=' "$CUSTOM_LUA"; then
            sed -i -E \
                "s|^([[:space:]]*)layout[[:space:]]*=[[:space:]]*\"[^\"]*\"|\1layout = \"$layout\"|" \
                "$CUSTOM_LUA"
        else
            printf '\n-- Layout selected from the dashboard\nhl.config({ general = { layout = "%s" } })\n' \
                "$layout" >>"$CUSTOM_LUA"
        fi
        return 0
    fi

    return 1
}

apply_layout() {
    local layout="$1"

    persist_layout "$layout" || true

    # config-only avoids a monitor re-probe and clears stale workspace rules.
    if ! hyprctl reload config-only >/dev/null 2>&1; then
        hyprctl reload >/dev/null 2>&1 || true
    fi

    # If the persisted file was not loaded for some reason, at least apply it live.
    if [[ "$(current_layout)" != "$layout" ]]; then
        if [[ -f "$HOME/.config/hypr/hyprland.lua" ]]; then
            hyprctl eval "hl.config({ general = { layout = \"$layout\" } })" >/dev/null 2>&1 || true
        else
            hyprctl keyword general:layout "$layout" >/dev/null 2>&1 || true
        fi
    fi
}

case "${1:-}" in
    --get)
        current_layout
        ;;
    --cycle)
        current="$(current_layout)"
        next="dwindle"
        for i in "${!LAYOUTS[@]}"; do
            if [[ "${LAYOUTS[$i]}" == "$current" ]]; then
                next="${LAYOUTS[$(((i + 1) % ${#LAYOUTS[@]}))]}"
                break
            fi
        done
        apply_layout "$next"
        notify "$next"
        ;;
    dwindle | master | scrolling)
        apply_layout "$1"
        notify "$1"
        ;;
    -h | --help)
        sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
        ;;
    *)
        echo "usage: $0 {dwindle|master|scrolling|--cycle|--get}" >&2
        exit 2
        ;;
esac
