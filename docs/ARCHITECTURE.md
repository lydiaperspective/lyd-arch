# Architecture

## Installed layout

- `/usr/bin/lyd`: command dispatcher
- `/usr/bin/lydm`: symlink to `lyd`, invoking the management interface
- `/usr/lib/lyd/core.sh`: shared checks, package and service helpers
- `/usr/lib/lyd/setup.sh`: setup subcommands
- `/usr/lib/lyd/manage.sh`: interactive management interface

## Implementation status

| Feature | Current status |
| --- | --- |
| `setup system` | Installs core KDE utilities, Flatpak, Waterfox Flatpak, and sets Waterfox as the HTTP/HTTPS/HTML default browser |
| `setup plasma save/load` | Exports/imports selected Plasma configuration with a pre-restore backup |
| `setup theme` | Installs Fastfetch and adds a Mystic ASCII logo + hardware/system summary to interactive Bash/Zsh startup; Plasma and systemd-boot theme assets remain pending |
| `setup podman enable/disable` | Installs rootless Podman and enables/disables the user socket |
| `setup distrobox enable/disable` | Installs Distrobox; disable explains that it has no daemon |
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

The current terminal theme implementation installs Fastfetch, writes a Mystic ASCII logo under `~/.config/lyd/`, installs `~/.local/bin/lyd-mystic-banner`, and adds a guarded interactive-shell hook to `.bashrc` and `.zshrc`. The banner reports OS, host, kernel, uptime, packages, shell, display, desktop/window manager, terminal, CPU, GPU, memory, and disks. Re-running setup does not duplicate the shell hook.

The Plasma Mystic theme and systemd-boot artwork are not implemented yet. Future assets should be versioned in this repository or fetched from a pinned, verified upstream release. Installation must preserve existing Plasma settings and systemd-boot configuration, and provide a corresponding removal/rollback operation.
