#!/usr/bin/env bash
# ==============================================================================
# One-Command Hyprland Dotfiles Installer (Arch / CachyOS + GNU Stow + Wallust)
# ==============================================================================
set -euo pipefail

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/Backup/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
INSTALL_PKGS=true
DRY_RUN=false

# Warna output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { printf "${BLUE}[INFO]${NC} %s\n" "$*"; }
ok()    { printf "${GREEN}[ OK ]${NC} %s\n" "$*"; }
warn()  { printf "${YELLOW}[WARN]${NC} %s\n" "$*"; }
err()   { printf "${RED}[ERR ]${NC} %s\n" "$*" >&2; }

usage() {
    cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Install semua konfigurasi Hyprland rice ini dalam satu command.

Options:
  --no-pkgs    Lewati instalasi paket pacman/AUR (hanya symlink config & aset)
  --dry-run    Simulasi saja, tanpa mengubah file atau memasang paket
  -h, --help   Tampilkan bantuan ini

Contoh:
  ./install.sh              # Install paket + backup + stow + wallust + mpd
  ./install.sh --no-pkgs    # Hanya pasang symlink config & wallpaper
  ./install.sh --dry-run    # Cek dulu apa yang akan dilakukan
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-pkgs) INSTALL_PKGS=false; shift ;;
        --dry-run) DRY_RUN=true; shift ;;
        -h|--help) usage; exit 0 ;;
        *) err "Opsi tidak dikenal: $1"; usage; exit 1 ;;
    esac
done

run() {
    if $DRY_RUN; then
        printf "  ${YELLOW}[dry-run]${NC} %s\n" "$*"
    else
        "$@"
    fi
}

# Daftar paket resmi Arch / CachyOS
PACMAN_PKGS=(
    stow
    hyprland hypridle hyprlock hyprpaper hyprsunset
    waybar rofi kitty mako starship
    mpd rmpc mpc
    btop cava fastfetch
    cliphist wl-clipboard grim slurp
    udiskie batsignal brightnessctl playerctl pavucontrol
    fish dolphin yt-dlp
    ttf-jetbrains-mono-nerd adwaita-fonts
)

# Paket yang bisa ada di repo CachyOS atau AUR
EXTRA_PKGS=(wlogout wallust)

# Paket Stow:
# - FOLDED_PKGS: direktori eksklusif milik masing-masing app
# - NOFOLD_PKGS: direktori yang berbagi dengan file runtime/lokal (database, fish_variables, shaders, agy, dll.)
FOLDED_PKGS=(hypr waybar rofi mako kitty wlogout fastfetch rmpc wallust starship)
NOFOLD_PKGS=(btop cava mpd fish scripts cursors)

