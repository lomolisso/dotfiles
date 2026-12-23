#!/usr/bin/env bash
# 4K for the Steam console session: a patched gamescope just for it, and a daily check that says
# when to update the patched version or go back to Arch's. See ./gamescope-gbm.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
install -Dm755 "$here/gamescope-gbm" "$HOME/.local/bin/gamescope-gbm"
install -Dm644 "$here/session" "$HOME/.config/gamescope-session-plus/sessions.d/steam"
for unit in gamescope-gbm.service gamescope-gbm.timer; do
  install -Dm644 "$here/$unit" "$HOME/.config/systemd/user/$unit"
done
systemctl --user daemon-reload
systemctl --user enable --now gamescope-gbm.timer
[[ -x $HOME/.local/opt/gamescope-gbm/gamescope ]] || "$HOME/.local/bin/gamescope-gbm" update
