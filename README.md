# lyd-arch

A modular Arch Linux setup and management utility.

## Commands

```text
lyd setup system
lyd setup plasma save <filename>
lyd setup plasma load <filename>
lyd setup theme
lyd setup podman enable|disable
lyd setup distrobox enable|disable
lyd setup waydroid enable|disable
lyd setup virtualization enable|disable
lyd setup os stable|latest
lyd setup gaming install|remove
lyd setup emudeck install|remove
lyd manage
lyd help
lydm
```

## Install

From a clone of this repository:

```bash
sudo bash ./install.sh
```

The installer places the command at `/usr/bin/lyd`, the management alias at
`/usr/bin/lydm`, and supporting files under `/usr/lib/lyd`.

## Current implementation

The project implements the command dispatcher, KDE system packages, Waterfox Flatpak as the default browser, Plasma export/import, rootless Podman, Distrobox, Waydroid, virtualization, gaming packages, and a basic management menu.

`lyd setup theme` installs Fastfetch with a custom Mystic terminal logo and system-spec banner on new interactive Bash/Zsh terminals. The full Plasma Mystic theme and systemd-boot artwork, safe stable/latest OS profiles, and EmuDeck installation remain pending. See `docs/ARCHITECTURE.md` for details.

## Design and safety

- Native Arch packages are installed with pacman.
- AUR packages require an existing `paru` or `yay`; lyd does not bootstrap one.
- Bootloader and repository changes are not performed by incomplete features.
- Disabling services does not delete containers, virtual machines, or user data.
- Plasma restore creates a timestamped backup before replacing matching files.
