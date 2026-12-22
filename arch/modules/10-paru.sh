#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

if command -v paru &>/dev/null; then
  log_info "paru is already installed."
  exit 0
fi

log_info "Bootstrapping paru-bin from the AUR..."
pacman_install base-devel git

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

git clone --depth 1 https://aur.archlinux.org/paru-bin.git "${tmpdir}/paru-bin"
(
  cd "${tmpdir}/paru-bin"
  makepkg -si --noconfirm --needed
)

log_info "paru installed successfully."
