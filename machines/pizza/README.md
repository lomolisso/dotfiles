# pizza

This computer's machine-specific setup, kept out of the main dotfiles: an MSI
MS-7D91 desktop (Intel i9-13900K, NVIDIA RTX 4090, Samsung Odyssey G70B 4K monitor)
in Santiago, dual-booting Windows. Built from `machines/legion`; the differences are
listed below.

```sh
~/dotfiles/machines/pizza/install.sh                # every category
~/dotfiles/machines/pizza/install.sh nvidia display # some of them
```

| Category | What it sets up |
|---|---|
| `cpu` | `intel-ucode` |
| `nvidia` | `nvidia-open`, `libva-nvidia-driver`, niri's VRAM profile, no `kms` hook in the boot image |
| `audio` | keeps the unused Intel HD Audio controller driverless, so the monitor's audio (RTX 4090 HDMI/DP) isn't cut off since BIOS H.J0 |
| `display` | 4K at 120 Hz, in `~/.config/niri/local.kdl` |
| `niri-patched` | 144 Hz: a niri with [a patch](https://github.com/Smithay/smithay/pull/2151) for an NVIDIA bug, and a daily check that notifies when to rebuild it or go back to Arch's |
| `location` | timezone `America/Santiago`, waybar weather for Santiago, Chile in `~/.config/waybar/weather.conf` |
| `dual-boot` | unified kernel image, GRUB menu and theme, Secure Boot signing (sbctl), `reboot-to-windows`, `bt-windows-keys`, the power menu's Windows entry |
| `glint` | LEDs, fans, pump, cooler screen and GPU screen with [glint](https://github.com/lomolisso/glint): `config.toml` and `presets/` |
| `gaming` | Steam, Proton-GE, gamescope, the Steam console session, and a Steam launcher for the desktop: its normal window, never Big Picture, a tidy friends list, and a fast in-game overlay |
| `gamescope-gbm` | 4K for the Steam console session: a [patched](https://github.com/theupriser/steamify-gamescope-nvidia) gamescope only it uses, and a daily check that notifies when to update it or go back to Arch's |
| `console-mode` | "Console mode" in the power menu switches to Steam's console session and back without logging in again; its own greetd config, with only niri at login |

Packages here come straight from pacman, so regular system updates keep them
current. See the main README's warning about `metapac clean`.

## Differences from legion

- **Unified kernel image.** legion's came with its install; here `dual-boot/install.sh`
  sets it up: `dual-boot/cmdline` goes to `/etc/kernel/cmdline`, and
  `/etc/mkinitcpio.d/linux.preset` builds `/boot/EFI/Linux/arch-linux.efi` instead of
  `/boot/initramfs-linux.img`. To change the kernel command line, edit `cmdline` and rerun.
- **GRUB is reinstalled on every run**, so its boot code always matches the grub package. It's
  built with its modules inside and without shim, so it can run under Secure Boot, and the
  menu waits 5 s instead of 20.
- **Secure Boot** (anti-cheat games in Windows need it) uses our own keys plus Microsoft's:
  `sudo sbctl create-keys && sudo sbctl enroll-keys -m` once, with the firmware in Setup
  Mode, then `install.sh dual-boot` signs GRUB and the kernel image. sbctl's hooks keep them
  signed on updates. `-m` matters: Windows and the 4090's firmware are signed by Microsoft.
- **No `kms` hook** (`nvidia/no-kms.conf`): it packed nouveau and ~115 MB of firmware for
  every NVIDIA generation into the kernel image, though nouveau is blacklisted. The image
  went from 157 MB to ~32 MB.
- **144 Hz needs a patched niri.** Above what one of the 4090's display units can drive, the
  driver uses two and says a frame is done when only one is, so see-through blocks flicker in
  Steam's window. The patched niri keeps each buffer for one more frame. If it doesn't start,
  the next login uses Arch's niri at 120 Hz. `niri-patched` lists its commands.
- **bt-windows-keys finds Windows by PARTUUID** (`nvme0n1p3`), since the partition has no
  `Windows` label.

## LEDs

`glint` starts at boot with the last preset shown; the installer picks `cswm`. From the login
after the install, no sudo needed:

```sh
glint look apply ~/.config/glint/shin.toml
```

- **Presets:** `cswm` (red to blue, after Chainsaw Man) and `shin` (red to pink).
  `~/.config/glint` links to `glint/presets`, so edits there show up in this repo.
- **Mouse profile for movement shooters:** `mouse-movement.toml` is not a look but settings the
  mouse stores as its profile 2. Its first lines hold the command.
- **Keyboard:** the GMMK PRO runs [Vial](https://get.vial.today) firmware since December 2026, because
  the original can't show moving gradients. Change its keys in the Vial app, but set `enabled = false`
  for it in `/etc/glint/config.toml` and run `sudo glint reload` first: both can't use it at once.
- **Fan and pump curves** are in `glint/config.toml`. After a change, rerun `install.sh glint`.
- **The GPU screen's animation** lives in the card, so it survives a reinstall, but presets
  can't switch it. Each preset has its GIF next to it, and the command that writes it to the
  card (about 12 minutes, and it wears the card's memory) at its top.

## Disk

One 2 TB NVMe disk shared with Windows, laid out in December 2026:

| Partition | Size | ID | |
|---|---|---|---|
| `nvme0n1p1` | 100 MiB | `CC3E-EBDA` | Windows EFI partition (Windows Boot Manager) |
| `nvme0n1p2` | 16 MiB | | Microsoft reserved |
| `nvme0n1p3` | 500 GiB | PARTUUID `86038c9d-…` | Windows C:, read by bt-windows-keys. Windows RE lives inside it, no recovery partition |
| `nvme0n1p4` | 1 GiB | `DB6E-209D` | Linux EFI partition, mounted at `/boot` (GRUB, Arch's UKI) |
| `nvme0n1p5` | 64 GiB | `79FC77C7167E317E` | Shared NTFS, `~/Shared` in Arch and a drive in Windows |
| `nvme0n1p6` | rest, ~1.27 TiB | `a9121da8-…` | Arch root, in `dual-boot/cmdline` |

The shared partition is mounted by a line in `/etc/fstab` (not managed here):

```
UUID=79FC77C7167E317E  /home/lomolisso/Shared  ntfs3  rw,noatime,uid=1000,gid=1000,dmask=022,fmask=133,windows_names,nofail,x-systemd.device-timeout=5s  0 0
```

`nofail`: if Windows left it dirty, Arch still boots and `~/Shared` stays empty until Windows
checks it. Keep Fast Startup off in Windows (`powercfg /h off`).

`grub.cfg` boots Arch and Windows by partition UUID; on a new disk layout, update
them (`lsblk -f`). The installer stops with a message if they don't match.

## Bluetooth with Windows

A device keeps one key per computer, and both OSes share this computer's Bluetooth
address, so pairing in one OS breaks the other. Windows owns the key:

- **Pair in Windows only.** `bt-windows-keys.service` copies a changed key into BlueZ
  on the next Arch boot, before bluetoothd starts. Windows is only ever read.
- **If a device stops connecting in either OS,** re-pair it in Windows, then boot Arch.
- **Don't remove a device in Arch.** The import updates an existing entry and can't
  create one; if it's gone, pair in Arch, then re-pair in Windows.
- **Keep Fast Startup off in Windows,** or leave Windows with Restart. While the
  registry on disk may be out of date, the import skips and tries again next boot.

Check it with `journalctl -b -u bt-windows-keys`, or `sudo bt-windows-keys --dry-run`.
Classic Bluetooth only, not LE devices.
