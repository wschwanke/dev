# Shell aliases & helper functions

# File listing (eza)
if command -v eza &>/dev/null; then
  alias ls='eza -lh --group-directories-first --icons=auto'
  alias lsa='ls -a'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
fi

# Fuzzy finder
alias ff="fzf --preview 'bat --style=numbers --color=always {}'"
alias eff='$EDITOR "$(ff)"'

# Zoxide-backed cd
if command -v zoxide &>/dev/null; then
  alias cd="zd"
  zd() {
    if (( $# == 0 )); then
      builtin cd ~ || return
    elif [[ -d "$1" ]]; then
      builtin cd "$1" || return
    else
      if ! z "$@"; then
        echo "Error: Directory not found"
        return 1
      fi
      printf "\U000F17A9 "
      pwd
    fi
  }
fi

# Yazi wrapper that changes cwd on exit
if command -v yazi &>/dev/null; then
  y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
      builtin cd -- "$cwd" || return
    fi
    rm -f -- "$tmp"
  }
fi

open() (
  xdg-open "$@" >/dev/null 2>&1 &
)

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Editor & tools
n() { if (( $# == 0 )); then command nvim .; else command nvim "$@"; fi; }
alias lg='lazygit'
alias t='tmux attach || tmux new -s Work'

# Git helpers & aliases
_git_main_branch() {
  git rev-parse --git-dir &>/dev/null || return
  local ref
  for ref in refs/heads/main refs/heads/master; do
    if git show-ref -q --verify "$ref"; then
      echo "${ref#refs/heads/}"
      return
    fi
  done
  echo main
}

_git_develop_branch() {
  git rev-parse --git-dir &>/dev/null || return
  local ref
  for ref in refs/heads/develop refs/heads/dev; do
    if git show-ref -q --verify "$ref"; then
      echo "${ref#refs/heads/}"
      return
    fi
  done
  echo develop
}

alias g='git'
alias ga='git add'
alias gaa='git add --all'
alias gau='git add --update'
alias gb='git branch'
alias gba='git branch --all'
alias gbd='git branch --delete'
alias gc='git commit --verbose'
alias gca='git commit --verbose --all'
alias gcmsg='git commit --message'
alias gco='git checkout'
alias gcob='git checkout -b'
alias gcd='git checkout "$(_git_develop_branch)"'
alias gcm='git checkout "$(_git_main_branch)"'
alias gcp='git cherry-pick'
alias gcpa='git cherry-pick --abort'
alias gcpc='git cherry-pick --continue'
alias gd='git diff'
alias gds='git diff --staged'
alias gf='git fetch'
alias gfa='git fetch --all --tags --prune --jobs=10'
alias gfo='git fetch origin'
alias gl='git log --stat'
alias gm='git merge'
alias gma='git merge --abort'
alias gmc='git merge --continue'
alias gpl='git pull'
alias ggp='git push origin "$(git branch --show-current)"'
alias gpf='git push --force-with-lease'
alias gst='git status'
