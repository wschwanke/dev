#!/usr/bin/env bash
set -euo pipefail

# Configure system services, zram, UFW firewall, and LUKS TTY1 autologin.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
# shellcheck source=../config.env
source "${ARCH_ROOT}/config.env"

# --- System Services ---------------------------------------------------------
SYSTEM_SERVICES=(
  NetworkManager.service
  systemd-resolved.service
  bluetooth.service
  avahi-daemon.service
  power-profiles-daemon.service
  systemd-oomd.service
  paccache.timer
  linux-modules-cleanup.service
)

log_info "Enabling core systemd services..."
for svc in "${SYSTEM_SERVICES[@]}"; do
  if systemctl list-unit-files "$svc" &>/dev/null; then
    sudo systemctl enable "$svc"
  else
    log_warn "Unit not found, skipping: ${svc}"
  fi
done

# Don't block boot waiting for Wi-Fi/DHCP association
sudo systemctl mask NetworkManager-wait-online.service || true

# --- ZRAM (compressed RAM swap) ----------------------------------------------
log_info "Configuring zram-generator..."
sudo mkdir -p /etc/systemd
sudo tee /etc/systemd/zram-generator.conf >/dev/null <<'EOF'
[zram0]
zram-size = min(ram / 2, 16384)
compression-algorithm = zstd
swap-priority = 100
EOF

# --- UFW Firewall ------------------------------------------------------------
if command -v ufw &>/dev/null; then
  log_info "Configuring UFW firewall (deny incoming, allow outgoing)..."
  sudo ufw default deny incoming
  sudo ufw default allow outgoing
  sudo sed -i 's/^ENABLED=.*/ENABLED=yes/' /etc/ufw/ufw.conf
  sudo systemctl enable ufw.service
fi

# --- TTY1 Autologin (for LUKS boot -> uwsm Hyprland) -------------------------
if [[ "${ENABLE_AUTOLOGIN:-true}" == "true" ]] && ! root_is_encrypted; then
  log_warn "Root filesystem is not LUKS-encrypted; skipping TTY1 autologin."
elif [[ "${ENABLE_AUTOLOGIN:-true}" == "true" ]]; then
  log_info "Configuring TTY1 autologin for ${USER}..."
  sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
  sudo tee /etc/systemd/system/getty@tty1.service.d/autologin.conf >/dev/null <<EOF
[Service]
ExecStart=
ExecStart=-/sbin/agetty -o '-p -f -- \\\\u' --noclear --autologin ${USER} %I \$TERM
EOF
fi

# --- User Services (best-effort; skipped cleanly if no user dbus) ------------
if systemctl --user status &>/dev/null; then
  log_info "Enabling systemd user units..."
  for usvc in gnome-keyring-daemon.socket podman.socket pipewire.socket pipewire-pulse.socket wireplumber.service; do
    if systemctl --user list-unit-files "$usvc" &>/dev/null; then
      systemctl --user enable "$usvc" || true
    fi
  done
else
  log_warn "User systemd session not active; user sockets will start on next login."
fi

log_info "Service configuration complete."
