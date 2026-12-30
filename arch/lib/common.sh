#!/usr/bin/env bash

if [[ -t 1 ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_GREEN=$'\033[0;32m'
  C_YELLOW=$'\033[0;33m'
  C_RED=$'\033[0;31m'
  C_CYAN=$'\033[0;36m'
else
  C_RESET="" C_BOLD="" C_GREEN="" C_YELLOW="" C_RED="" C_CYAN=""
fi

log_section() {
  printf '\n%s%s==> %s%s\n' "$C_BOLD" "$C_CYAN" "$1" "$C_RESET"
}

log_info() {
  printf '%s[info]%s %s\n' "$C_GREEN" "$C_RESET" "$1"
}

log_warn() {
  printf '%s[warn]%s %s\n' "$C_YELLOW" "$C_RESET" "$1" >&2
}

log_error() {
  printf '%s[error]%s %s\n' "$C_RED" "$C_RESET" "$1" >&2
}

record_problem() {
  log_warn "$1"
  if [[ -n "${XTM_PROBLEMS_FILE:-}" ]]; then
    printf '%s\n' "$1" >>"$XTM_PROBLEMS_FILE"
  fi
}

host_dir() {
  printf '%s/hosts/%s\n' "$ARCH_ROOT" "${XTM_HOST:-$(uname -n)}"
}

load_config() {
  # shellcheck source=/dev/null
  source "${ARCH_ROOT}/config.env"
  local host_config
  host_config="$(host_dir)/config.sh"
  if [[ -f "$host_config" ]]; then
    # shellcheck source=/dev/null
    source "$host_config"
  fi
}

require_non_root() {
  if [[ $EUID -eq 0 ]]; then
    log_error "Run this script as your regular user (not root). It uses sudo when needed."
    exit 1
  fi
}

read_pkg_list() {
  local file="$1"
  [[ -f "$file" ]] || return 0
  sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$file"
}

pkg_installed() {
  pacman -Q "$1" &>/dev/null
}

pacman_install() {
  local pkgs=("$@")
  (( ${#pkgs[@]} > 0 )) || return 0
  sudo pacman -S --noconfirm --needed "${pkgs[@]}"
}

paru_install() {
  local pkgs=("$@")
  (( ${#pkgs[@]} > 0 )) || return 0
  paru -S --noconfirm --needed --skipreview "${pkgs[@]}"
}

paru_install_optional() {
  (( $# > 0 )) || return 0
  paru_install "$@" && return 0
  log_warn "Some AUR packages failed; retrying one at a time..."
  local pkg
  for pkg in "$@"; do
    paru_install "$pkg" || record_problem "AUR package not installed: ${pkg} (retry: paru -S ${pkg})"
  done
}

has_battery() {
  compgen -G "/sys/class/power_supply/BAT*" >/dev/null ||
    compgen -G "/sys/class/power_supply/macsmc-battery" >/dev/null
}

root_is_encrypted() {
  local source
  source="$(findmnt -nvo SOURCE /)" || return 1
  lsblk -nso TYPE "$source" 2>/dev/null | grep -qx 'crypt'
}

root_is_btrfs() {
  [[ "$(findmnt -no FSTYPE /)" == "btrfs" ]]
}

# Check PCI devices via sysfs (avoids lspci waking runtime-suspended GPUs).
has_pci_vendor() {
  local want_vendor="${1,,}"
  local want_class="${2:-}"
  want_class="${want_class,,}"

  local dev vendor class
  for dev in /sys/bus/pci/devices/*; do
    [[ -r "$dev/vendor" && -r "$dev/class" ]] || continue
    vendor=$(<"$dev/vendor")
    class=$(<"$dev/class")
    [[ "${vendor,,}" == "$want_vendor" ]] || continue
    if [[ -n "$want_class" && "${class,,}" != "${want_class}"* ]]; then
      continue
    fi
    return 0
  done
  return 1
}

has_usb_vendor() {
  local want_vendor="${1,,}"
  local dev vendor
  for dev in /sys/bus/usb/devices/*; do
    [[ -r "$dev/idVendor" ]] || continue
    vendor=$(<"$dev/idVendor")
    if [[ "${vendor,,}" == "$want_vendor" ]]; then
      return 0
    fi
  done
  return 1
}
