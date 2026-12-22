# Arch Linux Setup

Modular, bloat-free Arch Linux + Hyprland + Quickshell setup with automatic hardware detection (Intel/NVIDIA/AMD GPU, System76, SteelSeries `rivalcfg`), GNU Stow dotfiles, and a shared JSON color theme system.

## Quick Start

1. Review [config.env](config.env) (set `NVIM_CONFIG_REPO` if your Neovim config lives in a separate git repo, or place it in `stow/nvim/.config/nvim/`).
2. Run the installer as your regular user:

```bash
./install.sh
```

Run individual modules anytime:

```bash
./install.sh --list
./install.sh --only=hardware,stow
./install.sh --skip=odin
```

## Shared Color Theme Engine

The active palette lives at `~/.config/theme/current.json`.

- Switch presets:
  ```bash
  theme-apply --list
  theme-apply everforest
  theme-apply catppuccin-mocha
  ```
- Apply a custom JSON file:
  ```bash
  theme-apply /path/to/my-theme.json
  ```
- Edit `~/.config/theme/current.json` directly (e.g. from a Quickshell Appearance panel) and re-render all app configs + live reload:
  ```bash
  theme-apply --reload
  ```

`theme-apply` renders:
- `~/.config/theme/generated/hyprland.conf` (reloads Hyprland)
- `~/.config/theme/generated/ghostty.conf` (signals Ghostty `SIGUSR2`)
- `~/.config/theme/generated/colors.css` + GTK 3/4 `colors.css`
- `~/.config/starship.toml`
- `~/.config/yazi/theme.toml`
- `~/.config/theme/generated/nvim-palette.lua`
- Quickshell reads `~/.config/theme/current.json` directly via `Theme.qml` (`FileView`) for instant live updates.

## Updating Odin & OLS

Odin and OLS (+ `odinfmt`) are cloned and built from GitHub into `~/.local/share/{odin,ols}` and symlinked into `~/.local/bin/`. Rebuild anytime with:

```bash
update-odin
```

## Isolated Web Apps (Teams & WhatsApp)

`modules/80-webapps.sh` creates isolated Helium PWA desktop launchers (`Teams - Werx`, `Teams - HillCountry Devs`, `WhatsApp`), each with its own profile directory and window class. Add more anytime with:

```bash
webapp-install <id> "<Display Name>" "<URL>" "[icon-url]"
```
