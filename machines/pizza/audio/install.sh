#!/usr/bin/env bash
# Leaves the unused Intel HD Audio controller without a driver (see no-pch-audio.conf), so the
# monitor's audio through the RTX 4090 keeps working. Takes effect at the next boot.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
conf=/etc/modprobe.d/pizza-no-pch-audio.conf

if ! cmp -s "$here/no-pch-audio.conf" "$conf"; then
  sudo install -Dm644 "$here/no-pch-audio.conf" "$conf"
  echo "    installed $conf (takes effect at the next boot)"
else
  echo "    $conf is up to date"
fi
