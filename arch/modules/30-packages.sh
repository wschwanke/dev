#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

HOST_DIR="$(host_dir)"

PACMAN_PKGS=()
for list in "${ARCH_ROOT}"/packages/{base,desktop,dev}.txt "${HOST_DIR}/packages.txt"; do
  while IFS= read -r pkg; do
    PACMAN_PKGS+=("$pkg")
  done < <(read_pkg_list "$list")
done

if (( ${#PACMAN_PKGS[@]} > 0 )); then
  log_info "Installing ${#PACMAN_PKGS[@]} official Arch packages..."
  pacman_install "${PACMAN_PKGS[@]}"
fi

AUR_PKGS=()
for list in "${ARCH_ROOT}/packages/aur.txt" "${HOST_DIR}/aur.txt"; do
  while IFS= read -r pkg; do
    AUR_PKGS+=("$pkg")
  done < <(read_pkg_list "$list")
done

if (( ${#AUR_PKGS[@]} > 0 )); then
  log_info "Installing ${#AUR_PKGS[@]} AUR packages via paru..."
  paru_install_optional "${AUR_PKGS[@]}"
fi

log_info "Refreshing font cache..."
fc-cache -f

log_info "Updating XDG user directories..."
xdg-user-dirs-update || true
