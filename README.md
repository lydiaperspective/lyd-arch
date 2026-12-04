# lyd-arch

A modular Arch Linux setup and management utility.

## Commands

```text
lyd setup system
lyd setup discover flatpak-only|all
lyd setup plasma save <filename>
lyd setup plasma load <filename>
lyd setup theme
lyd setup podman enable|disable
lyd setup distrobox enable|disable|fix-mounts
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
`/usr/bin/lydm`, and supporting modules under `/usr/lib/lyd`.

## Current implementation

The project implements the command dispatcher, KDE system packages, Waterfox Flatpak as the default browser, Plasma export/import, rootless Podman, Distrobox, Waydroid, virtualization, gaming packages, and a basic management menu.

`lyd setup theme` installs the pinned Mystical theme from [lyd-kde-themes](https://github.com/lydiaperspective/lyd-kde-themes): Plasma Global Theme, colour scheme, panel style, wallpaper, Konsole profile, a dedicated Lyd Mystical SDDM theme based on the installed Breeze greeter (selectable in Plasma Login Screen (SDDM)), Plymouth splash, and Fastfetch terminal banner. It preserves Breeze Dark icons and Breeze cursors. On standard systemd-boot Type #1 entries it adds the Plymouth `splash` parameter after backing up each changed entry. It deliberately does not alter GRUB or systemd-boot itself; systemd-boot's menu is not themeable.

Additional adapted maintenance commands include `lyd setup discover flatpak-only|all` and the guarded `lyd setup distrobox fix-mounts` compatibility patch. Safe stable/latest OS profiles and EmuDeck installation remain pending. See `docs/ARCHITECTURE.md` for details.

## Design and safety

- Native Arch packages are installed with pacman.
- AUR packages require an existing `paru` or `yay`; lyd does not bootstrap one.
- Bootloader and repository changes are not performed by incomplete features.
- Disabling services does not delete containers, virtual machines, or user data.
- Plasma restore creates a timestamped backup before replacing matching files.
