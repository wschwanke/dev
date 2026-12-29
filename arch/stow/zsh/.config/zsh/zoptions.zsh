# Zsh options, completion, history, and keybindings (ported from omarchy-zsh)

# Vi mode. KEYTIMEOUT is in 10ms units; the default (40) makes Esc lag.
bindkey -v
KEYTIMEOUT=5
setopt COMBINING_CHARS

# History
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=32768
SAVEHIST=32768
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# Completion behavior
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END
unsetopt MENU_COMPLETE
unsetopt BASH_AUTO_LIST
setopt AUTO_LIST
setopt LIST_AMBIGUOUS
setopt AUTO_MENU

# Directory navigation
setopt AUTO_CD
setopt CHASE_LINKS

# Initialize completion system
autoload -Uz compinit
compinit -i
zmodload zsh/complist

# Case-insensitive & substring completion with highlighted menu
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=* l:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-prompt ''
zstyle ':completion:*' select-prompt ''
zstyle ':completion:*' match-hidden-files off
zstyle -d ':completion:*' file-list

if [[ -z "${LS_COLORS:-}" ]] && (( $+commands[dircolors] )); then
  eval "$(dircolors -b)"
fi
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Navigation keys in both insert and normal mode.
# Up/Down do prefix-matching history search.
for keymap in viins vicmd; do
  bindkey -M "$keymap" "^[[A" history-search-backward
  bindkey -M "$keymap" "^[[B" history-search-forward
  bindkey -M "$keymap" "^[[C" forward-char
  bindkey -M "$keymap" "^[[D" backward-char
  bindkey -M "$keymap" "^[[3~" delete-char
  bindkey -M "$keymap" "^[[H" beginning-of-line
  bindkey -M "$keymap" "^[[F" end-of-line
done
unset keymap

# Let insert mode delete past where it was entered, like nvim's backspace=start
bindkey -M viins "^?" backward-delete-char
bindkey -M viins "^H" backward-delete-char
bindkey -M viins "^W" backward-kill-word
bindkey -M viins "^U" backward-kill-line
