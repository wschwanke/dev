#!/usr/bin/env bash
set -uo pipefail

export XDG_RUNTIME_DIR="/run/user/${UID}"
export PATH="${HOME}/.local/bin:${PATH}"
FAILED=0

check() {
  local name="$1" _
  shift
  for _ in {1..30}; do
    if "$@" &>/dev/null; then
      echo "pass  ${name}"
      return
    fi
    sleep 1
  done
  echo "FAIL  ${name}"
  FAILED=1
}

in_session() { systemd-run --user --quiet --wait --pipe --collect "$@"; }
active() { systemctl --user is-active --quiet "$1"; }
bar_visible() { grep -q hollow-topbar <<<"$(in_session hyprctl layers)"; }
bar_space_reserved() { [[ "$(in_session hyprctl monitors -j | jq -c '.[0].reserved')" == "[10,32,10,10]" ]]; }
no_config_errors() { [[ -z "$(in_session hyprctl configerrors | grep -v 'no errors')" ]]; }
shell_restarted() { [[ "$(systemctl --user show -P MainPID quickshell.service)" != "$1" ]] && bar_visible; }
shell_has_theme_env() {
  local main_pid
  main_pid="$(systemctl --user show -P MainPID quickshell.service)"
  [[ -n "$main_pid" && "$main_pid" != "0" ]] &&
    grep -qz '^QT_QPA_PLATFORMTHEME=qt6ct$' "/proc/${main_pid}/environ"
}
pacman_makes_snapshots() {
  sudo pacman -S --noconfirm less
  [[ "$(sudo snapper -c root list --columns type)" == *pre*post* ]]
}

check "encrypted Btrfs root" bash -c 'lsblk -nso TYPE "$(findmnt -nvo SOURCE /)" | grep -qx crypt && [[ "$(findmnt -no FSTYPE /)" == btrfs ]]'
check "automatic login into Hyprland" pgrep -x Hyprland
check "graphical session" active graphical-session.target
for unit in quickshell hypridle hyprpaper wl-clip-persist cliphist@text cliphist@image udiskie; do
  check "service: ${unit}" active "${unit}.service"
done
check "top bar on screen" bar_visible
check "windows don't sit under the bar" bar_space_reserved
check "no Hyprland config errors" no_config_errors
check "theme variables reach the shell" shell_has_theme_env

pid="$(systemctl --user show -P MainPID quickshell.service)"
if [[ -n "$pid" && "$pid" != "0" ]]; then
  kill -SEGV "$pid"
  sleep 2
fi
check "shell restarts after a crash" shell_restarted "$pid"
check "snapshots around package changes" pacman_makes_snapshots
check "firewall" bash -c 'sudo ufw status | grep -q "Status: active"'

echo
xtm-doctor 2>&1 | grep -E 'warn' || true
exit "$FAILED"
