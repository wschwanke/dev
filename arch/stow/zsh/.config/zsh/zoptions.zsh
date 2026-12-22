# Zsh options, completion, history, and keybindings (ported from omarchy-zsh)

bindkey -e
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

# Arrow keys: prefix-matching history search
bindkey "^[[A" history-search-backward
bindkey "^[[B" history-search-forward
bindkey "^[[C" forward-char
bindkey "^[[D" backward-char
bindkey "^[[3~" delete-char
bindkey "^[[H" beginning-of-line
bindkey "^[[F" end-of-line
