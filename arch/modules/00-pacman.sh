#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
# shellcheck source=../config.env
source "${ARCH_ROOT}/config.env"

PACMAN_CONF="/etc/pacman.conf"

log_info "Configuring ${PACMAN_CONF}..."

# Enable Color, VerbosePkgLists, ParallelDownloads
sudo sed -i \
  -e 's/^#Color$/Color/' \
  -e 's/^#VerbosePkgLists$/VerbosePkgLists/' \
  -e 's/^#ParallelDownloads = .*/ParallelDownloads = 5/' \
  "$PACMAN_CONF"

# Add ILoveCandy under Color if not already present
if ! grep -q '^ILoveCandy$' "$PACMAN_CONF"; then
  sudo sed -i '/^Color$/a ILoveCandy' "$PACMAN_CONF"
fi

# Optionally enable [multilib]
if [[ "${ENABLE_MULTILIB:-false}" == "true" ]]; then
  log_info "Enabling [multilib] repository..."
  sudo sed -i '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/s/^#//' "$PACMAN_CONF"
fi

log_info "Syncing package databases and upgrading base system..."
sudo pacman -Syu --noconfirm
