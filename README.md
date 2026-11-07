# NOXSPACE

My personal Hyprland dotfiles: a black-glass Quickshell dashboard, a compact
Waybar island, wallpaper-derived accents, and a small set of shell helpers.

NOXSPACE is a cleaned snapshot of my current setup. It is based on
[Haku Space](https://github.com/hakuimaku/hakuspace), with the alternate window
manager configurations, extra Waybar layouts, and the HyprMod override removed so
there is only one active desktop stack.

## What is in the box

- **Hyprland** with Lua configuration and a single `config/` tree
- **Quickshell** dashboard, notification center, and media toasts
- **Waybar** `island` layout, plus an optional taskbar
- **SwayNC** as a controlled notification fallback
- **Rofi** launcher, power menu, wallpaper picker, and theme set
- **Kitty**, **Fish**, **Starship**, **Fastfetch**, **Cava**, **Btop**, **MPV**
- **awww** wallpaper handling with wallpaper-derived accent colors
- Hyprlock, Hypridle, clipboard history, screenshots, screen recording, and
  desktop helper scripts

The live theme state and helper scripts deliberately keep the upstream
`~/.local/state/hakuspace` and `~/hakucfg` paths. That keeps the scripts and the
Quickshell QML compatible with the existing Haku Space helper layer.

## Requirements

Install the packages for your distribution. On Arch-based systems the main
pieces are:

```bash
sudo pacman -S --needed \
  hyprland quickshell waybar swaync rofi kitty fish starship fastfetch \
  cava btop mpv awww hypridle hyprlock playerctl brightnessctl \
  networkmanager blueman cliphist wl-clipboard grim slurp wl-screenrec \
  python python-pillow jq imagemagick
```

`waybar-cava` is an AUR package used by the Waybar music drawer. Optional
helpers such as `zoxide`, `direnv`, `eza`, `lazygit`, and `fcitx5` are used if
present.

## Install

```bash
git clone https://github.com/NoxYoel/NOXSPACE.git ~/NOXSPACE
cd ~/NOXSPACE
chmod +x install.sh
./install.sh
```

The installer links files into `$HOME` by default and moves any conflicting
files to:

```text
~/.local/state/noxspace-backup/<timestamp>/
```

Use `./install.sh --copy` if you prefer real copies instead of symlinks.

After installing, log out and back in, or reload Hyprland:

```bash
hyprctl reload
```

Quickshell is started by the Hyprland autostart block:

```bash
qs -c haku-dashboard -d
```

## Key bindings

| Shortcut | Action |
| --- | --- |
| `SUPER + Return` | Kitty |
| `SUPER + Q` | Close window |
| `SUPER + E` | Dolphin |
| `SUPER + C` | VS Code |
| `SUPER + T` | Telegram |
| `SUPER + M` | Tauon |
| `SUPER + R` | Rofi app launcher |
| `SUPER + Space` | Rofi app launcher |
| `SUPER + F` | Toggle maximized fullscreen |
| `SUPER + SHIFT + F` | Toggle fullscreen |
| `SUPER + V` | Clipboard menu |
| `SUPER + SHIFT + V` | Wipe clipboard history |
| `SUPER + P` | Screenshot |
| `SUPER + SHIFT + P` | Fullscreen screenshot |
| `SUPER + F11` | Toggle screen recording |
| `SUPER + TAB` | Haku menu |
| `SUPER + W` / `SUPER + Y` | Wallpaper picker |
| `SUPER + L` / `SUPER + K` | Lock screen |
| `SUPER + SHIFT + N` | Night light |
| `SUPER + N` | Toggle notification backend |
| `SUPER + SHIFT + TAB` | Toggle Quickshell dashboard |
| `SUPER + X` | Cycle tiling layout |
| `SUPER + CTRL + W` | Toggle Waybar |
| `SUPER + SHIFT + Caps Lock` | Toggle taskbar |
| `SUPER + CTRL + Space` | Play / pause media |
| `SUPER + CTRL + Left` | Previous track |
| `SUPER + CTRL + Right` | Next track |
| `SUPER + 1..0` | Switch workspace |
| `SUPER + SHIFT + 1..0` | Move window to workspace |
| `SUPER + GRAVE` | Toggle scratchpad |
| `SUPER + F1` | Toggle center-focused gaps |
| `SUPER + U` | Toggle cursor zoom |

Media keys (`XF86Audio*` and `XF86MonBrightness*`) are also bound.

## Notifications and media

Quickshell owns `org.freedesktop.Notifications` by default. SwayNC remains
available as a fallback:

```bash
notification_backend.sh quickshell
notification_backend.sh swaync
```

The backend is stored in `~/.local/state/hakuspace/notification_backend`.
Switching backends restarts the relevant daemons so only one process owns the
notification bus.

The dashboard and toast share the same Quickshell `NotificationServer`. Media
changes are watched through MPRIS. A media toast appears with previous,
play/pause, and next controls; repeated track changes update the existing toast
instead of stacking new ones.

## Layout

```text
.config/
  hypr/                 Hyprland, Hyprlock, Hypridle
  quickshell/           Dashboard, notification center, media toast
  waybar/               island layout, modules, optional taskbar
  swaync/               notification fallback
  rofi/                 launcher and picker themes
  fish/ kitty/ ...      shell and application configs
.local/bin/             Helper scripts used by keybinds and autostart
.local/state/hakuspace/ Seed theme and toggle state
hakucfg/                Personal overrides used by Hyprland and scripts
```

## Conflict cleanup

This repository intentionally keeps one active stack:

- Hyprland only; Niri, MangoWM, and Labwc configurations were removed.
- The `island` Waybar layout is the single default. Alternate layouts and their
  manager entries were removed.
- HyprMod's generated `hyprland-gui.lua` is not loaded. Its active settings and
  key bindings were folded into the canonical Hyprland files, and
  `layout_manager.sh` now edits `config/layout.lua` directly.
- Notification ownership is controlled by the backend state file rather than by
  starting both daemons at once.
- Dashboard blur is handled by Quickshell's `BackgroundEffect`; the Quickshell
  window has no Hyprland layer blur rule.

## Credits

The base theme, helper scripts, and Haku Space structure come from
[hakuimaku/hakuspace](https://github.com/hakuimaku/hakuspace), licensed under the
MIT License. NOXSPACE contains personal modifications and a trimmed desktop
stack by [NoxYoel](https://github.com/NoxYoel).

See [LICENSE](LICENSE) for the full license text.
