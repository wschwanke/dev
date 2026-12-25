-- Autostart session helpers (runs once, not on config reload)

hl.on("hyprland.start", function()
  -- Polkit auth is handled natively by Quickshell's PolkitOverlay.qml.
  -- If running Hyprland without Quickshell, start hyprpolkitagent.service instead.
  hl.exec_cmd("uwsm app -- quickshell")
  hl.exec_cmd("uwsm app -- wl-clip-persist --clipboard regular")
  hl.exec_cmd("uwsm app -- wl-paste --type text --watch cliphist store")
  hl.exec_cmd("uwsm app -- wl-paste --type image --watch cliphist store")
  hl.exec_cmd("uwsm app -- hypridle")
  hl.exec_cmd("uwsm app -- hyprpaper")
  hl.exec_cmd("uwsm app -- udiskie --smart-tray")
  hl.exec_cmd("gnome-keyring-daemon --start --components=secrets,pkcs11")
end)
