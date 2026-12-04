#!/usr/bin/env bash

manage_main() {
  if [[ ${1:-} == "--help" || ${1:-} == "-h" ]]; then
    printf 'Usage: lyd manage\nOpens a small interactive system management menu.\n'
    return 0
  fi

  while true; do
    printf '\nlyd management\n'
    printf '  1) System information\n'
    printf '  2) Installed lyd version\n'
    printf '  0) Exit\n'
    read -r -p 'Select: ' choice
    case "$choice" in
      1)
        printf '\n'
        (grep -E '^(PRETTY_NAME|BUILD_ID)=' /etc/os-release 2>/dev/null || true)
        printf 'Kernel: %s\n' "$(uname -r)"
        printf 'Desktop: %s\n' "${XDG_CURRENT_DESKTOP:-unknown}"
        printf 'Filesystem root: %s\n' "$(findmnt -n -o FSTYPE / 2>/dev/null || echo unknown)"
        ;;
      2) printf 'lyd %s\n' "$LYD_VERSION" ;;
      0|q|Q) return 0 ;;
      *) lyd_warn "Invalid selection." ;;
    esac
  done
}
