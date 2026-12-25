#!/usr/bin/env bash
# Shared helper utilities for arch setup modules.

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

require_non_root() {
  if [[ $EUID -eq 0 ]]; then
    log_error "Run this script as your regular user (not root). It uses sudo when needed."
    exit 1
  fi
}

# Read package list file, stripping comments and blank lines.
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

has_battery() {
  compgen -G "/sys/class/power_supply/BAT*" >/dev/null ||
    compgen -G "/sys/class/power_supply/macsmc-battery" >/dev/null
}

# True when the root filesystem sits on a dm-crypt/LUKS device (directly or under LVM).
root_is_encrypted() {
  local source
  source="$(findmnt -nvo SOURCE /)" || return 1
  lsblk -nso TYPE "$source" 2>/dev/null | grep -qx 'crypt'
}

# Check PCI devices via sysfs (avoids lspci waking runtime-suspended GPUs).
# Usage: has_pci_vendor <vendor_hex> [class_prefix_hex]
# Example: has_pci_vendor 0x10de 0x03  (NVIDIA display controller)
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

# Check USB devices via sysfs by 4-hex-digit vendor ID (e.g. 1038 for SteelSeries).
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
