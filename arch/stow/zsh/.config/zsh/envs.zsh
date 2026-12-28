# Environment variables for interactive shells

export EDITOR="nvim"
export VISUAL="nvim"
export SUDO_EDITOR="nvim"
export BAT_THEME="ansi"
export MANROFFOPT="-c"
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml,$HOME/.config/theme/generated/lazygit.yml"

# Ensure user bins & Rust/Cargo binaries are on PATH
typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/.cargo/bin"
  $path
)
export PATH
