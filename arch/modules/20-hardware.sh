#!/usr/bin/env bash
set -euo pipefail

# Auto-detect GPU (Intel / NVIDIA / AMD), System76 hardware, and SteelSeries mice.
# Installs matching drivers, configures NVIDIA early KMS when applicable, and
# generates ~/.config/hypr/hardware.lua for Hyprland.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

HYPR_HW_CONF="${HOME}/.config/hypr/hardware.lua"
mkdir -p "$(dirname "$HYPR_HW_CONF")"

HAS_INTEL_GPU=false
HAS_NVIDIA_GPU=false
HAS_AMD_GPU=false
NVIDIA_USES_OPEN=false
NVIDIA_IS_DISPLAY=false

PACMAN_HW_PKGS=()
AUR_HW_PKGS=()       # GPU drivers: a failure stops the install
AUR_HW_OPTIONAL=()   # vendor tools: a failure is only reported
REBUILD_INITRAMFS=false

# --- CPU Microcode -----------------------------------------------------------
if grep -q 'GenuineIntel' /proc/cpuinfo 2>/dev/null; then
  log_info "Detected Intel CPU"
  PACMAN_HW_PKGS+=(intel-ucode)
  if has_battery && [[ ! -e /sys/devices/platform/thinkpad_acpi/dytc_lapmode ]]; then
    PACMAN_HW_PKGS+=(thermald)
  fi
elif grep -q 'AuthenticAMD' /proc/cpuinfo 2>/dev/null; then
  log_info "Detected AMD CPU"
  PACMAN_HW_PKGS+=(amd-ucode)
fi

# --- Intel GPU ---------------------------------------------------------------
if has_pci_vendor 0x8086 0x03; then
  HAS_INTEL_GPU=true
  log_info "Detected Intel GPU -> Mesa + Vulkan + VA-API"
  PACMAN_HW_PKGS+=(mesa vulkan-intel intel-media-driver libvpl vpl-gpu-rt)
fi

# Intel SOF audio DSP detection (prevents "Dummy Output" on modern Intel laptops)
if compgen -G "/sys/bus/pci/devices/*" >/dev/null; then
  for dev in /sys/bus/pci/devices/*; do
    [[ -r "$dev/vendor" && -r "$dev/class" ]] || continue
    if [[ "$(<"$dev/vendor")" == "0x8086" && "$(<"$dev/class")" == 0x0401* || "$(<"$dev/class")" == 0x0403* ]]; then
      if [[ -L "$dev/driver" ]] && [[ "$(readlink "$dev/driver")" == *sof* ]]; then
        PACMAN_HW_PKGS+=(sof-firmware)
        break
      fi
    fi
  done
  # On fresh installs before sof-firmware is loaded, Intel laptops with battery usually need it
  if [[ "$HAS_INTEL_GPU" == "true" ]] && has_battery; then
    PACMAN_HW_PKGS+=(sof-firmware)
  fi
fi

# --- AMD GPU -----------------------------------------------------------------
if has_pci_vendor 0x1002 0x03; then
  HAS_AMD_GPU=true
  log_info "Detected AMD GPU -> Mesa + Vulkan + VA-API"
  PACMAN_HW_PKGS+=(mesa vulkan-radeon)
fi

# --- NVIDIA GPU --------------------------------------------------------------
nvidia_has_gsp() {
  # Turing (GTX 16xx / RTX 20xx) and newer support nvidia-open (GSP firmware).
  # Inspect PCI device IDs for vendor 0x10de, class 0x03*.
  # Device IDs >= 0x1e00 (except older 0x1dxx Pascal MX) are Turing+.
  local dev vendor class dev_id id_num
  for dev in /sys/bus/pci/devices/*; do
    [[ -r "$dev/vendor" && -r "$dev/class" && -r "$dev/device" ]] || continue
    vendor=$(<"$dev/vendor")
    class=$(<"$dev/class")
    [[ "${vendor,,}" == "0x10de" && "${class,,}" == 0x03* ]] || continue
    dev_id=$(<"$dev/device")
    id_num=$(( dev_id ))
    if (( id_num >= 0x1e00 )); then
      return 0
    fi
  done
  return 1
}

nvidia_owns_display() {
  # True when NVIDIA is the only GPU or owns an active DRM connector.
  if [[ "$HAS_INTEL_GPU" == "false" && "$HAS_AMD_GPU" == "false" ]]; then
    return 0
  fi
  # A connector's "device" link is the DRM card; the card's "device" link is the PCI device.
  local status_file card_dev vendor
  for status_file in /sys/class/drm/card*-*/status; do
    [[ -r "$status_file" ]] || continue
    [[ "$(<"$status_file")" == "connected" ]] || continue
    card_dev="$(dirname "$status_file")/device/device"
    [[ -r "$card_dev/vendor" ]] || continue
    vendor=$(<"$card_dev/vendor")
    if [[ "${vendor,,}" == "0x10de" ]]; then
      return 0
    fi
  done
  return 1
}

