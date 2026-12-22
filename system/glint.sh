#!/usr/bin/env bash
# Installs or updates glint (github.com/lomolisso/glint: lights, fans, pumps and
# screens), built from source. Safe to rerun.
#   system/glint.sh                     just glint, to set up a new computer with `sudo glint setup`
#   system/glint.sh <folder> <preset>   also a computer's own setup, from its machines/ folder:
#       config.toml   copied to /etc/glint: devices, fan and pump curves
#       presets/      linked to ~/.config/glint, so edits there land in this repo
#     and shows presets/<preset>.toml. glint brings the last look back on every boot.
set -euo pipefail
src=$HOME/.cache/glint
config=/etc/glint/config.toml

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nSTOP: %s\n' "$*" >&2; exit 1; }

# Check everything before touching the system.
dir='' preset=''
if [[ $# -gt 0 ]]; then
  [[ $# -eq 2 ]] || die "usage: $0 [<folder> <preset>]"
  dir="$(cd "$1" && pwd)" preset=$2
  [[ -f $dir/config.toml ]] || die "no config.toml in $dir"
  [[ -f $dir/presets/$preset.toml ]] || die "no preset '$preset' in $dir/presets"
  old="$HOME/.config/glint"
  [[ -L $old || ! -e $old || ! -e $old.old ]] || die "$old and $old.old both exist; move one away"
fi

say "Building glint"
if [[ -d $src/.git ]]; then
  git -C "$src" pull --ff-only --quiet
else
  git clone --quiet https://github.com/lomolisso/glint.git "$src"
fi
(cd "$src" && cargo build --release --locked)

# A restart would cut off a picture being written to a graphics card (about 12 minutes).
if systemctl is-active --quiet glintd.service; then
  status=$(sudo varlinkctl call --json=short /run/glint/glint.sock dev.glint.Control.GetDevices '{}') ||
    die "glintd runs but doesn't answer: journalctl -u glintd"
  jq -e 'all(.devices[]; .storing == null)' <<<"$status" >/dev/null ||
    die "glint is writing a picture to a device; rerun this when it's done"
fi

say "Installing glint"
updated=false
for program in glint glintd; do
  cmp -s "$src/target/release/$program" "/usr/bin/$program" || updated=true
done
sudo "$src/dist/install.sh" >/dev/null
# Keep the lights until the login sessions have ended (see the file).
sudo install -Dm644 "$(dirname "$0")/glintd/stop-after-sessions.conf" \
  /etc/systemd/system/glintd.service.d/stop-after-sessions.conf
sudo systemctl daemon-reload
# Lights without sudo, from the next login.
[[ " $(id -nG "$USER") " == *" glint "* ]] || sudo usermod -aG glint "$USER"

if [[ -z $dir ]]; then
  if $updated && systemctl is-active --quiet glintd.service; then
    sudo systemctl restart glintd.service
  fi
  [[ -f $config ]] || echo "    Next: sudo glint setup, then sudo systemctl enable --now glintd"
  exit
fi

say "Devices and cooling"
changed=false
if ! cmp -s "$dir/config.toml" "$config"; then
  [[ ! -f $config ]] || sudo cp "$config" "$config.old"
  sudo install -Dm644 "$dir/config.toml" "$config"
  changed=true
fi
sudo systemctl enable --quiet glintd.service
if ! systemctl is-active --quiet glintd.service; then
  sudo systemctl start glintd.service || die "glintd didn't start: journalctl -u glintd"
elif $updated; then
  sudo systemctl restart glintd.service || die "glintd didn't start: journalctl -u glintd (the previous config is $config.old)"
elif $changed; then
  # A mistake changes nothing in the running daemon. Put the file back too, for the next boot.
  sudo glint reload || { sudo cp "$config.old" "$config"; die "glint refused $dir/config.toml"; }
fi

say "Presets"
mkdir -p "$HOME/.config"
if [[ -d $old && ! -L $old ]]; then
  mv "$old" "$old.old"
  echo "    your previous presets are in $old.old"
fi
ln -sfn "$dir/presets" "$old"
sudo glint look apply "$old/$preset.toml"
echo "    $preset is on; for another one: glint look apply ~/.config/glint/<preset>.toml"
