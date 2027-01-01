# Per-machine settings

Create `hosts/<hostname>/` (the name `uname -n` prints) to change the setup on one machine. Every file is optional:

- `hypr.lua`: monitors, scaling, workspace rules, or any other Hyprland setting. Loads last, so it wins over the shared config.
- `packages.txt`: extra packages from the Arch repos
- `aur.txt`: extra AUR packages
- `config.sh`: overrides for `config.env`, such as `ENABLE_AUTOLOGIN=false`

`example/` holds a dual-4K desktop layout. To use it:

```bash
cp -r hosts/example "hosts/$(uname -n)"
./install.sh --only=packages,services,stow
```

Changes to `hypr.lua` apply as soon as you save it.
