#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
load_config

PACMAN_CONF="/etc/pacman.conf"

log_info "Configuring ${PACMAN_CONF}..."

sudo sed -i \
  -e 's/^#Color$/Color/' \
  -e 's/^#VerbosePkgLists$/VerbosePkgLists/' \
  -e 's/^#ParallelDownloads = .*/ParallelDownloads = 5/' \
  "$PACMAN_CONF"

if ! grep -q '^ILoveCandy$' "$PACMAN_CONF"; then
  sudo sed -i '/^Color$/a ILoveCandy' "$PACMAN_CONF"
fi

if [[ "${ENABLE_MULTILIB:-false}" == "true" ]]; then
  log_info "Enabling [multilib] repository..."
  sudo sed -i '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/s/^#//' "$PACMAN_CONF"
fi

log_info "Syncing package databases and upgrading base system..."
sudo pacman -Syu --noconfirm
