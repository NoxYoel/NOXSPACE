#!/usr/bin/env bash

# Pick a random avatar from ~/avatar each time this script runs.
#
# The chosen image is normalized into ~/.cache/fastfetch_avatar.png, which is
# what fastfetch reads.
#
# Usage:
#   avatar_for_wallpaper.sh            # pick a random avatar
#   avatar_for_wallpaper.sh --current  # print the cached avatar path only

set -euo pipefail

AVATAR_DIR="${AVATAR_DIR:-$HOME/avatar}"
CACHE_DIR="${HOME}/.cache"
AVATAR_CACHE="${CACHE_DIR}/fastfetch_avatar.png"
AVATAR_STATE="${CACHE_DIR}/current_avatar"

print_only=false
if [[ "${1:-}" == "--current" ]]; then
    print_only=true
fi

mkdir -p "$CACHE_DIR"

# Collect images in a stable order so the indexed list is predictable.
mapfile -d '' IMAGES < <(
    find "$AVATAR_DIR" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
           -o -iname '*.webp' -o -iname '*.gif' \) \
        -print0 2>/dev/null | LC_ALL=C sort -z
)

if (( ${#IMAGES[@]} == 0 )); then
    echo "avatar_for_wallpaper: no images found in $AVATAR_DIR" >&2
    exit 1
fi

count=${#IMAGES[@]}

if [[ "$print_only" == true ]]; then
    if [[ -f "$AVATAR_STATE" ]]; then
        current="$(<"$AVATAR_STATE")"
        if [[ -f "$current" ]]; then
            printf '%s\n' "$current"
            exit 0
        fi
    fi
    printf '%s\n' "${IMAGES[RANDOM % count]}"
    exit 0
fi

INDEX=$(( RANDOM % count ))
# Avoid showing the same face twice in a row when there is another option.
if (( count > 1 )) && [[ -f "$AVATAR_STATE" ]]; then
    previous="$(<"$AVATAR_STATE")"
    if [[ "${IMAGES[INDEX]}" == "$previous" ]]; then
        INDEX=$(( (INDEX + 1) % count ))
    fi
fi
AVATAR="${IMAGES[INDEX]}"

# Rebuild the cached PNG only when the chosen avatar changed or was touched.
if [[ ! -f "$AVATAR_CACHE" || ! -f "$AVATAR_STATE" \
      || "$(<"$AVATAR_STATE")" != "$AVATAR" || "$AVATAR" -nt "$AVATAR_CACHE" ]]; then
    tmp_cache="${AVATAR_CACHE}.tmp.$$"
    trap 'rm -f "$tmp_cache"' EXIT
    # Force PNG explicitly: the temp filename does not end in .png, and
    # otherwise ImageMagick writes in the source format (e.g. JPEG), which
    # fastfetch's kitty-direct logo then rejects because it requests PNG.
    if command -v magick >/dev/null 2>&1; then
        magick "$AVATAR" -auto-orient -thumbnail '512x512^' -gravity center \
            -background none -extent 512x512 -strip "png:$tmp_cache"
    elif command -v convert >/dev/null 2>&1; then
        convert "$AVATAR" -auto-orient -thumbnail '512x512^' -gravity center \
            -background none -extent 512x512 -strip "png:$tmp_cache"
    else
        echo "avatar_for_wallpaper: ImageMagick (magick or convert) is required to build the avatar PNG" >&2
        exit 1
    fi

    # Bail out instead of persisting a non-PNG file under the .png cache name.
    png_magic="$(head -c 8 "$tmp_cache" | od -An -tx1 | tr -d ' \n')"
    if [[ "$png_magic" != "89504e470d0a1a0a" ]]; then
        echo "avatar_for_wallpaper: failed to create a valid PNG from $AVATAR" >&2
        exit 1
    fi

    mv -f "$tmp_cache" "$AVATAR_CACHE"
    trap - EXIT

    printf '%s\n' "$AVATAR" > "${AVATAR_STATE}.tmp.$$"
    mv -f "${AVATAR_STATE}.tmp.$$" "$AVATAR_STATE"

    # Drop fastfetch's image-logo cache so the new face is used immediately.
    rm -rf "${CACHE_DIR}/fastfetch" 2>/dev/null || true
fi

printf '%s\n' "$AVATAR"
