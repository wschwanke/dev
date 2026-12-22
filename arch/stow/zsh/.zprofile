# Login shell profile — runs once on TTY1 login before Hyprland starts.

export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# Auto-start Hyprland via UWSM on TTY1 (designed for LUKS + TTY1 autologin)
if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" && "${XDG_VTNR:-0}" -eq 1 ]]; then
  if command -v uwsm &>/dev/null && uwsm check may-start; then
    exec uwsm start hyprland.desktop
  fi
fi
