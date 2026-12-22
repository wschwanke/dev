# Interactive zsh entrypoint (Omarchy-inspired modular layout)
[[ $- != *i* ]] && return

ZSH_CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"

[[ -f "${ZSH_CONF_DIR}/envs.zsh" ]]        && source "${ZSH_CONF_DIR}/envs.zsh"
[[ -f "${ZSH_CONF_DIR}/zoptions.zsh" ]]    && source "${ZSH_CONF_DIR}/zoptions.zsh"
[[ -f "${ZSH_CONF_DIR}/inits.zsh" ]]       && source "${ZSH_CONF_DIR}/inits.zsh"
[[ -f "${ZSH_CONF_DIR}/aliases.zsh" ]]     && source "${ZSH_CONF_DIR}/aliases.zsh"
[[ -f "${ZSH_CONF_DIR}/completions.zsh" ]] && source "${ZSH_CONF_DIR}/completions.zsh"

# Optional machine-local overrides (untracked)
[[ -f "${HOME}/.zshrc.local" ]] && source "${HOME}/.zshrc.local"

# Plugins (syntax highlighting MUST be sourced last so it wraps all ZLE widgets)
[[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

[[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
