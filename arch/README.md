# Arch Linux Setup

Modular, bloat-free Arch Linux + Hyprland + custom **Everforest Hollow** Quickshell setup with automatic hardware detection (Intel/NVIDIA/AMD GPU, System76, SteelSeries `rivalcfg`), GNU Stow dotfiles (including your Neovim config), and a shared JSON color theme engine.

## Fresh Arch Install Bootstrap

From a fresh base Arch Linux install (with LUKS encryption + your user in `wheel`). Without LUKS, TTY autologin and the unlocked keyring are skipped:

```bash
curl -fsSL https://raw.githubusercontent.com/wschwanke/dev/main/arch/bootstrap.sh | bash
```

Or from an existing checkout:

```bash
cd ~/Personal/dev/arch
./install.sh
```

Useful flags:

```bash
./install.sh --check              # Read-only hardware, package, Stow & service check (xtm-doctor)
./install.sh --list               # List ordered setup modules
./install.sh --only=hardware,stow # Run specific modules
./install.sh --skip=odin          # Skip long source builds
./install.sh --from=services      # Resume at a module after a failure
```

A broken AUR package, or a failure in `odin`, `runtimes`, `webapps` or `snapshots`, doesn't stop the install; it's listed at the end with the command to retry it. Any other failure stops and prints the `--from` command to resume.

Review [config.env](config.env) to tweak defaults (`DEFAULT_THEME`, `ENABLE_AUTOLOGIN`, `NVIM_CONFIG_REPO`, git identity).

## Per-Machine Settings

`hosts/<hostname>/` holds monitor layouts, extra packages, and config overrides for one machine. See [hosts/README.md](hosts/README.md).

## Updates & Rollback

```bash
xtm-update            # Arch, AUR, mise, Rust, and firmware updates, then xtm-doctor
xtm-rollback          # List snapshots
xtm-rollback 42       # Put system files back to snapshot 42, then reboot
```

