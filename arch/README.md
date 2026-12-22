# Arch Linux Setup

Modular, bloat-free Arch Linux + Hyprland + custom **Everforest Hollow** Quickshell setup with automatic hardware detection (Intel/NVIDIA/AMD GPU, System76, SteelSeries `rivalcfg`), GNU Stow dotfiles (including your Neovim config), and a shared JSON color theme engine.

## Fresh Arch Install Bootstrap

From a fresh base Arch Linux install (with LUKS encryption + your user in `wheel`):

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
./install.sh --check              # Read-only hardware, package, Stow & service check
./install.sh --list               # List ordered setup modules
./install.sh --only=hardware,stow # Run specific modules
./install.sh --skip=odin          # Skip long source builds
```

Review [config.env](config.env) to tweak defaults (`DEFAULT_THEME`, `ENABLE_AUTOLOGIN`, `NVIM_CONFIG_REPO`, git identity).

## Shared Color Theme Engine

The active palette lives at `~/.config/theme/current.json`.

```bash
theme-apply --list
theme-apply everforest
theme-apply everforest-light
theme-apply gruvbox-material
theme-apply catppuccin-mocha
theme-apply /path/to/custom.json
theme-apply --reload              # Re-render after editing current.json
```

`theme-apply` updates and live-reloads:
- **Quickshell** (live-watches `~/.config/theme/current.json` via `FileView`, plus live preset & accent picker in `Settings -> Appearance`)
- **Hyprland** (`~/.config/theme/generated/hyprland.conf` + `hyprctl reload`)
- **Wallpaper** (renders & rasterizes themed Forest Ridges SVG to `~/.config/theme/generated/wallpaper.png` and updates `hyprpaper`)
- **Ghostty** (`~/.config/theme/generated/ghostty.conf` + `SIGUSR2`)
- **GTK 3/4 & CSS** (`~/.config/theme/generated/colors.css` + `gtk-3.0`/`gtk-4.0` imports)
- **Starship** (`~/.config/starship.toml`)
- **Yazi** (`~/.config/yazi/theme.toml`)
- **Neovim** (`lua/config/settings.lua` reads `nvimTheme` & `mode` from `current.json`, plus `~/.config/theme/generated/nvim-palette.lua`)

## Hollow Quickshell Highlights & Keybindings

- `Super + Space` — Launcher (`= math`, `> shell cmd`, `? web search`, or apps)
- `Super + Tab` — Workspace overview & window switcher
- `Super + Shift + V` — Clipboard history (`cliphist`)
- `Super + Shift + S` — Screenshot capture bar (Region / Full screen / 3s delay)
- `Super + W` — Wallpaper picker
- `Super + ,` — Settings (Appearance, Network, Sound, Bluetooth, Power, Display, Notifications, Keyboard, Date & time)
- `Super + Shift + N` — Notification center
- `Super + Shift + /` — Shortcut cheat sheet
- `Super + Esc` — Session menu (Lock, Suspend, Log out, Reboot, Shut down)
- Built-in Hollow **Polkit** authentication prompt, **Focus Timer + To-Do** drawer, **System Monitor**, **Calendar + MPRIS media player**, and bottom **Volume/Brightness OSD**.

Preview live on Hyprland before stowing:

```bash
quickshell -p ~/Personal/dev/arch/stow/quickshell/.config/quickshell
```

## Updating Odin & OLS

`modules/40-odin.sh` clones and builds `odin-lang/Odin` and `DanielGavin/ols` (+ `odinfmt`) into `~/.local/share/{odin,ols}`, automatically picking the highest Arch `llvmXX` package supported by Odin's `build_odin.sh`. Rebuild anytime with:

```bash
update-odin
```

## Isolated Web Apps (Teams & WhatsApp)

`modules/80-webapps.sh` creates isolated Helium PWA desktop launchers (`Teams - Werx`, `Teams - HillCountry Devs`, `WhatsApp`), each with its own profile directory and window class. Add more anytime with:

```bash
webapp-install <id> "<Display Name>" "<URL>" "[icon-url]"
```
