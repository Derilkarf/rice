<div align="center">

# Hyprland Rice — Dotfiles

**CachyOS** · **Hyprland (Lua)** · **Wallust Dynamic Theming** · **GNU Stow**

Personal Hyprland desktop configuration built for performance, clean glassmorphism aesthetics, and one-command reinstalls.

![Desktop](assets/desktop.png)

**[▶ Watch Showcase Video (`showcase.mp4`)](assets/showcase.mp4)**

<!-- Tips: Untuk video player inline langsung di GitHub, drag assets/showcase.mp4 ke editor README di github.com lalu ganti baris link di atas dengan URL https://github.com/user-attachments/assets/... yang muncul -->

</div>

---

## Screenshots

| Terminal (`kitty`) | App Launcher (`rofi`) | Power Menu (`wlogout`) |
| :---: | :---: | :---: |
| ![Kitty Terminal](assets/kitty.png) | ![Rofi Launcher](assets/rofi.png) | ![Wlogout Power Menu](assets/wlogout.png) |

---

## Quick Install (One Command)

```bash
git clone https://github.com/Derilkarf/rice.git ~/dotfiles && ~/dotfiles/install.sh
```

`install.sh` automatically handles everything:
1. Installs required official (`pacman`) and AUR (`paru`/`yay`) packages & fonts.
2. Adapts hardcoded home paths automatically if installed under a different username.
3. Creates required runtime directories (`mpd`, `wallust`, `cava`, `fish`, `Pictures`).
4. Backs up any conflicting configs to `~/Backup/dotfiles-backup-<timestamp>/`.
5. Symlinks all configs cleanly via **GNU Stow** (`--no-folding` for shared runtime directories).
6. Copies the default wallpaper & profile picture to `~/Pictures/`.
7. Generates the initial Wallust palette (`~/.cache/wallust/`) and enables `mpd.service`.

### Installer Flags

```bash
./install.sh --no-pkgs   # Skip pacman/AUR install (symlink configs & copy assets only)
./install.sh --dry-run   # Preview all actions without changing anything
./install.sh --help      # Show usage help
```

<details>
<summary><b>Manual Install with GNU Stow</b></summary>

```bash
cd ~/dotfiles
stow -t ~ hypr waybar rofi mako kitty wlogout fastfetch rmpc wallust starship
stow -t ~ --no-folding btop cava mpd fish scripts cursors
```

</details>

---

## Dynamic Theming (`wallust` + `theme.sh`)

Switch wallpaper and live-sync colors across Hyprland, Hyprlock, Waybar, Rofi, Mako, Kitty, Btop, and Cava in one command:

```bash
theme.sh ~/Pictures/Wallpaper/vocaloid-teto-red.jpeg
theme.sh --theme Everforest-Dark-Medium
theme.sh --list-themes
```

---

## What's Inside

| Folder / File | Target Path | Description |
| :--- | :--- | :--- |
| `hypr` | `~/.config/hypr/` | Hyprland (native Lua `conf/*.lua`), Hypridle, Hyprlock, Hyprpaper, Hyprsunset |
| `waybar` | `~/.config/waybar/` | Glassmorphism status bar + pure-bash external USB devices monitor |
| `rofi` | `~/.config/rofi/` | Wayland app launcher with fuzzy `fzf` sorting & Wallust glass theme |
| `mako` | `~/.config/mako/` | Lightweight D-Bus on-demand notifications |
| `kitty` | `~/.config/kitty/` | Native Wayland terminal with Wallust colors & split layouts |
| `wlogout` | `~/.config/wlogout/` | Wayland logout / power menu |
| `wallust` | `~/.config/wallust/` | Dynamic color engine + 9 templates (Hyprland, Waybar, Rofi, Mako, Kitty, Hyprlock, Btop, Cava, KDE) |
| `fastfetch` | `~/.config/fastfetch/` | System info fetch using Kitty graphics protocol |
| `btop` | `~/.config/btop/btop.conf` | System monitor tuned for AMD iGPU & Btrfs, synced with Wallust |
| `cava` | `~/.config/cava/` | Audio visualizer with synced Wallust theme |
| `mpd` | `~/.config/mpd/mpd.conf` | Music Player Daemon (PipeWire backend, low-RAM cache) |
| `rmpc` | `~/.config/rmpc/` | MPD TUI client with Kitty album art & Cava visualizer |
| `starship` | `~/.config/starship.toml` | Cross-shell prompt |
| `fish` | `~/.config/fish/config.fish` | Fish shell setup (`starship` init + `~/.local/bin` PATH) |
| `scripts` | `~/.local/bin/` | Helper scripts: `theme.sh`, `clip-menu.sh`, `ytm` |
| `cursors` | `~/.local/share/icons/chisa/` | Custom `chisa` Hyprcursor theme |
| `wall` | `~/Pictures/{Wallpaper,Profile_Picture}/` | Default wallpaper (`vocaloid-teto-red.jpeg`) & avatar (`pp7.jpg`) |
| `install.sh` | — | Automated one-command installer |

---

<details>
<summary><b>Special Locations & System-Level Notes</b></summary>

Some files live outside `~/.config` or require root (`sudo`) and are intentionally not stowed into `/etc` or `/usr`:

- **Inside `$HOME` (handled automatically by `install.sh`):**
  - `~/.local/bin/` — executable scripts (`theme.sh`, `clip-menu.sh`, `ytm`).
  - `~/.local/share/icons/chisa/` — `chisa` Hyprcursor theme.
  - `~/Pictures/Wallpaper/` & `~/Pictures/Profile_Picture/` — active wallpaper & avatar used by Hyprpaper, Hyprlock, and Fastfetch.
  - `~/.cache/wallust/` — auto-generated color palette cache (not tracked in Git).
  - Runtime files intentionally excluded from Git: `~/.config/mpd/{database,log,playlists}`, `~/.config/fish/fish_variables`, `~/.config/cava/shaders`.
- **Outside `$HOME` (optional, manual with `sudo`):**
  - `/usr/share/wlogout/icons/` & `/usr/share/hypr/stubs/` — provided automatically by the `wlogout` and `hyprland` packages.
  - `/usr/share/icons/chisa/` — copy from `~/.local/share/icons/chisa` for root apps or display manager cursor consistency.
  - `/var/lib/AccountsService/icons/$USER` — copy `pp7.jpg` here to match the login screen avatar.
  - `/etc/plasmalogin.conf`, `/etc/default/grub`, `/etc/plymouth/plymouthd.conf` — system-level login & boot themes.

</details>

---

## System Specs & Environment

- **OS:** CachyOS (Arch-based Linux)
- **Stack:** Hyprland `0.57.2` (native Lua), Waybar `0.16.0`, Rofi `2.1.2`, Kitty `0.51.1`, Wallust `3.5.2`
- **Fonts:** `ttf-jetbrains-mono-nerd`, `adwaita-fonts` (Inter)
