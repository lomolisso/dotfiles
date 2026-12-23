#!/usr/bin/env bash
# This computer's monitor settings: niri's main config includes local.kdl when it
# exists. niri reloads it by itself.
# While it's at 120 Hz, a check after login says when to try 144 Hz again: see ./refresh-rate.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
install -Dm644 "$here/outputs.kdl" "$HOME/.config/niri/local.kdl"
mkdir -p "$HOME/.local/bin"
ln -sf "$here/refresh-rate" "$HOME/.local/bin/refresh-rate"
for unit in refresh-rate.service refresh-rate.timer; do
  install -Dm644 "$here/$unit" "$HOME/.config/systemd/user/$unit"
done
systemctl --user daemon-reload
if grep -q '^    mode ' "$here/outputs.kdl"; then
  systemctl --user enable --now refresh-rate.timer
fi
