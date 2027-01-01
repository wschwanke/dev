export EDITOR="nvim"
export VISUAL="nvim"
export SUDO_EDITOR="nvim"
export BAT_THEME="ansi"
export MANROFFOPT="-c"
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml,$HOME/.config/theme/generated/lazygit.yml"

typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/.cargo/bin"
  "$HOME/.config/emacs/bin"
  $path
)
export PATH
