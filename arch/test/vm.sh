#!/usr/bin/env bash
set -euo pipefail

# Test the full setup in a throwaway VM: LUKS, Btrfs, autologin, and the real desktop.
# QEMU runs inside a rootless podman container, so the host only needs podman and /dev/kvm.

ARCH_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

STATE="${XTM_VM_DIR:-${XDG_CACHE_HOME:-${HOME}/.cache}/xtm-arch-vm}"
IMAGE="localhost/xtm-arch-vm"
NAME="xtm-arch-vm"
VNC_PORT="${XTM_VM_VNC_PORT:-5900}"
MEMORY="${XTM_VM_MEMORY:-8G}"
CPUS="${XTM_VM_CPUS:-$(nproc)}"
ISO_URL="https://geo.mirror.pkgbuild.com/iso/latest"

usage() {
  cat <<'EOF'
Usage: test/vm.sh <command>

  install [args]    Fresh VM: copy this checkout in, run install.sh [args], reboot, check
  check             Check the installed desktop (autologin, services, shell restart)
  sync              Copy this checkout into the running VM again
  start             Start the installed VM (watch it at vnc://127.0.0.1:5900)
  stop              Shut the VM down
  ssh [command]     Open a shell in the VM, or run a command
  screenshot [png]  Save a picture of the VM's desktop
  clean             Delete the VM, its disks, and the container image

User and password in the VM: tester / test
EOF
}

in_container() { podman exec -i "$NAME" "$@"; }

guest() {
  local tty=()
  [[ -t 0 && $# -eq 0 ]] && tty=(-t)
  podman exec -i "${tty[@]}" "$NAME" ssh "${tty[@]}" -q -i /state/ssh_key -p 2222 \
    -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 \
    tester@127.0.0.1 "$@"
}

ensure_container() {
  [[ -w /dev/kvm ]] || { log_error "/dev/kvm is missing or not writable; enable virtualization in the BIOS."; exit 1; }
  mkdir -p "$STATE"
  podman image exists "$IMAGE" || podman build -t "$IMAGE" "${ARCH_ROOT}/test/vm"
  if [[ "$(podman inspect -f '{{.State.Running}}' "$NAME" 2>/dev/null)" != "true" ]]; then
    podman rm -f "$NAME" &>/dev/null || true
    local gpu=()
    [[ -w /dev/dri/renderD128 ]] && gpu=(--device /dev/dri/renderD128)
    podman run -d --name "$NAME" --init --security-opt label=disable --device /dev/kvm "${gpu[@]}" \
      -p "127.0.0.1:${VNC_PORT}:5900" -v "${STATE}:/state" "$IMAGE" >/dev/null
  fi
  [[ -f "${STATE}/ssh_key" ]] || in_container ssh-keygen -q -t ed25519 -N '' -f /state/ssh_key
}

vm_running() { in_container pgrep -x qemu-system-x86 &>/dev/null; }

# Usage: boot_vm <disk> [extra qemu args...]; the serial console is logged to console.log
boot_vm() {
  local disk="$1"
  shift
  local display=(-device virtio-vga -display none)
  if in_container test -w /dev/dri/renderD128; then
    display=(-device virtio-vga-gl -display "egl-headless,rendernode=/dev/dri/renderD128")
  fi
  in_container cp -n /usr/share/edk2/x64/OVMF_VARS.4m.fd /state/vars.fd
  podman exec -d "$NAME" sh -c 'exec "$@" >/state/qemu.log 2>&1' sh qemu-system-x86_64 \
    -machine q35,accel=kvm -cpu host -smp "$CPUS" -m "$MEMORY" \
    -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
    -drive if=pflash,format=raw,file=/state/vars.fd \
    -drive "if=virtio,format=qcow2,file=${disk},discard=unmap" \
    -netdev user,id=net0,hostfwd=tcp:127.0.0.1:2222-:22 -device virtio-net-pci,netdev=net0 \
    -audiodev none,id=snd0 -device intel-hda -device hda-duplex,audiodev=snd0 \
    -device virtio-tablet-pci -device virtio-keyboard-pci -device virtio-rng-pci \
    "${display[@]}" -vnc 0.0.0.0:0 -serial file:/state/console.log "$@"
}

wait_for_ssh() {
  local _
  for _ in {1..90}; do
    guest true &>/dev/null && return 0
    sleep 2
  done
  log_error "The VM did not come up; see ${STATE}/console.log"
  exit 1
}

stop_vm() {
  vm_running || return 0
  guest sudo systemctl poweroff &>/dev/null || true
  local _
  for _ in {1..30}; do
    vm_running || return 0
    sleep 1
  done
  in_container pkill -x qemu-system-x86 || true
  sleep 1
}

# Install plain Arch once; every test starts from a copy-on-write layer over this disk.
build_base() {
  [[ -f "${STATE}/base.qcow2" ]] && return 0
  local iso="${STATE}/archlinux-x86_64.iso" options

  if [[ ! -f "$iso" ]]; then
    log_info "Downloading the Arch ISO..."
    curl -fL -C - -o "${iso}.part" "${ISO_URL}/archlinux-x86_64.iso"
    printf '%s  %s\n' "$(curl -fsSL "${ISO_URL}/sha256sums.txt" | awk '$2 == "archlinux-x86_64.iso" {print $1}')" \
      "${iso}.part" | sha256sum --check --quiet
    mv "${iso}.part" "$iso"
  fi

  log_info "Installing base Arch in the VM (LUKS + Btrfs)..."
  mkdir -p "${STATE}/seed"
  sed "s|@SSH_KEY@|$(<"${STATE}/ssh_key.pub")|" "${ARCH_ROOT}/test/vm/base-install.sh" >"${STATE}/seed/user-data"
  printf 'instance-id: xtm-base\n' >"${STATE}/seed/meta-data"
  in_container xorriso -as mkisofs -quiet -V CIDATA -J -r -o /state/seed.iso /state/seed
  in_container xorriso -osirrox on -indev /state/archlinux-x86_64.iso \
    -extract /arch/boot/x86_64 /state/iso-boot -extract /loader/entries /state/iso-entries &>/dev/null
  options="$(grep -rhoP 'archisobasedir=\S+|archisosearchuuid=\S+' "${STATE}/iso-entries" | sort -u | paste -sd' ')"

  rm -f "${STATE}/console.log" "${STATE}/base.tmp.qcow2"
  in_container qemu-img create -q -f qcow2 /state/base.tmp.qcow2 60G
  boot_vm /state/base.tmp.qcow2 \
    -drive if=none,id=iso,format=raw,readonly=on,file=/state/archlinux-x86_64.iso -device virtio-scsi-pci -device scsi-cd,drive=iso \
    -drive if=none,id=seed,format=raw,readonly=on,file=/state/seed.iso -device scsi-cd,drive=seed \
    -kernel /state/iso-boot/vmlinuz-linux -initrd /state/iso-boot/initramfs-linux.img \
    -append "${options} console=tty0 console=ttyS0,115200 systemd.mask=serial-getty@ttyS0.service" -no-reboot
  sleep 2
  while vm_running; do sleep 3; done

  if ! grep -aq '^XTM_BASE_OK' "${STATE}/console.log"; then
    log_error "Base install failed; see ${STATE}/console.log"
    exit 1
  fi
  mv "${STATE}/base.tmp.qcow2" "${STATE}/base.qcow2"
}

sync_checkout() {
  log_info "Copying this checkout (with uncommitted changes) into the VM..."
  git -C "${ARCH_ROOT}/.." ls-files -z --cached --others --exclude-standard -- arch |
    tar -C "${ARCH_ROOT}/.." --null --ignore-failed-read -T - -cz 2>/dev/null |
    guest 'mkdir -p ~/Personal/dev/new && tar -C ~/Personal/dev/new --warning=no-timestamp -xz && cd ~/Personal/dev &&
      { [[ ! -d arch ]] || mv arch old; } && mv new/arch arch && rm -rf new old'
}

start_vm() {
  [[ -f "${STATE}/run.qcow2" ]] || { log_error "Nothing installed yet; run: test/vm.sh install"; exit 1; }
  vm_running || boot_vm /state/run.qcow2
  wait_for_ssh
  log_info "VM is up. Screen: vnc://127.0.0.1:${VNC_PORT}"
}

cmd_install() {
  local status=0
  build_base
  stop_vm
  rm -f "${STATE}/run.qcow2"
  in_container qemu-img create -q -f qcow2 -b base.qcow2 -F qcow2 /state/run.qcow2
  start_vm
  sync_checkout
  log_info "Running install.sh $* (log: ${STATE}/install.log)"
  guest "bash ~/Personal/dev/arch/install.sh ${*@Q}" 2>&1 | tee "${STATE}/install.log" || status=$?
  (( status == 0 )) || log_warn "install.sh exited with ${status}"
  # The setup turns on a firewall that blocks incoming connections, including ours.
  guest 'sudo ufw allow 22/tcp &>/dev/null' || true
  stop_vm
  start_vm
  cmd_check || status=1
  return "$status"
}

cmd_check() { guest bash -s <"${ARCH_ROOT}/test/vm/check-desktop.sh"; }

cmd_screenshot() {
  local out="${1:-${STATE}/screenshot.png}"
  guest 'systemd-run --user --quiet --wait --pipe --collect grim -' >"$out"
  log_info "Saved ${out}"
}

command="${1:-}"
[[ $# -gt 0 ]] && shift
case "$command" in
  install) ensure_container; cmd_install "$@" ;;
  check) ensure_container; start_vm; cmd_check ;;
  sync) ensure_container; sync_checkout ;;
  start) ensure_container; start_vm ;;
  stop) ensure_container; stop_vm ;;
  ssh) guest "$@" ;;
  screenshot) cmd_screenshot "$@" ;;
  clean)
    podman rm -f "$NAME" &>/dev/null || true
    podman rmi "$IMAGE" &>/dev/null || true
    rm -rf "$STATE"
    ;;
  *) usage; [[ -z "$command" || "$command" == "-h" || "$command" == "--help" ]] || exit 1 ;;
esac
