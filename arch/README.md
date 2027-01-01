# Arch Linux Setup

## Initial setup

1. Install Arch with an encrypted disk, a Btrfs root, networking, and a user who can use `sudo`.
2. Log in as that user and run:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/wschwanke/dev/main/arch/bootstrap.sh | bash
   ```

   This clones the repo to `~/Personal/dev` and installs everything. If it stops, it prints the command to resume.
3. Reboot. Hyprland starts by itself. Without disk encryption, log in on the first console and it starts from there.

To change settings before installing, clone the repo to `~/Personal/dev`, edit `arch/config.env`, then run `arch/install.sh`. For monitors and other settings for one machine, see [hosts/README.md](hosts/README.md).

## Running

`Super + Space` opens the launcher, `Super + Return` opens Herdr, and `Super + /` lists every shortcut.

```bash
xtm-doctor                     # Check that everything is installed and linked
xtm-update                     # Update everything
xtm-rollback                   # List snapshots; add a number to go back to one
xtm-theme-apply --list         # List themes; pass a name to switch
~/Personal/dev/arch/install.sh # Run the setup again, such as after pulling changes
```
