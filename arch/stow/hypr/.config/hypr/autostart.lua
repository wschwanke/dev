-- Start the desktop once per session (not on config reload).
-- Quickshell, hypridle, hyprpaper, and the clipboard helpers are systemd user services, so they
-- restart after a crash and log to the journal (journalctl --user -u quickshell).

-- Services don't inherit Hyprland's environment, so these are exported to systemd first.
local session_env = {
  "HYPRLAND_INSTANCE_SIGNATURE",
  "XCURSOR_SIZE", "HYPRCURSOR_SIZE",
  "GDK_BACKEND", "GDK_SCALE", "GSK_RENDERER",
  "QT_QPA_PLATFORM", "QT_QPA_PLATFORMTHEME",
  "MOZ_ENABLE_WAYLAND", "ELECTRON_OZONE_PLATFORM_HINT", "OZONE_PLATFORM",
  "XDG_SESSION_TYPE", "XDG_CURRENT_DESKTOP", "XDG_SESSION_DESKTOP",
  "TERMINAL", "EDITOR",
  "LIBVA_DRIVER_NAME", "NVD_BACKEND", "__GLX_VENDOR_LIBRARY_NAME",
}

hl.on("hyprland.start", function()
  hl.exec_cmd("uwsm finalize " .. table.concat(session_env, " ") .. "; systemctl --user start xtm-desktop.target")
  hl.exec_cmd("gnome-keyring-daemon --start --components=secrets,pkcs11")
end)
