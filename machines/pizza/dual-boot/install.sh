#!/usr/bin/env bash
# Dual boot with Windows. Safe to rerun; run it again after editing the GRUB menu
# or theme.
#  - Unified kernel image: mkinitcpio builds /boot/EFI/Linux/arch-linux.efi (the
#    kernel, initramfs, microcode and ./cmdline in one file) on every kernel
#    update, instead of /boot/initramfs-linux.img. GRUB chainloads it.
#  - GRUB: installs GRUB on the EFI partition (/boot) and its firmware boot entry
#    (every run, so the boot code matches the grub package). Always copies the
#    menu (grub.cfg) and the VA-11 HALL-A theme (themes/valhalla) to /boot/grub.
#  - Secure Boot: GRUB is built with every module the menu uses (under Secure Boot it
#    can't load unsigned ones) and without shim. Once sbctl has keys
#    (sudo sbctl create-keys && sudo sbctl enroll-keys -m), GRUB and the kernel image
#    are signed with them; sbctl's hooks re-sign both on later updates.
#  - reboot-to-windows: one-shot boot into Windows from waybar's power menu,
#    allowed without a password.
#  - bt-windows-keys: at boot, imports Bluetooth keys that changed in Windows.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
CFG="$here/grub.cfg"
THEME="$here/themes/valhalla"

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nSTOP: %s\n' "$*" >&2; exit 1; }

say "Installing packages"
sudo pacman -S --needed --noconfirm grub efibootmgr hivex sbctl

grub-script-check "$CFG" || die "$CFG has a syntax error"

# grub.cfg finds Arch and Windows by partition UUID. Check they exist before
# copying, so a stale menu never reaches /boot.
say "Checking the partitions grub.cfg points at"
for uuid in $(grep -oP -- '--fs-uuid --set=root \K\S+' "$CFG" | sort -u); do
  dev=$(lsblk -rno PATH,UUID | awk -v u="$uuid" '$2 == u { print $1 }')
  [[ -n $dev ]] || die "no partition with UUID $uuid; update it in $CFG (lsblk -f lists them)"
  echo "    $uuid -> $dev"
done

say "Building Arch's unified kernel image"
UKI=/boot/EFI/Linux/arch-linux.efi
PRESET=/etc/mkinitcpio.d/linux.preset
rebuild=false
if ! cmp -s "$here/cmdline" /etc/kernel/cmdline; then
  sudo install -Dm644 "$here/cmdline" /etc/kernel/cmdline
  rebuild=true
fi
if ! grep -qx "default_uki=\"$UKI\"" "$PRESET"; then
  sudo sed -i -E "s|^#?default_uki=.*|default_uki=\"$UKI\"|; s|^default_image=|#default_image=|" "$PRESET"
  rebuild=true
fi
[[ -f $UKI ]] || rebuild=true
if $rebuild; then
  sudo install -d "$(dirname "$UKI")"
  sudo mkinitcpio -p linux
fi
[[ -f $UKI ]] || die "Arch's kernel image $UKI is missing"
echo "    $UKI ($(cat /etc/kernel/cmdline))"

say "Installing GRUB to /boot and adding its firmware boot entry (first in boot order)"
# Built in: everything grub.cfg and the theme use, plus tpm (measured boot).
GRUB_MODULES="all_video chain configfile echo efifwsetup fat font gfxmenu gfxterm
  gfxterm_background loadenv normal part_gpt png search search_fs_uuid test tpm"
# shellcheck disable=SC2086
sudo grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB \
  --disable-shim-lock --modules="$(echo $GRUB_MODULES)"

if [[ $(sudo sbctl status --json | jq -r .installed) == true ]]; then
  say "Signing GRUB and the kernel image for Secure Boot"
  sudo sbctl sign -s /boot/EFI/GRUB/grubx64.efi
  sudo sbctl sign -s "$UKI"
  sudo sbctl verify
else
  echo "    sbctl has no keys yet: GRUB and the kernel image stay unsigned (fine with Secure Boot off)"
fi
# The firmware's fallback loader (its "UEFI OS" entry) is a copy of GRUB, signed or not like it.
sudo install -D /boot/EFI/GRUB/grubx64.efi /boot/EFI/BOOT/BOOTX64.EFI

say "Copying the GRUB menu and theme to /boot/grub"
sudo install -Dm644 "$CFG" /boot/grub/grub.cfg
sudo rm -rf /boot/grub/themes/valhalla
sudo install -d /boot/grub/themes/valhalla
sudo install -m644 "$THEME"/* /boot/grub/themes/valhalla/
[[ -f /boot/grub/grubenv ]] || sudo grub-editenv /boot/grub/grubenv create
cmp -s "$CFG" /boot/grub/grub.cfg || die "/boot/grub/grub.cfg doesn't match $CFG"

say "Installing reboot-to-windows"
sudo install -o root -g root -m755 "$here/reboot-to-windows" /usr/local/bin/reboot-to-windows
rule=$(mktemp)
printf '%s ALL=(root) NOPASSWD: /usr/local/bin/reboot-to-windows\n' "$USER" > "$rule"
sudo visudo -cqf "$rule"
sudo install -o root -g root -m440 "$rule" /etc/sudoers.d/reboot-to-windows
rm -f "$rule"
install -Dm644 "$here/powermenu-windows" "$HOME/.config/powermenu.d/windows"

say "Installing bt-windows-keys"
sudo install -o root -g root -m755 "$here/bt-windows-keys" /usr/local/bin/bt-windows-keys
sudo install -o root -g root -m644 "$here/bt-windows-keys.service" /etc/systemd/system/bt-windows-keys.service
sudo systemctl daemon-reload
sudo systemctl enable bt-windows-keys.service
# The first run records Windows' current keys, so only later changes get imported.
sudo /usr/local/bin/bt-windows-keys || echo "    bt-windows-keys couldn't read Windows; it tries again each boot"

say "Done"
