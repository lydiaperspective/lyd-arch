#!/usr/bin/env bash

_LYD_SETUP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
[[ -r "$_LYD_SETUP_DIR/theme.sh" ]] && source "$_LYD_SETUP_DIR/theme.sh"
unset _LYD_SETUP_DIR

setup_main() {
  local feature="${1:-}"
  [[ -n "$feature" ]] || { lyd_help; return 2; }
  shift || true
  case "$feature" in
    system) setup_system "$@" ;;
    discover) setup_discover "$@" ;;
    plasma) setup_plasma "$@" ;;
    theme) setup_theme "$@" ;;
    podman) setup_podman "$@" ;;
    distrobox) setup_distrobox "$@" ;;
    waydroid) setup_waydroid "$@" ;;
    virtualization|virtualisation) setup_virtualization "$@" ;;
    os) setup_os "$@" ;;
    gaming) setup_gaming "$@" ;;
    emudeck) setup_emudeck "$@" ;;
    help|-h|--help) lyd_help ;;
    *) lyd_error "Unknown setup feature: $feature"; lyd_help; return 2 ;;
  esac
}

setup_system() {
  require_user || return 1
  local packages=(
    flatpak discover ark dolphin konsole kate gwenview spectacle okular
    filelight partitionmanager plasma-systemmonitor kcalc
    packagekit-qt6 xdg-utils
  )
  install_packages "${packages[@]}" || return 1
  flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || return 1
  lyd_info "Installing Waterfox from Flathub..."
  flatpak install --user --noninteractive -y flathub net.waterfox.waterfox || return 1

  local desktop_id="net.waterfox.waterfox.desktop"
  if command -v xdg-mime >/dev/null 2>&1; then
    local mime
    for mime in x-scheme-handler/http x-scheme-handler/https text/html application/xhtml+xml; do
      xdg-mime default "$desktop_id" "$mime"
    done
    xdg-settings set default-web-browser "$desktop_id" 2>/dev/null || true
    lyd_info "Waterfox is set as the default browser for HTTP, HTTPS and HTML."
  else
    lyd_warn "xdg-mime is unavailable; Waterfox was installed but could not be set as the default browser."
  fi
  lyd_info "KDE utilities, Flatpak support and Waterfox are installed."
  lyd_info "This adds KDE applications; it does not replace or reinstall your Plasma desktop."
}

setup_discover() {
  require_user || return 1
  case "${1:-}" in
    flatpak-only)
      local source="/usr/share/applications/org.kde.discover.desktop"
      local override="/usr/local/share/applications/org.kde.discover.desktop"
      [[ -f "$source" ]] || { lyd_error "Discover desktop launcher was not found. Install Discover first."; return 1; }
      sudo install -d /usr/local/share/applications
      sudo cp -n "$source" "$override" || true
      sudo sed -i -E '/^Exec=plasma-discover([[:space:]]|$)/ {
        /^Exec=plasma-discover --backends flatpak([[:space:]]|$)/! s|^Exec=plasma-discover|Exec=plasma-discover --backends flatpak|
      }' "$override"
      command -v update-desktop-database >/dev/null 2>&1 && sudo update-desktop-database /usr/local/share/applications || true
      lyd_info "Discover now launches with its Flatpak backend only."
      ;;
    all)
      sudo rm -f /usr/local/share/applications/org.kde.discover.desktop
      command -v update-desktop-database >/dev/null 2>&1 && sudo update-desktop-database /usr/local/share/applications || true
      lyd_info "Discover's packaged launcher has been restored."
      ;;
    *)
      lyd_error "Usage: lyd setup discover flatpak-only|all"
      return 2
      ;;
  esac
}

setup_plasma() {
  require_user || return 1
  local action="${1:-}" name="${2:-}"
  case "$action" in
    save)
      [[ -n "$name" ]] || { lyd_error "Usage: lyd setup plasma save <filename>"; return 2; }
      plasma_save "$name"
      ;;
    load)
      [[ -n "$name" ]] || { lyd_error "Usage: lyd setup plasma load <filename>"; return 2; }
      plasma_load "$name"
      ;;
    *)
      lyd_error "Usage: lyd setup plasma save|load <filename>"
      return 2
      ;;
  esac
}

plasma_paths=(
  .config/kdeglobals
  .config/kwinrc
  .config/kwinrulesrc
  .config/plasma-org.kde.plasma.desktop-appletsrc
  .config/plasmarc
  .config/plasma-localerc
  .config/konsolerc
  .config/kscreenlockerrc
  .config/kscreen
  .local/share/plasma
)

