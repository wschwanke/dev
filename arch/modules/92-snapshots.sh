#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

if ! root_is_btrfs; then
  log_info "Root filesystem is not Btrfs; skipping snapshots."
  exit 0
fi

pacman_install snapper

if ! sudo test -f /etc/snapper/configs/root; then
  log_info "Creating the snapper config for /..."
  if sudo btrfs subvolume show /.snapshots &>/dev/null; then
    # The Arch installer may have made and mounted this subvolume, which create-config refuses to reuse.
    sudo install -Dm644 /usr/share/snapper/config-templates/default /etc/snapper/configs/root
    sudo sed -i 's/^SNAPPER_CONFIGS=.*/SNAPPER_CONFIGS="root"/' /etc/conf.d/snapper
  else
    if sudo test -d /.snapshots; then
      sudo rmdir /.snapshots
    fi
    sudo snapper --no-dbus -c root create-config /
  fi
  sudo snapper --no-dbus -c root set-config \
    TIMELINE_CREATE=no NUMBER_CLEANUP=yes NUMBER_LIMIT=20 NUMBER_LIMIT_IMPORTANT=5
fi

sudo systemctl enable snapper-cleanup.timer

if ! sudo test -f /etc/snapper/configs/root; then
  log_error "The snapper config for / is missing, so snap-pac was not installed."
  exit 1
fi
pacman_install snap-pac

log_info "Snapshots enabled for pacman and paru."
