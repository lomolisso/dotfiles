#!/usr/bin/env bash
# Steam, Proton, and Steam's console session (./gamescope-gbm and ./console-mode build on it).
set -euo pipefail

# Steam and the 32-bit NVIDIA driver are in multilib, which Arch leaves off.
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
  sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
  sudo pacman -Syu --noconfirm
fi
# lib32-nvidia-utils is named so pacman doesn't pick another card's driver for Steam.
sudo pacman -S --needed --noconfirm steam lib32-nvidia-utils ntsync-autoload \
  gamescope mangohud lib32-mangohud ttf-liberation
# lib32-extest is built with Rust, for 32-bit.
rustup target add i686-unknown-linux-gnu --toolchain stable
paru -S --needed extest lib32-extest proton-ge-custom-bin \
  gamescope-session-git gamescope-session-steam-git

# On the desktop, the launcher goes through ./steam-desktop; console mode doesn't.
here="$(cd "$(dirname "$0")" && pwd)"
install -Dm755 -t "$HOME/.local/bin" "$here/steam-desktop" "$here/steam-friends"
mkdir -p "$HOME/.local/share/applications"
sed "s|/usr/bin/steam |$HOME/.local/bin/steam-desktop |" \
  /usr/share/applications/steam.desktop >"$HOME/.local/share/applications/steam.desktop"