plasma_save() {
  local target="$1"
  [[ "$target" == */* ]] || target="$HOME/$target"
  [[ "$target" == *.conf ]] || target="${target}.conf"
  mkdir -p "$(dirname -- "$target")"
  local existing=()
  local path
  for path in "${plasma_paths[@]}"; do
    [[ -e "$HOME/$path" ]] && existing+=("$path")
  done
  (("${#existing[@]}" > 0)) || { lyd_error "No supported Plasma configuration files were found."; return 1; }
  tar -czf "$target" -C "$HOME" "${existing[@]}"
  lyd_info "Plasma settings saved to $target"
  lyd_warn "The archive contains desktop preferences and layout, not installed themes, fonts, widgets, or applications."
}

plasma_load() {
  local source_file="$1"
  [[ -f "$source_file" ]] || source_file="$HOME/$source_file"
  [[ -f "$source_file" ]] || { lyd_error "Backup file not found: $source_file"; return 1; }
  tar -tzf "$source_file" >/dev/null 2>&1 || { lyd_error "This is not a valid lyd Plasma backup."; return 1; }
  lyd_warn "Loading this backup replaces matching Plasma configuration files in your home directory."
  confirm "Create a safety backup and continue?" || return 0
  local backup="$HOME/lyd-plasma-before-restore-$(date +%Y%m%d-%H%M%S).tar.gz"
  local existing=() path
  for path in "${plasma_paths[@]}"; do
    [[ -e "$HOME/$path" ]] && existing+=("$path")
  done
  if (("${#existing[@]}" > 0)); then
    tar -czf "$backup" -C "$HOME" "${existing[@]}" || return 1
    lyd_info "Current settings backed up to $backup"
  fi
  tar -xzf "$source_file" -C "$HOME" --no-same-owner
  lyd_info "Plasma settings restored. Log out and back in if panels or widgets do not refresh."
}

setup_theme() {
  lyd_theme_install "$@"
}

setup_podman() {
  require_user || return 1
  case "${1:-}" in
    enable)
      install_packages podman podman-compose || return 1
      local username="$USER"
      if ! grep -qE "^${username}:" /etc/subuid 2>/dev/null; then
        lyd_info "Adding subordinate UID range for rootless containers."
        sudo usermod --add-subuids 100000-165535 "$username" || return 1
      fi
      if ! grep -qE "^${username}:" /etc/subgid 2>/dev/null; then
        lyd_info "Adding subordinate GID range for rootless containers."
        sudo usermod --add-subgids 100000-165535 "$username" || return 1
      fi
      sudo loginctl enable-linger "$username" || return 1
      systemctl --user enable --now podman.socket
      lyd_info "Rootless Podman is enabled. Log out and back in if subordinate ID changes are not yet active."
      ;;
    disable)
      systemctl --user disable --now podman.socket 2>/dev/null || true
      lyd_info "Podman socket disabled for this user. Installed containers and images were left untouched."
      ;;
    *) lyd_error "Usage: lyd setup podman enable|disable"; return 2 ;;
  esac
}

setup_distrobox_mount_fix() {
  require_user || return 1
  local target="/usr/bin/distrobox-create"
  [[ -e "$target" ]] || { lyd_error "Distrobox is not installed."; return 1; }
  target="$(readlink -f "$target")"
  [[ -f "$target" ]] || { lyd_error "Could not resolve distrobox-create."; return 1; }
  sudo python3 - "$target" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
text = path.read_text()
fixed = '--volume ${rootdir}:/run/host${rootdir}:ro,rslave"'
broken = '--volume ${rootdir}:/run/host${rootdir}:ro${rslave}"'
if fixed in text or ('rorslave=":ro,rslave"' in text and '${rootdir}${rorslave}' in text):
    print("Distrobox mount propagation is already fixed.")
    raise SystemExit(0)
if text.count(broken) != 1:
    print("This Distrobox version does not match the known affected pattern; refusing to patch it.", file=sys.stderr)
    raise SystemExit(2)
backup = path.with_name(path.name + ".lyd-backup")
if not backup.exists():
    backup.write_text(text)
path.write_text(text.replace(broken, fixed, 1))
if fixed not in path.read_text():
    path.write_text(backup.read_text())
    raise SystemExit("Patch verification failed; original file restored.")
print("Applied the known read-only bind mount propagation fix.")
PY
}

setup_distrobox() {
  require_user || return 1
  case "${1:-}" in
    enable)
      setup_podman enable || return 1
      install_packages distrobox || return 1
      lyd_info "Distrobox is installed and configured to use rootless Podman by default."
      lyd_info "Create a container with: distrobox create --name <name> --image <image>"
      ;;
    disable)
      lyd_warn "Distrobox has no always-running system service to disable."
      lyd_info "Existing containers are preserved. Use 'distrobox rm <name>' to remove individual containers."
      ;;
    fix-mounts)
      setup_distrobox_mount_fix
      ;;
    *) lyd_error "Usage: lyd setup distrobox enable|disable|fix-mounts"; return 2 ;;
  esac
}

install_aur_package() {
  local package="$1" helper=""
  if command -v paru >/dev/null 2>&1; then helper=paru
  elif command -v yay >/dev/null 2>&1; then helper=yay
  else
    lyd_error "$package is not available from the configured official repositories and no paru/yay helper was found."
    lyd_info "Install an AUR helper yourself, then rerun this command."
    return 1
  fi
  "$helper" -S --needed "$package"
}

setup_waydroid() {
  require_user || return 1
  case "${1:-}" in
    enable)
      install_packages lxc dnsmasq iptables-nft || return 1
      if ! pkg_installed waydroid; then install_aur_package waydroid || return 1; fi
      sudo systemctl enable --now waydroid-container.service
      lyd_info "Waydroid installed. Initialize its Android image with: sudo waydroid init"
      lyd_warn "Waydroid requires a compatible kernel configuration and a Wayland session."
      ;;
    disable)
      sudo systemctl disable --now waydroid-container.service 2>/dev/null || true
      lyd_info "Waydroid service disabled. Android images and user data were preserved."
      ;;
    *) lyd_error "Usage: lyd setup waydroid enable|disable"; return 2 ;;
  esac
}

setup_virtualization() {
  require_user || return 1
  case "${1:-}" in
    enable)
      install_packages qemu-full libvirt virt-manager dnsmasq edk2-ovmf || return 1
      sudo usermod -aG libvirt,kvm "$USER" || return 1
      sudo systemctl enable --now libvirtd.service
      lyd_info "Virtualization installed. Log out and back in for group membership to apply."
      ;;
    disable)
      sudo systemctl disable --now libvirtd.service 2>/dev/null || true
      lyd_info "libvirtd disabled. Virtual machines and disk images were not removed."
      ;;
    *) lyd_error "Usage: lyd setup virtualization enable|disable"; return 2 ;;
  esac
}

setup_os() {
  require_user || return 1
  case "${1:-}" in
    stable)
      lyd_warn "Stable profile is not yet applied automatically."
      lyd_info "It will require an explicit Arch Linux Archive date, Btrfs root, and a verified systemd-boot + Snapper configuration."
      lyd_info "No repository, kernel, or bootloader files have been changed."
      return 3
      ;;
    latest)
      lyd_warn "Latest profile is not yet applied automatically."
      lyd_info "It will verify the current boot entry and kernel before changing kernel packages."
      lyd_info "No packages or bootloader files have been changed."
      return 3
      ;;
    *) lyd_error "Usage: lyd setup os stable|latest"; return 2 ;;
  esac
}

setup_gaming() {
  require_user || return 1
  case "${1:-}" in
    install)
      install_packages steam lutris gamemode || return 1
      if command -v flatpak >/dev/null 2>&1; then
        flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
        flatpak install --user -y flathub com.vysp3r.ProtonPlus
      else
        lyd_warn "Install Flatpak first to install ProtonPlus, or install ProtonPlus from an AUR helper."
      fi
      lyd_info "Gaming packages installed. Enable GameMode per-game in Steam launch options with: gamemoderun %command%"
      ;;
    remove)
      if command -v flatpak >/dev/null 2>&1; then
        flatpak uninstall --user -y com.vysp3r.ProtonPlus 2>/dev/null || true
      fi
      remove_packages steam lutris gamemode
      ;;
    *) lyd_error "Usage: lyd setup gaming install|remove"; return 2 ;;
  esac
}

setup_emudeck() {
  require_user || return 1
  case "${1:-}" in
    install)
      lyd_error "EmuDeck installation source has not yet been verified for a native Arch AppImage/Flatpak release."
      lyd_info "No unofficial package or similarly named Flatpak will be installed."
      lyd_info "This feature will be enabled once a supported upstream distribution method is selected."
      return 3
      ;;
    remove)
      lyd_warn "No EmuDeck package was installed by lyd, so nothing was removed."
      ;;
    *) lyd_error "Usage: lyd setup emudeck install|remove"; return 2 ;;
  esac
}