# ------------------------------------------------------------------------------
# 1. Install Paket (Arch / CachyOS)
# ------------------------------------------------------------------------------
install_packages() {
    if ! command -v pacman >/dev/null 2>&1; then
        warn "pacman tidak ditemukan (bukan Arch-based). Melewati instalasi paket."
        return
    fi

    info "Memasang paket resmi via pacman..."
    local to_pacman=("${PACMAN_PKGS[@]}")
    local to_aur=()

    for pkg in "${EXTRA_PKGS[@]}"; do
        if pacman -Si "$pkg" >/dev/null 2>&1; then
            to_pacman+=("$pkg")
        else
            to_aur+=("$pkg")
        fi
    done

    run sudo pacman -S --needed --noconfirm "${to_pacman[@]}"

    if [[ ${#to_aur[@]} -gt 0 ]]; then
        local aur_helper=""
        if command -v paru >/dev/null 2>&1; then
            aur_helper="paru"
        elif command -v yay >/dev/null 2>&1; then
            aur_helper="yay"
        fi

        if [[ -n "$aur_helper" ]]; then
            info "Memasang paket AUR (${to_aur[*]}) via $aur_helper..."
            run "$aur_helper" -S --needed --noconfirm "${to_aur[@]}"
        else
            warn "AUR helper (paru/yay) tidak ditemukan. Pasang manual: ${to_aur[*]}"
        fi
    fi

    ok "Instalasi paket selesai."
}

# ------------------------------------------------------------------------------
# 2. Sesuaikan path hardcoded jika username bukan 'derilkarf'
# ------------------------------------------------------------------------------
adapt_home_paths() {
    if [[ "$HOME" == "/home/derilkarf" ]]; then
        return
    fi

    info "Menyesuaikan path /home/derilkarf -> $HOME pada config..."
    local files=(
        "waybar/.config/waybar/style.css"
        "rofi/.config/rofi/config.rasi"
        "wlogout/.config/wlogout/style.css"
        "hypr/.config/hypr/conf/keybindings.lua"
        "hypr/.config/hypr/conf/lookandfeel.lua"
        "hypr/.config/hypr/hyprlock.conf"
        "hypr/.config/hypr/hyprpaper.conf"
        "fastfetch/.config/fastfetch/config.jsonc"
        "wallust/.config/wallust/templates/hyprlock.conf"
        "btop/.config/btop/btop.conf"
        "fish/.config/fish/config.fish"
    )

    for rel in "${files[@]}"; do
        local f="$DOTFILES_DIR/$rel"
        if [[ -f "$f" ]]; then
            run sed -i "s|/home/derilkarf|$HOME|g" "$f"
        fi
    done
    ok "Penyesuaian path selesai."
}

# ------------------------------------------------------------------------------
# 3. Siapkan direktori target & runtime
# ------------------------------------------------------------------------------
prepare_dirs() {
    info "Menyiapkan direktori target dan runtime..."
    local dirs=(
        "$HOME/.config"
        "$HOME/.config/btop/themes"
        "$HOME/.config/cava/themes"
        "$HOME/.config/mpd/playlists"
        "$HOME/.config/fish"
        "$HOME/.local/bin"
        "$HOME/.local/share/icons"
        "$HOME/.local/share/color-schemes"
        "$HOME/.local/state/mpd"
        "$HOME/.cache/wallust"
        "$HOME/.cache/mpd"
        "$HOME/Pictures/Wallpaper"
        "$HOME/Pictures/Profile_Picture"
        "$HOME/Pictures/Screenshots"
        "$HOME/Music"
    )
    for d in "${dirs[@]}"; do
        run mkdir -p "$d"
    done
    ok "Direktori target siap."
}

# ------------------------------------------------------------------------------
# 4. Backup config lama yang bentrok sebelum Stow
# ------------------------------------------------------------------------------
backup_if_conflict() {
    local target="$1"
    # Jika target sudah merupakan symlink yang mengarah ke dalam DOTFILES_DIR, biarkan
    if [[ -L "$target" ]]; then
        local resolved
        resolved="$(readlink -f "$target" 2>/dev/null || true)"
        if [[ "$resolved" == "$DOTFILES_DIR"* ]]; then
            return 0
        fi
    fi

    if [[ -e "$target" || -L "$target" ]]; then
        local rel="${target#"$HOME/"}"
        warn "Backup config lama: $target -> $BACKUP_DIR/$rel"
        run mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        run mv "$target" "$BACKUP_DIR/$rel"
    fi
}

backup_conflicts() {
    info "Memeriksa potensi bentrok dengan config lama..."
    local targets=(
        "$HOME/.config/hypr"
        "$HOME/.config/waybar"
        "$HOME/.config/rofi"
        "$HOME/.config/mako"
        "$HOME/.config/kitty"
        "$HOME/.config/wlogout"
        "$HOME/.config/fastfetch"
        "$HOME/.config/rmpc"
        "$HOME/.config/wallust"
        "$HOME/.config/starship.toml"
        "$HOME/.config/btop/btop.conf"
        "$HOME/.config/cava/config"
        "$HOME/.config/cava/themes/wallust"
        "$HOME/.config/mpd/mpd.conf"
        "$HOME/.config/fish/config.fish"
        "$HOME/.local/bin/theme.sh"
        "$HOME/.local/bin/clip-menu.sh"
        "$HOME/.local/bin/ytm"
    )

    for t in "${targets[@]}"; do
        backup_if_conflict "$t"
    done

    # Backup cursor chisa hanya jika berbentuk direktori nyata berisi non-symlink
    if [[ -e "$HOME/.local/share/icons/chisa/manifest.hl" && ! -L "$HOME/.local/share/icons/chisa/manifest.hl" ]]; then
        backup_if_conflict "$HOME/.local/share/icons/chisa"
    fi
}

# ------------------------------------------------------------------------------
# 5. Pasang Symlink dengan GNU Stow
# ------------------------------------------------------------------------------
stow_configs() {
    if ! command -v stow >/dev/null 2>&1; then
        err "GNU Stow belum terpasang! Jalankan tanpa --no-pkgs atau pasang stow dulu."
        exit 1
    fi

    info "Memasang symlink paket utama via GNU Stow..."
    run stow -d "$DOTFILES_DIR" -t "$HOME" --restow "${FOLDED_PKGS[@]}"

    info "Memasang symlink paket berbagi direktori (--no-folding)..."
    run stow -d "$DOTFILES_DIR" -t "$HOME" --no-folding --restow "${NOFOLD_PKGS[@]}"

    # Pastikan semua script executable
    run chmod +x \
        "$DOTFILES_DIR/scripts/.local/bin/theme.sh" \
        "$DOTFILES_DIR/scripts/.local/bin/clip-menu.sh" \
        "$DOTFILES_DIR/scripts/.local/bin/ytm" \
        "$DOTFILES_DIR/waybar/.config/waybar/scripts/devices.sh"

    ok "Semua symlink dotfiles berhasil dipasang."
}

# ------------------------------------------------------------------------------
# 6. Salin Wallpaper & Profile Picture default
# ------------------------------------------------------------------------------
install_assets() {
    info "Menyalin wallpaper & foto profil default ke ~/Pictures..."
    if [[ -d "$DOTFILES_DIR/wall/wallpaper" ]]; then
        for f in "$DOTFILES_DIR/wall/wallpaper"/*; do
            [[ -f "$f" ]] || continue
            local dest="$HOME/Pictures/Wallpaper/$(basename "$f")"
            [[ -e "$dest" ]] || run cp -a "$f" "$dest"
        done
    fi

    if [[ -d "$DOTFILES_DIR/wall/pfp" ]]; then
        for f in "$DOTFILES_DIR/wall/pfp"/*; do
            [[ -f "$f" ]] || continue
            local dest="$HOME/Pictures/Profile_Picture/$(basename "$f")"
            [[ -e "$dest" ]] || run cp -a "$f" "$dest"
        done
    fi
    ok "Aset wallpaper & foto profil siap."
}

# ------------------------------------------------------------------------------
# 7. Generate Cache Warna Wallust & Aktifkan MPD
# ------------------------------------------------------------------------------
post_setup() {
    local default_wall="$HOME/Pictures/Wallpaper/vocaloid-teto-red.jpeg"
    if command -v wallust >/dev/null 2>&1 && [[ -f "$default_wall" ]]; then
        if [[ ! -f "$HOME/.cache/wallust/colors-waybar.css" ]]; then
            info "Men-generate cache warna Wallust awal dari wallpaper default..."
            run wallust run -s "$default_wall" || warn "Wallust gagal dijalankan; jalankan manual: theme.sh $default_wall"
            [[ -f "$HOME/.cache/wallust/cava.theme" ]] && run cp "$HOME/.cache/wallust/cava.theme" "$HOME/.config/cava/themes/wallust"
            ok "Cache warna Wallust dibuat."
        else
            ok "Cache warna Wallust sudah tersedia, dilewati."
        fi
    else
        warn "wallust belum terpasang atau wallpaper default tidak ditemukan. Jalankan 'theme.sh <wallpaper>' setelah instalasi."
    fi

    if command -v systemctl >/dev/null 2>&1 && command -v mpd >/dev/null 2>&1; then
        info "Mengaktifkan service user MPD..."
        run systemctl --user enable --now mpd.service 2>/dev/null || warn "Gagal enable mpd.service otomatis (aktifkan manual setelah login: systemctl --user enable --now mpd)"
    fi
}

# ------------------------------------------------------------------------------
# Main
# ------------------------------------------------------------------------------
main() {
    info "Memulai instalasi Hyprland Dotfiles dari: $DOTFILES_DIR"
    $DRY_RUN && warn "Mode DRY-RUN aktif: tidak ada perubahan yang akan ditulis."

    $INSTALL_PKGS && install_packages
    adapt_home_paths
    prepare_dirs
    backup_conflicts
    stow_configs
    install_assets
    post_setup

    echo ""
    ok "Instalasi selesai!"
    cat <<'EOF'

Langkah opsional (di luar folder ~, butuh sudo):
  - Cursor chisa untuk aplikasi root / Display Manager:
      sudo cp -r ~/.local/share/icons/chisa /usr/share/icons/
  - Avatar sistem (~/.face / AccountsService):
      sudo cp ~/Pictures/Profile_Picture/pp7.jpg /var/lib/AccountsService/icons/$USER
  - Wallpaper Display Manager (Plasma Login):
      Edit /etc/plasmalogin.conf (lihat README.md)

Ganti tema dinamis kapan saja:
  theme.sh ~/Pictures/Wallpaper/<file-gambar>
EOF
}

main
