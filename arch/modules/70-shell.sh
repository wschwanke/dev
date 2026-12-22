#!/usr/bin/env bash
set -euo pipefail

# Set zsh as the default shell and configure Git defaults.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
# shellcheck source=../config.env
source "${ARCH_ROOT}/config.env"

ZSH_BIN="$(command -v zsh || true)"
if [[ -n "$ZSH_BIN" ]]; then
  CURRENT_SHELL="$(getent passwd "$USER" | cut -d: -f7)"
  if [[ "$CURRENT_SHELL" != "$ZSH_BIN" ]]; then
    log_info "Changing login shell for ${USER} to ${ZSH_BIN}..."
    sudo chsh -s "$ZSH_BIN" "$USER"
  else
    log_info "Default shell is already ${ZSH_BIN}."
  fi
else
  log_warn "zsh not found; skipping chsh."
fi

# Initialize Git LFS if installed
if command -v git-lfs &>/dev/null; then
  git lfs install --skip-repo >/dev/null 2>&1 || true
fi

# Configure git identity only if ~/.gitconfig isn't already managed/populated
if [[ ! -e "${HOME}/.gitconfig" ]]; then
  git config --global user.name "${GIT_USER_NAME}"
  git config --global user.email "${GIT_USER_EMAIL}"
  git config --global core.editor "nvim"
  git config --global init.defaultBranch "main"
  git config --global pull.rebase false
fi