With a Btrfs root, `modules/92-snapshots.sh` sets up snapper to record the system before and after every pacman or paru run. `/home` must be its own subvolume (the Arch installer's default), and is never rolled back.

## Testing

```bash
test/check.sh             # Seconds: scripts, package names, themes, Hyprland config, systemd units
test/container.sh         # Real install in a throwaway container (no boot or desktop)
test/vm.sh install        # Real install in a VM with LUKS + Btrfs, then reboot into the desktop and check it
test/vm.sh                # Other VM commands: start, ssh, screenshot, stop, clean
```

The container and VM tests need only rootless podman (and `/dev/kvm` for the VM). The VM keeps its disks in `~/.cache/xtm-arch-vm`; `test/vm.sh clean` deletes them. GitHub Actions runs `test/check.sh` on every push that touches `arch/`.

## Shared Color Theme Engine

The active palette lives at `~/.config/theme/current.json`. Re-running `install.sh` keeps it.

```bash
xtm-theme-apply --list
xtm-theme-apply everforest
xtm-theme-apply everforest-light
xtm-theme-apply gruvbox-material
xtm-theme-apply catppuccin-mocha
xtm-theme-apply /path/to/custom.json
xtm-theme-apply --reload          # Re-render after editing current.json
```

`xtm-theme-apply` updates and live-reloads:
- **Quickshell** (live-watches `~/.config/theme/current.json` via `FileView`, plus live preset & accent picker in `Settings -> Appearance`)
- **Hyprland** (`~/.config/theme/generated/hyprland.lua` + `hyprctl reload`) and **hyprlock** (`~/.config/theme/generated/hyprlock.conf`)
- **Wallpaper** (renders & rasterizes themed Forest Ridges SVG to `~/.config/theme/generated/wallpaper.png` and updates `hyprpaper`)
- **Ghostty** (`~/.config/theme/generated/ghostty.conf` + `SIGUSR2`)
- **GTK 3/4 & CSS** (`~/.config/theme/generated/colors.css` + `gtk-3.0`/`gtk-4.0` imports)
- **Starship** (`~/.config/starship.toml`)
- **Yazi** (`~/.config/yazi/theme.toml`)
- **btop** (`~/.config/btop/themes/xtm.theme`) and **lazygit** (`~/.config/theme/generated/lazygit.yml`)
- **Neovim** (`lua/config/settings.lua` reads `nvimTheme` & `mode` from `current.json`, plus `~/.config/theme/generated/nvim-palette.lua`)

## Hyprland Config

Hyprland 0.57+ only reads Lua, so `stow/hypr` holds `hyprland.lua` plus one module per topic. `modules/20-hardware.sh` writes GPU variables to `~/.config/hypr/hardware.lua`. Check edits with `hyprland --verify-config`. hyprlock, hypridle and hyprpaper still use `.conf` files.

Quickshell, hypridle, hyprpaper, udiskie, the clipboard helpers and the power profile switcher run as systemd user services (`stow/systemd`), so they restart after a crash. `hypr/autostart.lua` starts them together through `xtm-desktop.target`. See their logs with `journalctl --user -u quickshell`.

## Hollow Quickshell Highlights & Keybindings

- `Super + Space` — Launcher (`= math`, `> shell cmd`, `? web search`, or apps)
- `Super + Tab` — Workspace overview & window switcher
- `Super + Shift + V` — Clipboard history (`cliphist`)
- `Super + Shift + S` — Screenshot and screen recording bar (Region / Full screen / 3s delay / Sound). Recordings go to `~/Videos/Recordings`; click the red timer in the top bar to stop.
- `Super + W` — Wallpaper picker
- `Super + ,` — Settings (Appearance, Network, Sound, Bluetooth, Power, Display, Notifications, Keyboard, Date & time)
- `Super + N` — Notification center
- `Super + /` — Shortcut cheat sheet, built from the live Hyprland binds
- `Super + Return` — Herdr, or a Ghostty terminal if Herdr isn't installed; `Super + Alt + Return` opens a Ghostty terminal
- `Super + Shift + letter` — Open an app, on Omarchy's keys where it has one: `B` browser, `F` files, `T` system monitor, `/` 1Password, `D` Discord. `Super + Shift + Alt + B` opens Zen.
- `Super + Ctrl + L` — Lock screen
- `Super + Esc` — Session menu (Lock, Suspend, Log out, Reboot, Shut down)
- Built-in Hollow **Polkit** authentication prompt, **Focus Timer + To-Do** drawer, **System Monitor**, **Calendar + MPRIS media player**, and bottom **Volume/Brightness OSD**.

Preview live on Hyprland before stowing:

```bash
quickshell -p ~/Personal/dev/arch/stow/quickshell/.config/quickshell
```

## Updating Odin & OLS

`modules/40-odin.sh` clones and builds `odin-lang/Odin` and `DanielGavin/ols` (+ `odinfmt`) into `~/.local/share/{odin,ols}`, automatically picking the highest Arch `llvmXX` package supported by Odin's `build_odin.sh`. Rebuild anytime with:

```bash
xtm-update-odin
```

## Isolated Web Apps & Helpers (`xtm-*`)

All helper scripts in `bin/xtm-*` are symlinked into `~/.local/bin/`:

- `xtm-theme-apply` — switch themes or re-render templates from `~/.config/theme/current.json`
- `xtm-update` / `xtm-rollback` — update everything, or undo an update
- `xtm-terminal` — open Herdr, or Ghostty if Herdr isn't installed
- `xtm-record region|screen [--audio] | stop` — screen recording
- `xtm-power-profile` — background service on laptops: performance when plugged in, power saver on battery
- `xtm-doctor` — read-only hardware, package, Stow, and service check
- `xtm-update-odin` — pull & rebuild Odin, OLS, and `odinfmt` from GitHub
- `xtm-webapp-install <id> "<Name>" "<URL>" "[icon-url]"` — add isolated Helium PWAs (Teams Werx, Teams HillCountry Devs, WhatsApp, and Claude are created by `modules/80-webapps.sh`)
- `xtm-add-keys` — load `~/.ssh/{azure,github,digital-ocean}` into `ssh-agent`
- `xtm-aoh-open [--staging]` — open Art of Hospitality local or staging URLs in Helium
