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
sudo ./install.sh
```

The installer places the command at `/usr/bin/lyd`, the management alias at
`/usr/bin/lydm`, and supporting files under `/usr/lib/lyd`.

## Design and safety

- Native Arch packages are installed with pacman.
- Optional AUR packages are not silently installed; an AUR helper must already
  be available and the user is prompted before it is used.
- Commands that change boot configuration or package repositories validate
  prerequisites and request confirmation.
- The OS profile command is deliberately conservative: it does not silently
  switch to an arbitrary historical Arch Linux Archive date. Stable mode
  requires an explicit snapshot date and a verified Btrfs/systemd-boot setup.
- Plasma exports are user-owned archives and do not include credentials.
- Enable/disable operations are intended to be repeatable.

See `docs/ARCHITECTURE.md` for implementation notes and known limitations.
