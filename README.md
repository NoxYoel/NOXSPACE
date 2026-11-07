<div align="center">

# 🌌 NOXSPACE

### black glass · wallpaper accents · quiet performance

[![Hyprland](https://img.shields.io/badge/Hyprland-1f2937?style=for-the-badge&logo=wayland&logoColor=white)](https://hypr.land)
[![Quickshell](https://img.shields.io/badge/Quickshell-7c3aed?style=for-the-badge&logo=qt&logoColor=white)](https://quickshell.org)
[![Waybar](https://img.shields.io/badge/Waybar-f59e0b?style=for-the-badge&logo=wayland&logoColor=111827)](https://github.com/Alexays/Waybar)
[![Fish](https://img.shields.io/badge/Fish-0ea5e9?style=for-the-badge&logo=fishshell&logoColor=white)](https://fishshell.com)
[![Kitty](https://img.shields.io/badge/Kitty-ec4899?style=for-the-badge&logo=gnometerminal&logoColor=white)](https://sw.kovidgoyal.net/kitty/)
[![MIT](https://img.shields.io/badge/License-MIT-10b981?style=for-the-badge&logo=opensourceinitiative&logoColor=white)](LICENSE)
[![Repo size](https://img.shields.io/badge/Repo_size-1.8_MB-8b5cf6?style=for-the-badge&logo=github&logoColor=white)](https://github.com/NoxYoel/NOXSPACE)

</div>

<p align="center">
  <a href="assets/preview/preview-01.webp">
    <img src="assets/preview/preview-01.webp" alt="NOXSPACE desktop preview" width="100%">
  </a>
</p>

<p align="center"><i>Click a preview to open the full-resolution screenshot.</i></p>

## ✨ Preview

<table>
  <tr>
    <td width="50%">
      <a href="assets/preview/preview-02.webp">
        <img src="assets/preview/preview-02.webp" alt="NOXSPACE preview 2">
      </a>
    </td>
    <td width="50%">
      <a href="assets/preview/preview-03.webp">
        <img src="assets/preview/preview-03.webp" alt="NOXSPACE preview 3">
      </a>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <a href="assets/preview/preview-04.webp">
        <img src="assets/preview/preview-04.webp" alt="NOXSPACE preview 4">
      </a>
    </td>
    <td width="50%">
      <a href="assets/preview/preview-05.webp">
        <img src="assets/preview/preview-05.webp" alt="NOXSPACE preview 5">
      </a>
    </td>
  </tr>
</table>

> NOXSPACE is my personal Hyprland setup: a black-glass Quickshell dashboard,
> a compact Waybar island, wallpaper-derived accents, and a small set of shell
> helpers.
>
> It is a cleaned snapshot of my current setup, based on
> [Haku Space](https://github.com/hakuimaku/hakuspace). The alternate window
> manager configs, extra Waybar layouts, and the HyprMod override are removed so
> there is only one active desktop stack.

## 🧭 What's inside

| | Component | Details |
| --- | --- | --- |
| 🪟 | **Hyprland** | Lua config, one canonical `config/` tree, workspace rules, animations |
| 🧊 | **Quickshell** | Dashboard, notification center, calendar, media toast, DND |
| 🧩 | **Waybar** | `island` layout, custom modules, optional taskbar |
| 🔔 | **SwayNC** | Controlled notification fallback, not a second default daemon |
| 🎨 | **Theme engine** | Wallpaper accent extraction, generated CSS/Lua/conf state |
| 🐟 | **Fish + Starship** | Aliases, greeting, prompt, helper abbreviations |
| 🐱 | **Kitty** | Transparent terminal with theme-generated colors |
| 🚀 | **Fastfetch** | PNG avatar cache, refreshed on wallpaper changes |
| 📦 | **Apps** | Rofi, Cava, Btop, MPV, GTK, Thunar, and friends |
| 🛠️ | **Scripts** | Screenshots, recording, clipboard, lock, idle, wallpapers, layout |

The live theme state and helper scripts deliberately keep the upstream
`~/.local/state/hakuspace` and `~/hakucfg` paths. That keeps the scripts and the
Quickshell QML compatible with the existing Haku Space helper layer.

## 🚀 Install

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

### 📦 Requirements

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

## ⌨️ Key bindings

| Shortcut | Action |
| --- | --- |
| `SUPER + Return` | 🐱 Kitty |
| `SUPER + Q` | ❌ Close window |
| `SUPER + E` | 📁 Dolphin |
| `SUPER + C` | 💻 VS Code |
| `SUPER + T` | ✈️ Telegram |
| `SUPER + M` | 🎵 Tauon |
| `SUPER + R` / `SUPER + Space` | 🚀 Rofi app launcher |
| `SUPER + F` | 🖥️ Toggle maximized fullscreen |
| `SUPER + SHIFT + F` | ⛶ Toggle fullscreen |
| `SUPER + V` | 📋 Clipboard menu |
| `SUPER + SHIFT + V` | 🧹 Wipe clipboard history |
| `SUPER + P` | 📸 Screenshot |
| `SUPER + SHIFT + P` | 🖼️ Fullscreen screenshot |
| `SUPER + F11` | 🎥 Toggle screen recording |
| `SUPER + TAB` | 🧰 Haku menu |
| `SUPER + W` / `SUPER + Y` | 🖼️ Wallpaper picker |
| `SUPER + L` / `SUPER + K` | 🔒 Lock screen |
| `SUPER + SHIFT + N` | 🌙 Night light |
| `SUPER + N` | 🔔 Toggle notification backend |
| `SUPER + SHIFT + TAB` | 🧊 Toggle Quickshell dashboard |
| `SUPER + X` | 🧩 Cycle tiling layout |
| `SUPER + CTRL + W` | 🧩 Toggle Waybar |
| `SUPER + SHIFT + Caps Lock` | 📌 Toggle taskbar |
| `SUPER + CTRL + Space` | ⏯️ Play / pause media |
| `SUPER + CTRL + Left` | ⏮️ Previous track |
| `SUPER + CTRL + Right` | ⏭️ Next track |
| `SUPER + 1..0` | 🗂️ Switch workspace |
| `SUPER + SHIFT + 1..0` | 📦 Move window to workspace |
| `SUPER + GRAVE` | 🪄 Toggle scratchpad |
| `SUPER + F1` | 🎯 Toggle center-focused gaps |
| `SUPER + U` | 🔍 Toggle cursor zoom |

Media keys (`XF86Audio*` and `XF86MonBrightness*`) are also bound.

## 🔔 Notifications and media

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

## 🎨 Theme pipeline

- ANSI terminal colors stay intact; wallpaper accents are used only for UI
  highlights.
- Dashboard and notification surfaces use blurred black glass with accent
  highlights.
- `BackgroundEffect` is the sole dashboard blur path; the Quickshell window has
  no Hyprland layer blur rule.
- Fastfetch uses `~/.cache/fastfetch_avatar.png`; `avatar_for_wallpaper.sh`
  refreshes it when the wallpaper changes.
- Reboot and shutdown buttons require a second confirming click.

## 📁 Layout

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
assets/preview/         Optimized screenshots for this README
```

## 🧹 Conflict cleanup

This repository intentionally keeps one active stack:

- 🪟 **Hyprland only** — Niri, MangoWM, and Labwc configurations were removed.
- 🧩 **One Waybar layout** — `island` is the single default; alternate layouts
  and their manager entries were removed.
- 🧊 **No HyprMod override** — `hyprland-gui.lua` is not loaded. Its active
  settings and key bindings were folded into the canonical Hyprland files, and
  `layout_manager.sh` now edits `config/layout.lua` directly.
- 🔔 **One notification owner** — the backend state file controls whether
  Quickshell or SwayNC owns the bus; both daemons are not started at once.
- 🎨 **One dashboard blur path** — Quickshell's `BackgroundEffect` handles the
  dashboard; Waybar keeps its own layer blur.

## ⚖️ Credits

The base theme, helper scripts, and Haku Space structure come from
[hakuimaku/hakuspace](https://github.com/hakuimaku/hakuspace), licensed under the
MIT License. NOXSPACE contains personal modifications and a trimmed desktop
stack by [NoxYoel](https://github.com/NoxYoel).

See [LICENSE](LICENSE) for the full license text.
