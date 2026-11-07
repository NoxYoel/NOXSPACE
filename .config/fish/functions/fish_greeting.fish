function fish_greeting
    # Pick a random avatar for this terminal.
    if test -x "$HOME/.local/bin/avatar_for_wallpaper.sh"
        "$HOME/.local/bin/avatar_for_wallpaper.sh" >/dev/null 2>&1
    end

    if command -v fastfetch >/dev/null
        # kitty-direct embeds the real image; chafa keeps things sane elsewhere.
        set -l logo_type kitty-direct
        if not set -q KITTY_WINDOW_ID; or set -q TMUX
            set logo_type chafa
        end
        fastfetch --config "$HOME/.config/fastfetch/config.jsonc" --logo-type $logo_type
    end
end
