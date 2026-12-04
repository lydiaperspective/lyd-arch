# Architecture

## Installed layout

- `/usr/bin/lyd`: command dispatcher
- `/usr/bin/lydm`: symlink to `lyd`, invoking the management interface
- `/usr/lib/lyd/core.sh`: shared checks, package and service helpers
- `/usr/lib/lyd/setup.sh`: setup subcommands
- `/usr/lib/lyd/theme.sh`: pinned Mystical theme integration
- `/usr/lib/lyd/manage.sh`: interactive management interface

## Implementation status

| Feature | Current status |
| --- | --- |
| `setup system` | Installs core KDE utilities, Flatpak, Waterfox Flatpak, and sets Waterfox as the HTTP/HTTPS/HTML default browser |
| `setup discover flatpak-only/all` | Adds/removes a local Discover desktop-entry override to launch only the Flatpak backend |
| `setup plasma save/load` | Exports/imports selected Plasma configuration with a pre-restore backup |
| `setup theme` | Installs pinned Mystical Plasma, wallpaper, Konsole, a dedicated Mystical SDDM theme based on Breeze (selectable in Plasma Login Screen (SDDM)), Plymouth splash and Fastfetch assets; preserves Breeze Dark icons/cursors and never changes the bootloader itself |
| `setup podman enable/disable` | Installs rootless Podman and enables/disables the user socket |
| `setup distrobox enable/disable/fix-mounts` | Installs Distrobox; optional narrowly-scoped compatibility patch only applies to a recognized upstream mount expression |
| `setup waydroid enable/disable` | Installs Waydroid through an existing AUR helper and controls its service |
| `setup virtualization enable/disable` | Installs QEMU/libvirt/virt-manager and controls libvirtd |
| `setup os stable/latest` | Guarded placeholder; no boot or repository changes yet |
| `setup gaming install/remove` | Installs/removes Steam, Lutris, GameMode and ProtonPlus Flatpak |
| `setup emudeck install/remove` | Guarded placeholder pending a verified supported upstream package format |
| `manage` | Basic interactive system information menu |

## Safety principles

1. Never silently rewrite pacman mirror/repository configuration or pin an arbitrary Arch Linux Archive date.
2. Never change kernels or bootloader entries until the active boot layout and rollback path are verified.
3. Never delete Podman containers, Distrobox environments, Waydroid images, or virtual machines as a side effect of disabling a service.
4. Plasma restore creates a timestamped backup before overwriting matching files.
5. AUR packages require an already-installed `paru` or `yay`; lyd does not bootstrap an AUR helper.
6. Feature enable/disable commands should be repeatable and report what they preserve.

## Planned stable OS profile

The intended stable profile uses a user-selected Arch Linux Archive date, the LTS kernel, and Snapper snapshots on Btrfs. Bootable snapshots require a compatible snapshot layout and boot integration; systemd-boot does not automatically make every Btrfs snapshot bootable. The implementation must verify the actual root subvolume, mount layout, ESP, boot entries, initramfs hooks, and snapshot tool before making changes.

## Theme profile

The theme module fetches `lyd-kde-themes` at pinned commit `5b2cad161b12914115d718d36f515a5349ebfd3f`. It installs the Plasma Global Theme, Mystical colour scheme and Plasma style, moonlit wallpaper, Konsole profile/colour scheme, a dedicated `lyd-mystical` SDDM theme, created from the installed Breeze greeter when available, Plymouth assets, and the Fastfetch terminal banner. It removes the upstream Global Theme's icon override and explicitly keeps Breeze Dark icons and Breeze cursors. The first-login wallpaper helper applies the wallpaper only once per user.

Plymouth is configured as the animated early-boot splash. On systems using mkinitcpio, the installer backs up `/etc/mkinitcpio.conf` and adds the Plymouth hook only when no disk-encryption hook is detected; encrypted-root systems are left unchanged to avoid breaking unlock prompts. It adds `splash` only to standard systemd-boot Type #1 entry files, backing up each modified entry. UKI entries and other boot layouts are not modified automatically. systemd-boot's own menu is not themeable; the bootloader and GRUB are never replaced or reconfigured.

The installer also adapts two useful Atomic-repo maintenance ideas: a local Discover Flatpak-only launcher override (without masking Arch's PackageKit services) and a Distrobox mount workaround that refuses to patch versions which do not match the exact known source expression.
