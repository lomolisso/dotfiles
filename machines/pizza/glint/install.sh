#!/usr/bin/env bash
# Lights, fans, pump and screens, with glint (~/dotfiles/system/glint.sh does the work).
#  - config.toml: which devices glint uses, and the fan and pump curves.
#  - presets/: the LED looks and their GIFs, reachable as ~/.config/glint. cswm is the default.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
"$here/../../../system/glint.sh" "$here" cswm
