export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$HOME/.cargo/bin:$HOME/.config/emacs/bin:$PATH"

if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" && "${XDG_VTNR:-0}" -eq 1 ]]; then
  if command -v uwsm &>/dev/null && uwsm check may-start; then
    exec uwsm start hyprland.desktop
  fi
fi
