#!/usr/bin/env bash
# NOXSPACE installer
#
# Deploys the repository into the current user's home directory using symlinks
# by default. Existing files are moved to a timestamped backup first.

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODE="symlink"
BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/noxspace-backup"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$STAMP"

usage() {
    cat <<'EOF'
Usage: ./install.sh [--copy|--symlink]

  --symlink   Link config files into $HOME (default).
  --copy      Copy config files into $HOME instead of linking.
  -h, --help  Show this help message.

Existing files are backed up under:
  ~/.local/state/noxspace-backup/<timestamp>/
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --copy) MODE="copy"; shift ;;
        --symlink) MODE="symlink"; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

if [[ "$EUID" -eq 0 ]]; then
    echo "Run this script as your normal user, not as root." >&2
    exit 1
fi

mkdir -p "$HOME"

backup_path() {
    local path="$1"
    [[ -e "$path" || -L "$path" ]] || return 0

    local rel="${path#"$HOME"/}"
    local dest="$BACKUP_DIR/$rel"
    mkdir -p "$(dirname "$dest")"
    mv "$path" "$dest"
    printf '  backup   %s\n' "$rel"
}

ensure_dir() {
    local dir="$1"
    local rel="${dir#"$HOME"/}"
    local cur="$HOME"
    local part
    local -a parts=()

    IFS='/' read -r -a parts <<< "$rel"
    for part in "${parts[@]}"; do
        [[ -n "$part" ]] || continue
        cur="$cur/$part"

        if [[ -L "$cur" ]]; then
            backup_path "$cur"
            mkdir -p "$cur"
        elif [[ ! -e "$cur" ]]; then
            mkdir -p "$cur"
        elif [[ ! -d "$cur" ]]; then
            backup_path "$cur"
            mkdir -p "$cur"
        fi
    done
}

deploy_file() {
    local src="$1"
    local rel="${src#"$REPO_DIR"/}"
    local dst="$HOME/$rel"

    ensure_dir "$(dirname "$dst")"

    if [[ -L "$dst" ]]; then
        if [[ "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
            printf '  keep     %s\n' "$rel"
            return 0
        fi
        backup_path "$dst"
    elif [[ -e "$dst" ]]; then
        backup_path "$dst"
    fi

    if [[ "$MODE" == "copy" ]]; then
        cp -a "$src" "$dst"
        printf '  copy     %s\n' "$rel"
    else
        ln -s "$src" "$dst"
        printf '  link     %s\n' "$rel"
    fi
}

deploy_tree() {
    local root="$1"
    [[ -d "$root" ]] || return 0

    while IFS= read -r -d '' src; do
        case "$src" in
            */__pycache__/*|*.pyc) continue ;;
        esac
        deploy_file "$src"
    done < <(find "$root" -type f -print0)
}

seed_state() {
    local root="$REPO_DIR/.local/state/hakuspace"
    [[ -d "$root" ]] || return 0

    while IFS= read -r -d '' src; do
        local rel="${src#"$REPO_DIR"/}"
        local dst="$HOME/$rel"
        [[ -e "$dst" ]] && continue
        ensure_dir "$(dirname "$dst")"
        cp -a "$src" "$dst"
        printf '  seed     %s\n' "$rel"
    done < <(find "$root" -type f -print0)
}

force_link() {
    local link="$1"
    local target="$2"
    ensure_dir "$(dirname "$link")"

    if [[ -L "$link" && "$(readlink -f "$link")" == "$(readlink -f "$target")" ]]; then
        return 0
    fi
    if [[ -e "$link" || -L "$link" ]]; then
        backup_path "$link"
    fi
    ln -s "$target" "$link"
    printf '  link     %s\n' "${link#"$HOME"/}"
}

echo "NOXSPACE installer"
echo "  repo:   $REPO_DIR"
echo "  mode:   $MODE"
echo "  backup: $BACKUP_DIR"
echo

# Shell and application configuration
deploy_tree "$REPO_DIR/.config"

# Flattened helper scripts. Scripts use ~/.local/bin as their runtime home.
deploy_tree "$REPO_DIR/.local/bin"

# User customization layer used by Hyprland, Kitty, Fish, Waybar, and scripts.
deploy_tree "$REPO_DIR/hakucfg"

# Initial generated theme/state. Existing state is never overwritten.
seed_state

# Waybar expects its active config and style at the top level. The island layout
# is the single default; taskbar files are linked for the optional dock.
force_link "$HOME/.config/waybar/config" "$HOME/.config/waybar/island/config"
force_link "$HOME/.config/waybar/style.css" "$HOME/.config/waybar/island/style.css"
force_link "$HOME/.config/waybar/config-taskbar" "$HOME/.config/waybar/taskbar/config"
force_link "$HOME/.config/waybar/style-taskbar.css" "$HOME/.config/waybar/taskbar/style.css"

# HyprMod's generated override is intentionally not used by NOXSPACE. Move any
# stale copy aside so it cannot be mistaken for the active configuration.
for stale in \
    "$HOME/.config/hypr/hyprland-gui.lua" \
    "$HOME/.config/hypr/hyprland-gui.conf"; do
    if [[ -e "$stale" || -L "$stale" ]]; then
        backup_path "$stale"
    fi
done

chmod +x "$HOME/.local/bin"/*.sh "$HOME/.local/bin"/*.py 2>/dev/null || true

echo
echo "Installed."
echo
echo "Next steps:"
echo "  1. Make sure ~/.local/bin is in PATH."
echo "  2. Log out and back in, or restart Hyprland."
echo "  3. If Hyprland is already running, reload with: hyprctl reload"
echo "  4. Quickshell is started by Hyprland autostart: qs -c haku-dashboard -d"
echo
echo "If anything looks wrong, restore files from:"
echo "  $BACKUP_DIR"
