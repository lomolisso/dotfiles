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

# On the desktop only, not in console mode:
# - extest lets a controller move the pointer, which Steam does through X11 otherwise.
# - -cef-disable-gpu: with web views on the GPU, the overlay in games takes seconds to draw
#   (https://github.com/ValveSoftware/steam-for-linux/issues/13513). Big Picture needs them on
#   the GPU, so leave the setting on in Steam (Settings > Interface) for console mode.
mkdir -p "$HOME/.local/share/applications"
sed 's|/usr/bin/steam |env LD_PRELOAD=/usr/lib/libextest.so:/usr/lib32/libextest.so /usr/bin/steam -cef-disable-gpu |' \
  /usr/share/applications/steam.desktop >"$HOME/.local/share/applications/steam.desktop"
