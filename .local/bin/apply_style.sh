#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/haku_theme.sh"

# Apply GTK font (best-effort)
if command -v gsettings >/dev/null 2>&1; then
    if [[ -n "${FONT_FAMILY:-}" && -n "${FONT_SIZE:-}" ]]; then
        gtk_font="${FONT_FAMILY} ${FONT_SIZE}"
        gsettings set org.gnome.desktop.interface font-name "$gtk_font" || true
        gsettings set org.gnome.desktop.interface monospace-font-name "$gtk_font" || true
    fi
fi

# Reload apps
"$HOME/.local/bin/reload_config.sh" >/dev/null 2>&1 || true

if [[ -f "$HOME/.local/bin/desktop_icons_manager.sh" ]]; then
    "$HOME/.local/bin/desktop_icons_manager.sh" --reload >/dev/null 2>&1 || true
fi

# if [[ -f "$HOME/.local/bin/taskbar_manager.sh" ]]; then
#     "$HOME/.local/bin/taskbar_manager.sh" --reload >/dev/null 2>&1 || true
# fi

swaync-client --reload-config --reload-css >/dev/null 2>&1 || true

# Waybar watches imported CSS, but reloading explicitly makes the new palette
# take effect immediately (including bars using the taskbar symlink).
for bar in waybar taskbar; do
    if pgrep -x "$bar" >/dev/null 2>&1; then
        pkill -USR2 -x "$bar" >/dev/null 2>&1 || true
    fi
done

# Quickshell hot-reloads when its QML files change. Touch the running
# instance's root QML so it re-reads generated theme colours immediately.
reload_quickshell() {
    local pid="" root="" path="" name=""
    local config_home="${XDG_CONFIG_HOME:-$HOME/.config}"

    pid="$(pgrep -x quickshell 2>/dev/null | head -n1 || true)"
    [[ -n "$pid" ]] || pid="$(pgrep -x qs 2>/dev/null | head -n1 || true)"
    [[ -n "$pid" ]] || return 0

    local -a argv=()
    mapfile -d '' -t argv < "/proc/$pid/cmdline" 2>/dev/null || return 0
    local i
    for ((i = 0; i < ${#argv[@]}; i++)); do
        case "${argv[i]}" in
            -p|--path)
                [[ $((i + 1)) -lt ${#argv[@]} ]] && path="${argv[i + 1]}"
                ;;
            --path=*)
                path="${argv[i]#--path=}"
                ;;
            -c|--config)
                [[ $((i + 1)) -lt ${#argv[@]} ]] && name="${argv[i + 1]}"
                ;;
            --config=*)
                name="${argv[i]#--config=}"
                ;;
        esac
    done

    if [[ -n "$path" ]]; then
        if [[ "$path" != /* ]]; then
            local cwd
            cwd="$(readlink -f "/proc/$pid/cwd" 2>/dev/null)" || cwd="$HOME"
            path="$cwd/$path"
        fi
        if [[ -d "$path" ]]; then
            root="$path/shell.qml"
        elif [[ -f "$path" ]]; then
            root="$path"
        fi
    elif [[ -n "$name" ]]; then
        for path in "$config_home/quickshell/$name/shell.qml" \
            "$HOME/.config/quickshell/$name/shell.qml" \
            "/etc/xdg/quickshell/$name/shell.qml"; do
            [[ -f "$path" ]] && { root="$path"; break; }
        done
    else
        for path in "$config_home/quickshell/shell.qml" \
            "$HOME/.config/quickshell/shell.qml" \
            "/etc/xdg/quickshell/shell.qml"; do
            [[ -f "$path" ]] && { root="$path"; break; }
        done
    fi

    [[ -f "$root" ]] && touch -- "$root" 2>/dev/null || true
}
reload_quickshell

for s in /tmp/kitty-*; do
    [[ -S "$s" ]] || continue
    kitty @ --to "unix:$s" ls >/dev/null 2>&1 || continue
    kitty @ --to "unix:$s" load-config >/dev/null 2>&1 || true
done

if [[ -f "$HOME/.local/bin/cava_manager.sh" ]]; then
    "$HOME/.local/bin/cava_manager.sh" reload >/dev/null 2>&1 || true
fi
