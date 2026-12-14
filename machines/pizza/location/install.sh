#!/usr/bin/env bash
# Where this computer is: the system timezone, and the waybar weather location in
# ~/.config/waybar/weather.conf (the main weather script reads it when it exists).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"

tz=America/Santiago
if [[ $(timedatectl show -p Timezone --value) != "$tz" ]]; then
  sudo timedatectl set-timezone "$tz"
fi

install -Dm644 "$here/weather.conf" "$HOME/.config/waybar/weather.conf"
