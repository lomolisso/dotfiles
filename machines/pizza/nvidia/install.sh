#!/usr/bin/env bash
# NVIDIA driver, hardware video decoding, and the niri wiki's profile that keeps
# niri from holding excess VRAM. Also keeps nouveau's firmware out of the kernel
# image (no-kms.conf), which made it 157 MB and slowed every boot. Takes effect after a reboot.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
sudo pacman -S --needed --noconfirm nvidia-open libva-nvidia-driver
sudo install -Dm644 "$here/50-limit-free-buffer-pool-in-wayland-compositors.json" \
  /etc/nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json

if ! cmp -s "$here/no-kms.conf" /etc/mkinitcpio.conf.d/pizza-no-kms.conf; then
  sudo install -Dm644 "$here/no-kms.conf" /etc/mkinitcpio.conf.d/pizza-no-kms.conf
  sudo mkinitcpio -p linux
fi
