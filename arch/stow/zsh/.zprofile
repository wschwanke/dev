export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" && "${XDG_VTNR:-0}" -eq 1 ]]; then
  if command -v uwsm &>/dev/null && uwsm check may-start; then
    exec uwsm start hyprland.desktop
  fi
fi
