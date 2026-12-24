# dotfiles

Arch + niri, themed "shin": OLED black, greys and wine red, from the wallpaper.
Configs: [chezmoi](https://www.chezmoi.io/). Applications: [metapac](https://github.com/ripytide/metapac).

These dotfiles are machine-agnostic. Anything tied to one computer lives in `machines/`.

## Install (blank Arch)

1. Base system with archinstall: a normal user with sudo, NetworkManager, and whichever
   bootloader and graphics driver you like. These dotfiles don't touch either.
2. Boot it, log in as your user, then:
   ```sh
   curl -fsSL https://raw.githubusercontent.com/lomolisso/dotfiles/main/install.sh | bash
   ```
   It asks for your sudo password and Bitwarden email once, then runs unattended: updates
   the system and installs the system packages with pacman, sets up Rust, clones this repo
   to `~/dotfiles`, deploys `home/`, bootstraps paru + metapac, installs the general software,
   turns on services and system settings (greetd, zram, firewall), and installs VS Code
   extensions, LibreWolf add-ons, Claude Code and herdr. Safe to rerun.
3. Reboot (greetd/tuigreet starts niri).

### After the first login

| What | How |
|---|---|
| Bitwarden | `rbw login`, `rbw sync` (Super+P picks passwords, searching for the site open in LibreWolf) |
| VPNs | Bitwarden entries: `NordVPN token` (access token from my.nordaccount.com, NordVPN > Advanced settings, as the password) and `UIUC` (NetID and campus password) |
| SSH | personal hosts go in `~/.ssh/config.d/`; password logins listed in `~/.config/rbw-askpass/hosts` come from Bitwarden |
| Spotify | Spotify app ID in `~/.config/spotify-player/client_id` (untracked), then `spotify_player authenticate` |
| Vesktop, LibreWolf | log in (LibreWolf: Bitwarden extension too) |

Accounts and credentials (aerc `accounts.conf`, nchat, gurk, tokens) stay out of the repo.

## Layout

```
install.sh   the installer
home/        chezmoi source, deployed to ~ (packages: home/dot_config/metapac/groups/)
system/      outside $HOME: greetd, seatd and zram configs and a niri-session fix (installed by install.sh),
             glint.sh and glintd/ (by machines/)
machines/    one folder per computer, each broken into categories with its own installer
```

### Machine-specific setup

Not part of the main install. Each `machines/<computer>/install.sh` installs that computer's
categories (say, GPU driver, monitor, dual boot); `machines/legion` is mine and an example.
Packages there come straight from pacman, or paru for the few AUR ones.

The main config has a few optional spots for machines to fill in, so it never needs to
know about them:

| Spot | Used for |
|---|---|
| `~/.config/niri/local.kdl` | monitors, or any other niri setting |
| `~/.config/powermenu.d/*` | extra power menu entries, one per line: `label<TAB>command` |
| `~/.ssh/config.d/*` | SSH hosts |
| `~/.config/rbw-askpass/hosts` | SSH logins whose password comes from Bitwarden |
| `~/.config/waybar/weather.conf` | the bar's weather location (`WEATHER_LOCATION`, plus `WEATHER_LAT`/`WEATHER_LON`/`WEATHER_PLACE` for the Open-Meteo fallback); without it, wttr.in guesses from the IP |

The bar's GPU widgets only appear when `nvidia-smi` works.

### LEDs, fans and screens (glint)

[glint](https://github.com/lomolisso/glint) controls RGB lights, fans, pumps and cooler or GPU
screens. `system/glint.sh` builds and installs it, or updates it. The main install skips it,
since a computer needs hardware glint knows.

Each computer keeps its own setup in `machines/<computer>/glint`: `config.toml` (devices, fan
and pump curves), `presets/` (LED looks and their GIFs, linked to `~/.config/glint`) and an `install.sh` that
names the default preset. To add a computer:

1. `~/dotfiles/system/glint.sh`, then `glint scan` to see which devices it supports.
2. `sudo glint setup` asks what is plugged in and writes `/etc/glint/config.toml`. Always run
   it: never copy another computer's `config.toml`, as it holds that one's fan and pump wiring.
3. `sudo systemctl enable --now glintd`, then check that the pump and all fans turn.
4. Copy `machines/pizza/glint` to the new machine's folder, replace its `config.toml` with the
   one from step 2, and write presets for the new devices.
5. Add `glint` to the categories in that machine's `install.sh` and run it.

## Theme

| | |
|---|---|
| backgrounds | `#000000` (OLED black); panels `#1e1e1e` `#2a2a2a` `#393939` |
| text | `#e9e9e9` `#cfcfcf` `#989898` `#5c5c5c` |
| wine | `#8c1625`: borders, desktop accents, highlights |
| bright wine | `#cb4d66`: hover, TUI accents |
| gradient | `#750017` → `#8c1625` → `#a8304a` → `#cb4d66` → `#d5909e` (graphs, cava) |
| other hues | neon, in syntax and file types: green `#a2ff33`, yellow `#ffb31a`, blue `#668aff`, magenta `#d95cff`, cyan `#1aceff`; bright `#c5ff80` `#ffd480` `#a8bdff` `#eba8ff` `#75e2ff` |
| font | JetBrainsMono Nerd Font |

Wallpaper `~/Pictures/wallpapers/shin.jpg`; ghostty colors from it via matugen (`~/.config/matugen`).

GTK apps and dialogs (file picker, print, Nautilus) use dark mode with the shin colors:
`~/.config/gtk-4.0/gtk.css` for libadwaita apps and the file picker portal,
`~/.config/gtk-3.0/gtk.css` on the `adw-gtk-theme` for GTK 3 apps, and
`run_onchange_after_gtk-settings.sh` sets GNOME's dark mode, theme and font. Apps read
them when they start (`systemctl --user restart xdg-desktop-portal-gnome` for the picker).

## Packages

**metapac is only for applications.** Anything the computer needs to boot, log in, connect,
play sound, show the desktop or update itself comes straight from pacman, and each package is
listed in one place only:

| what | where |
|---|---|
| kernel, firmware, services (NetworkManager, ufw, Bluetooth, seatd, greetd), openconnect, PipeWire, niri with its portals and lock screen, maintenance tools, and what the installer needs | `install.sh` |
| GPU driver, CPU microcode, bootloader, and software for one computer's hardware or use (LEDs, games) | archinstall or `machines/` |
| applications | metapac groups, below |

paru and metapac themselves are bootstrapped by `install.sh`.

| group | |
|---|---|
| desktop | waybar rofi mako awww swayosd cliphist wl-clip-persist gpu-screen-recorder matugen wttrbar adw-gtk-theme playerctl wl-clipboard grim slurp rbw rofi-rbw wtype libnotify xdg-user-dirs |
| terminal | ghostty xdg-terminal-exec fish starship helix zellij yazi ffmpeg 7zip poppler imagemagick resvg chafa wget nano vim fastfetch btop htop dust eza bat zoxide fd ripgrep fzf atuin tealdeer ouch lazygit bluetui wiremix rqbit gurk aerc nchat-bin |
| media | spotify-player cava mpd rmpc mpv mpv-mpris yt-dlp imv zathura zathura-pdf-mupdf |
| apps | librewolf zotero vesktop-bin |
| fonts | noto-fonts noto-fonts-emoji noto-fonts-cjk ttf-dejavu ttf-jetbrains-mono-nerd ttf-ms-fonts |
| dev | go cmake ninja ty ruff clang gopls verible-bin jdk21-openjdk sbt coursier (+ metals) bash-language-server shellcheck marksman harper taplo-cli vscode-json-languageserver yaml-language-server tinymist typst lldb delve visual-studio-code-bin github-cli openai-codex |

## Configs (`~/.config` unless noted)

- **Desktop:** niri, waybar (+ scripts), rofi, rofi-rbw, mako, swayosd, hypr (hyprlock, hypridle), matugen
- **Terminal:** ghostty, fish, starship, zellij, atuin, herdr, `~/.bashrc`, `~/.bash_profile`
- **TUIs:** helix (`hx` works too; F1 opens its key cheat sheet, `~/.config/helix/cheatsheet.md`; language servers in `languages.toml`), yazi, lazygit, btop, fastfetch (Shin ASCII logo), cava, eza, bat, tealdeer, wiremix, aerc, nchat, rmpc, spotify-player
- **Media / viewers:** mpd, mpv, imv, zathura
- **Apps:** Vesktop (system24 theme recolored; enabled by a chezmoi modify script);
  LibreWolf (`~/.config/librewolf/librewolf/shin`: a fixed-name profile with `user.js`,
  terminal-style `chrome/userChrome.css`, and our unsigned `extensions/shin@local` for the
  start page, theme colors, media position for waybar, and the site's host at the
  start of the window title for Super+P; add-ons come from
  `run_onchange_after_librewolf-addons.sh`);
  Zotero (`~/.zotero/zotero/shin`: a fixed-name profile like LibreWolf's, with `user.js`
  and `chrome/userChrome.css` + `userContent.css` recoloring its dark mode; PDF pages stay as they are);
  VS Code (Shin color theme, ported from helix's, in `~/.local/share/vscode-shin-theme`;
  `run_onchange_after_vscode-shin-theme.sh` packs and installs it; `run_onchange_after_vscode-extensions.sh` adds the extensions)
- **Partially managed** (chezmoi modify scripts set a few keys, the app owns the rest): rbw, btop.conf, Vesktop settings, VS Code settings.json (themes, font, no window buttons), Claude Code settings.json (theme, model effort)
- **Other:** metapac, mimeapps.list (folders open in yazi; `~/.local/share/dbus-1/services/org.freedesktop.FileManager1.service`
  turns off Nautilus's "show in folder" so apps fall back to yazi too), user-dirs, xdg-terminals.list, `~/.gitconfig`, `~/.ssh/config` (only an `Include`, no hosts or keys), `~/.local/share/applications/spotify-player.desktop`
- **Terminal colors only (no config):** htop, gurk

## Scripts (`~/.local/bin`)

| | |
|---|---|
| `hotkeys` | hotkey cheat sheet (rofi), shown at login |
| `rofi-apps` | app launcher with Nerd Font icons |
| `powermenu` | lock / suspend / log out / reboot / shut down, plus any entries from `~/.config/powermenu.d` |
| `screenrecord` | start/stop recording the focused monitor |
| `nord-vpn` | NordVPN over WireGuard, without Nord's app: `nord-vpn [country]`, `off`, `status`; token from Bitwarden |
| `uiuc-vpn` | campus VPN over OpenConnect: `uiuc-vpn [split\|public]`, `off`, `status`; login from Bitwarden, Duo on the phone |
| `force-quit` | kill the focused app |
| `maximize-watch` | app maximize/fullscreen -> full-width column with gaps and border |
| `rofi-pinentry` | rofi password prompt for rbw |
| `rbw-askpass` | ssh password prompts from Bitwarden for listed hosts, the terminal for the rest |
| `bluetui`, `nmtui` | themed wrappers |

## Hotkeys

Super+Shift+/ shows the main ones (the full list is in `~/.config/niri/config.kdl`). Most used: Super+Enter terminal, Super+Space launcher,
Super+E files, Super+B browser (LibreWolf), Super+V clipboard, Super+P passwords, Super+Shift+S screenshot,
Super+Alt+R record, Super+Alt+L lock, Super+Q close, Super+Shift+Q force quit.

## Day to day

```sh
chezmoi edit <file> && chezmoi apply   # or edit in place, then: chezmoi re-add
chezmoi add ~/.config/<app>            # track a new config
metapac sync                           # after editing a package group
```

**Never run `metapac clean`.** It uninstalls every explicitly installed package that isn't in
its groups, and that's the whole system here: the kernel, the bootloader, the GPU driver, niri.
`metapac sync` only adds packages, so it's always safe.
