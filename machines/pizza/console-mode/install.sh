#!/usr/bin/env bash
# Console mode like the Steam Deck's: "Console mode" in the power menu, "Switch to Desktop" back,
# one login for both. See ./desktop-session. Works after a reboot: greetd reads its config at start.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
sudo install -Dm755 "$here/desktop-session" /usr/local/bin/desktop-session
sudo install -Dm644 "$here/niri.desktop" /usr/local/share/desktop-session/niri.desktop
sudo install -Dm644 "$here/greetd.toml" /etc/greetd/config.toml
install -Dm755 "$here/console-mode" "$HOME/.local/bin/console-mode"
install -Dm644 "$here/powermenu-console" "$HOME/.config/powermenu.d/console"