if has_pci_vendor 0x10de 0x03; then
  HAS_NVIDIA_GPU=true
  log_info "Detected NVIDIA GPU"

  # Ensure kernel headers exist for DKMS builds
  if pkg_installed linux && ! pkg_installed linux-headers; then
    PACMAN_HW_PKGS+=(linux-headers)
  fi
  if pkg_installed linux-zen && ! pkg_installed linux-zen-headers; then
    PACMAN_HW_PKGS+=(linux-zen-headers)
  fi
  if pkg_installed linux-lts && ! pkg_installed linux-lts-headers; then
    PACMAN_HW_PKGS+=(linux-lts-headers)
  fi

  if nvidia_has_gsp; then
    NVIDIA_USES_OPEN=true
    log_info "Turing+ NVIDIA GPU detected -> nvidia-open-dkms"
    PACMAN_HW_PKGS+=(nvidia-open-dkms nvidia-utils libva-nvidia-driver egl-wayland)
  else
    log_info "Pre-Turing NVIDIA GPU detected -> nvidia-580xx-dkms (AUR)"
    PACMAN_HW_PKGS+=(egl-wayland)
    AUR_HW_PKGS+=(nvidia-580xx-dkms nvidia-580xx-utils)
  fi

  if nvidia_owns_display; then
    NVIDIA_IS_DISPLAY=true
  fi

  log_info "Configuring NVIDIA DRM modeset and early KMS..."
  sudo mkdir -p /etc/modprobe.d /etc/mkinitcpio.conf.d
  printf 'options nvidia_drm modeset=1 fbdev=1\n' | sudo tee /etc/modprobe.d/nvidia.conf >/dev/null
  printf 'MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)\n' | sudo tee /etc/mkinitcpio.conf.d/nvidia.conf >/dev/null
  REBUILD_INITRAMFS=true
fi

# --- System76 Hardware Auto-Detect -------------------------------------------
IS_SYSTEM76=false
if [[ -r /sys/class/dmi/id/sys_vendor ]] && grep -qi 'system76' /sys/class/dmi/id/sys_vendor; then
  IS_SYSTEM76=true
  log_info "Detected System76 machine -> scheduling System76 drivers & firmware manager"
  if pkg_installed linux && ! pkg_installed linux-headers; then
    PACMAN_HW_PKGS+=(linux-headers)
  fi
  AUR_HW_OPTIONAL+=(system76-driver system76-acpi-dkms system76-dkms-git firmware-manager-git)
fi

# --- SteelSeries Peripheral Auto-Detect (rivalcfg) ---------------------------
HAS_STEELSERIES=false
if has_usb_vendor 1038; then
  HAS_STEELSERIES=true
  log_info "Detected SteelSeries USB device (1038) -> scheduling rivalcfg"
  AUR_HW_OPTIONAL+=(rivalcfg)
fi

# --- Install Detected Hardware Packages --------------------------------------
if (( ${#PACMAN_HW_PKGS[@]} > 0 )); then
  # Deduplicate
  mapfile -t PACMAN_HW_PKGS < <(printf '%s\n' "${PACMAN_HW_PKGS[@]}" | sort -u)
  log_info "Installing hardware packages (pacman): ${PACMAN_HW_PKGS[*]}"
  pacman_install "${PACMAN_HW_PKGS[@]}"
fi

if (( ${#AUR_HW_PKGS[@]} > 0 )); then
  mapfile -t AUR_HW_PKGS < <(printf '%s\n' "${AUR_HW_PKGS[@]}" | sort -u)
  log_info "Installing hardware packages (AUR): ${AUR_HW_PKGS[*]}"
  paru_install "${AUR_HW_PKGS[@]}"
fi

if (( ${#AUR_HW_OPTIONAL[@]} > 0 )); then
  log_info "Installing vendor tools (AUR): ${AUR_HW_OPTIONAL[*]}"
  paru_install_optional "${AUR_HW_OPTIONAL[@]}"
fi

if [[ "$REBUILD_INITRAMFS" == "true" ]]; then
  log_info "Rebuilding initramfs (mkinitcpio -P)..."
  sudo mkinitcpio -P
fi

if [[ "$IS_SYSTEM76" == "true" ]]; then
  log_info "Enabling System76 daemons..."
  sudo systemctl enable system76.service system76-firmware-daemon.service || true
fi

if [[ "$HAS_STEELSERIES" == "true" ]] && command -v rivalcfg &>/dev/null; then
  log_info "Updating rivalcfg udev rules..."
  sudo rivalcfg --update-udev || true
fi

if [[ "$HAS_INTEL_GPU" == "true" ]] && has_battery && pkg_installed thermald; then
  sudo systemctl enable thermald.service || true
fi

# --- Generate Host-Specific Hyprland Hardware Config -------------------------
hypr_env() {
  printf 'hl.env("%s", "%s")\n' "$1" "$2"
}

log_info "Writing ${HYPR_HW_CONF}..."
{
  printf -- '-- Auto-generated by modules/20-hardware.sh — do not commit machine-specific edits.\n'
  printf -- '-- Detected: intel=%s nvidia=%s amd=%s nvidia_open=%s nvidia_display=%s\n\n' \
    "$HAS_INTEL_GPU" "$HAS_NVIDIA_GPU" "$HAS_AMD_GPU" "$NVIDIA_USES_OPEN" "$NVIDIA_IS_DISPLAY"

  if [[ "$HAS_NVIDIA_GPU" == "true" ]]; then
    # Avoid GTK4 Vulkan renderer glitches on NVIDIA
    hypr_env GSK_RENDERER gl
    if [[ "$NVIDIA_USES_OPEN" == "true" ]]; then
      hypr_env NVD_BACKEND direct
    else
      hypr_env NVD_BACKEND egl
    fi
    # Only force NVIDIA VA-API/GLX globally when NVIDIA owns the display.
    # On hybrid Intel+NVIDIA laptops this avoids black video in Chromium browsers.
    if [[ "$NVIDIA_IS_DISPLAY" == "true" ]]; then
      hypr_env LIBVA_DRIVER_NAME nvidia
      hypr_env __GLX_VENDOR_LIBRARY_NAME nvidia
    fi
  elif [[ "$HAS_INTEL_GPU" == "true" ]]; then
    hypr_env LIBVA_DRIVER_NAME iHD
  elif [[ "$HAS_AMD_GPU" == "true" ]]; then
    hypr_env LIBVA_DRIVER_NAME radeonsi
  fi
} > "$HYPR_HW_CONF"

log_info "Hardware setup complete."
