#!/usr/bin/env bash

LYD_VERSION="0.1.0"

lyd_error() { printf 'lyd: error: %s\n' "$*" >&2; }
lyd_info()  { printf 'lyd: %s\n' "$*"; }
lyd_warn()  { printf 'lyd: warning: %s\n' "$*" >&2; }

require_arch() {
  [[ -r /etc/arch-release ]] || { lyd_error "This command currently supports Arch Linux only."; return 1; }
}

require_root() {
  [[ $EUID -eq 0 ]] || { lyd_error "This operation needs administrator privileges. Re-run with sudo."; return 1; }
}

require_user() {
  [[ $EUID -ne 0 ]] || { lyd_error "Do not run this operation as root; run it as your desktop user."; return 1; }
}

confirm() {
  local prompt="${1:-Continue?}"
  local answer
  read -r -p "$prompt [y/N] " answer
  [[ "$answer" =~ ^([yY]|[yY][eE][sS])$ ]]
}

pkg_installed() { pacman -Q "$1" >/dev/null 2>&1; }

install_packages() {
  require_arch || return 1
  local missing=() package
  for package in "$@"; do
    pkg_installed "$package" || missing+=("$package")
  done
  (("${#missing[@]}" == 0)) && { lyd_info "All requested packages are already installed."; return 0; }
  lyd_info "Installing: ${missing[*]}"
  sudo pacman -S --needed --noconfirm "${missing[@]}"
}

remove_packages() {
  require_arch || return 1
  local present=() package
  for package in "$@"; do
    pkg_installed "$package" && present+=("$package")
  done
  (("${#present[@]}" == 0)) && { lyd_info "None of those packages are installed."; return 0; }
  confirm "Remove ${present[*]}?" || return 0
  sudo pacman -Rns "${present[@]}"
}

enable_service() {
  require_root || return 1
  systemctl enable --now "$1"
}

disable_service() {
  require_root || return 1
  systemctl disable --now "$1"
}

lyd_help() {
  cat <<'HELP'
lyd - Arch Linux setup and management

Usage:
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

Alias:
  lydm                 Open the management interface

Use 'lyd setup <feature> help' for feature-specific guidance where available.
HELP
}
