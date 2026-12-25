#!/usr/bin/env bash
# 144 Hz without NVIDIA's flickering blocks: a patched niri for the desktop, and a daily check
# that says when to rebuild it or go back to Arch's. See ./niri-patched. Used from the next login.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
dir=$HOME/.local/opt/niri-nvidia
units=$HOME/.config/systemd/user
install -Dm755 "$here/niri-patched" "$HOME/.local/bin/niri-patched"
install -Dm644 -t "$dir" "$here/smithay.patch" "$here/niri.patch"
[[ -x $dir/niri ]] || "$HOME/.local/bin/niri-patched" update
install -Dm644 -t "$units" "$here/niri-patched.service" "$here/niri-patched.timer"
install -Dm644 "$here/niri-patched.conf" "$units/niri.service.d/niri-patched.conf"
systemctl --user daemon-reload
systemctl --user enable --now niri-patched.timer
