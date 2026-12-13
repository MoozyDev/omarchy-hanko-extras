#!/bin/bash
# Hanko — system part of the boot splash logo. Must run as root (sudo).
#
#   system.sh install     copy the patcher + pacman hook, apply, rebuild the boot images
#   system.sh uninstall   put Omarchy's logo back, remove the patcher and hook, rebuild

set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "hanko-boot: lancer avec sudo" >&2; exit 1; }

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
LIB=/usr/local/lib/hanko
HOOK=/etc/pacman.d/hooks/89-hanko-boot.hook

case "${1:-}" in
  install)
    install -d -m 755 "$LIB" /etc/pacman.d/hooks
    install -m 755 "$HERE/logo-patch.sh" "$LIB/logo-patch.sh"
    install -m 644 "$HERE/hanko-boot.hook" "$HOOK"
    "$LIB/logo-patch.sh" restore >/dev/null
    "$LIB/logo-patch.sh" apply
    # Rebuilds only when the splash files changed since the last build.
    omarchy-boot-sync-initcpio
    ;;
  uninstall)
    if [[ -x $LIB/logo-patch.sh ]]; then "$LIB/logo-patch.sh" restore; else bash "$HERE/logo-patch.sh" restore; fi
    rm -f "$HOOK" "$LIB/logo-patch.sh"
    rmdir "$LIB" 2>/dev/null || true
    omarchy-boot-sync-initcpio
    echo "hanko-boot: désinstallé"
    ;;
  *)
    echo "usage: sudo $0 install|uninstall" >&2
    exit 2
    ;;
esac
