#!/usr/bin/env bash
# GNOME's interface settings, which GTK apps and the file picker portal read:
# dark mode, the adw-gtk3 theme for GTK 3 apps (libadwaita apps ignore it) and the
# rice's font. The shin colors are in ~/.config/gtk-{3,4}.0/gtk.css. Apps pick
# these up when they start; restart xdg-desktop-portal-gnome for the file picker.
set -euo pipefail
command -v gsettings >/dev/null || exit 0
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
gsettings set org.gnome.desktop.interface font-name "JetBrainsMono Nerd Font 10"
gsettings set org.gnome.desktop.interface document-font-name "JetBrainsMono Nerd Font 10"
gsettings set org.gnome.desktop.interface monospace-font-name "JetBrainsMono Nerd Font 10"
