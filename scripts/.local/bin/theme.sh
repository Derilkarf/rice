#!/usr/bin/env bash
# Script sinkronisasi tema dinamis (Wallust) untuk seluruh rice Hyprland

set -euo pipefail

usage() {
    cat <<'EOF'
Usage:
  theme.sh <path-to-wallpaper> [wallust-run-options...]
  theme.sh --theme <nama-tema>
  theme.sh --list-themes

Contoh:
  theme.sh ~/Pictures/Wallpaper/scenery-field-purple.jpg
  theme.sh ~/Pictures/Wallpaper/anime-desk-purple.jpeg -p softdark16
  theme.sh --theme Everforest-Dark-Medium
  theme.sh --list-themes
EOF
}

[[ $# -ge 1 ]] || { usage >&2; exit 1; }

case "$1" in
    -h|--help)
        usage
        exit 0
        ;;
    --list-themes)
        wallust theme list
        exit 0
        ;;
    --theme)
        [[ -n "${2:-}" ]] || { echo "Error: sebutkan nama tema setelah --theme" >&2; exit 1; }
        wallust theme -s "$2"
        img=""
        ;;
    *)
        [[ -f "$1" ]] || { echo "Error: file wallpaper tidak ditemukan: $1" >&2; exit 1; }
        img="$(realpath "$1")"
        shift
        wallust run -s "$@" "$img"
        ;;
esac

# 1. Update wallpaper Hyprpaper (jika mode gambar)
if [[ -n "$img" ]]; then
    sed -i "s|^\s*path = .*|    path = $img|" ~/.config/hypr/hyprpaper.conf
    if pgrep -x hyprpaper >/dev/null; then
        hyprctl hyprpaper wallpaper ",$img" >/dev/null 2>&1 || { pkill hyprpaper; setsid -f hyprpaper >/dev/null 2>&1; }
    else
        setsid -f hyprpaper >/dev/null 2>&1
    fi
fi

# 2. Salin template ke target yang ter-symlink Stow (cp mengikuti symlink, tidak memutusnya)
[[ -f ~/.cache/wallust/mako.config ]]   && cp ~/.cache/wallust/mako.config ~/.config/mako/config
[[ -f ~/.cache/wallust/hyprlock.conf ]] && cp ~/.cache/wallust/hyprlock.conf ~/.config/hypr/hyprlock.conf
if [[ -f ~/.cache/wallust/cava.theme ]]; then
    mkdir -p ~/.config/cava/themes
    cp ~/.cache/wallust/cava.theme ~/.config/cava/themes/wallust
fi

# 3. Hot-reload semua komponen tanpa restart berat
hyprctl reload >/dev/null 2>&1 || true
if pgrep -x waybar >/dev/null; then
    pkill -SIGUSR2 waybar 2>/dev/null || true
else
    setsid -f waybar >/dev/null 2>&1
fi
pkill -USR1 kitty 2>/dev/null || true
pkill -USR2 cava  2>/dev/null || true
makoctl reload 2>/dev/null || true

echo "Tema Wallust berhasil diterapkan ke seluruh komponen!"
