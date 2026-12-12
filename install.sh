#!/usr/bin/env bash
# Installer for my-arch-rice (Tokyo Night Hyprland + Waybar + TUIs)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"

DO_DOTFILES=0
DO_PACKAGES=0
DO_SYSTEM=0

if [[ $# -eq 0 ]]; then
    DO_DOTFILES=1
else
    for arg in "$@"; do
        case "$arg" in
            --dotfiles) DO_DOTFILES=1 ;;
            --packages) DO_PACKAGES=1 ;;
            --system)   DO_SYSTEM=1 ;;
            --all)      DO_DOTFILES=1; DO_PACKAGES=1; DO_SYSTEM=1 ;;
            -h|--help)
                cat <<'USAGE'
Usage: ./install.sh [--dotfiles] [--packages] [--system] [--all]
  --dotfiles  Install ~/.config, ~/.local/bin scripts, ~/Pictures/Wallpapers, and shell dotfiles (default)
  --packages  Install required Arch official & AUR packages (pacman + yay)
  --system    Install /etc drop-ins (TLP, NVIDIA PM, s2idle sleep, quiet console, ZRAM sysctl) & sudoers rules
  --all       Run --packages, --dotfiles, and --system
USAGE
                exit 0
                ;;
            *)
                echo "Unknown option: $arg" >&2
                exit 1
                ;;
        esac
    done
fi

install_packages() {
    echo "==> Installing official Arch packages..."
    sudo pacman -S --needed \
        hyprland hypridle hyprlock hyprpicker hyprpolkitagent hyprsunset xdg-desktop-portal-hyprland \
        waybar mako swayosd fuzzel kitty wl-clipboard cliphist grim slurp satty brightnessctl \
        awww nwg-displays udiskie kdeconnect \
        pipewire wireplumber pipewire-pulse pipewire-alsa pipewire-jack gst-plugin-pipewire \
        easyeffects calf lsp-plugins-lv2 zam-plugins-lv2 pavucontrol \
        mpv swayimg zathura zathura-pdf-mupdf yazi dolphin \
        btop cava fastfetch eza bat fzf zoxide git-delta nano man-db \
        zsh zsh-autosuggestions zsh-syntax-highlighting \
        bluez bluez-utils iwd wireguard-tools openvpn systemd-resolvconf \
        tlp thermald powertop acpi intel-media-driver vulkan-intel \
        nvidia-open-dkms nvidia-utils nvidia-prime nvidia-settings gamemode libva-nvidia-driver \
        ly plymouth kvantum qt6ct papirus-icon-theme ttf-hack-nerd ttf-jetbrains-mono terminus-font \
        noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra python python-gobject

    if command -v yay >/dev/null 2>&1; then
        echo "==> Installing AUR packages via yay..."
        yay -S --needed anyrun waybar-module-pacman-updates-git brave-bin zen-browser-bin wgcf proton-vpn-cli || true
    else
        echo "!! yay not found — install AUR packages manually: anyrun waybar-module-pacman-updates-git brave-bin zen-browser-bin wgcf proton-vpn-cli"
    fi
}

backup_and_copy() {
    local src="$1" dst="$2"
    if [[ -e "$dst" ]]; then
        local rel="${dst#"$HOME"/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$dst" "$BACKUP_DIR/$rel"
    fi
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
}

install_dotfiles() {
    echo "==> Installing configs to ~/.config (backups -> $BACKUP_DIR)..."
    mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/Pictures/Wallpapers" "$HOME/.config/vpn"

    for item in "$REPO_DIR"/config/*; do
        local name
        name="$(basename "$item")"
        if [[ -d "$item" ]]; then
            mkdir -p "$HOME/.config/$name"
            cp -a "$item"/. "$HOME/.config/$name"/
        else
            backup_and_copy "$item" "$HOME/.config/$name"
        fi
    done

    # Replace portable __HOME__ placeholders with actual $HOME
    for tmpl in \
        "$HOME/.config/hypr/hyprlock.conf" \
        "$HOME/.config/qt6ct/qt6ct.conf" \
        "$HOME/.config/yt-dlp/config"; do
        [[ -f "$tmpl" ]] && sed -i "s|__HOME__|$HOME|g" "$tmpl"
    done

    echo "==> Installing home dotfiles (.zshrc, .nanorc, .gitconfig)..."
    for f in .zshrc .nanorc .gitconfig; do
        backup_and_copy "$REPO_DIR/home/$f" "$HOME/$f"
    done

    echo "==> Installing scripts to ~/.local/bin..."
    cp -a "$REPO_DIR"/local/bin/* "$HOME/.local/bin/"
    chmod +x "$HOME/.local/bin/"*

    echo "==> Copying wallpapers to ~/Pictures/Wallpapers..."
    cp -a "$REPO_DIR"/wallpapers/* "$HOME/Pictures/Wallpapers/"

    if command -v bat >/dev/null 2>&1; then
        bat cache --build >/dev/null 2>&1 || true
    fi

    echo "==> NOTE: Install cliamp, bun, and settings-tui binaries into ~/.local/bin if not already present (see README.md)."
}

install_system() {
    echo "==> Installing /etc hardware & sleep configs (requires sudo)..."
    sudo mkdir -p /etc/modprobe.d /etc/sysctl.d /etc/systemd/sleep.conf.d /etc/tlp.d
    sudo cp -a "$REPO_DIR"/system/etc/modprobe.d/nvidia-pm.conf /etc/modprobe.d/
    sudo cp -a "$REPO_DIR"/system/etc/sysctl.d/20-quiet-printk.conf /etc/sysctl.d/
    sudo cp -a "$REPO_DIR"/system/etc/sysctl.d/99-zram.conf /etc/sysctl.d/
    sudo cp -a "$REPO_DIR"/system/etc/systemd/sleep.conf.d/10-s2idle.conf /etc/systemd/sleep.conf.d/
    sudo cp -a "$REPO_DIR"/system/etc/tlp.d/01-precision-battery.conf /etc/tlp.d/
    sudo sysctl --system >/dev/null || true

    echo "==> Optional system setup helpers are in $REPO_DIR/system/scripts/ (review before running on different hardware)."
}

(( DO_PACKAGES )) && install_packages
(( DO_DOTFILES )) && install_dotfiles
(( DO_SYSTEM )) && install_system

if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
fi

echo "==> Done!"
