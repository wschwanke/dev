#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
load_config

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

if command -v git-lfs &>/dev/null; then
  git lfs install --skip-repo >/dev/null 2>&1 || true
fi

git_default() {
  git config --global --get "$1" >/dev/null || git config --global "$1" "$2"
}

git_default user.name "${GIT_USER_NAME}"
git_default user.email "${GIT_USER_EMAIL}"
git_default core.editor "nvim"
git_default init.defaultBranch "main"
git_default pull.rebase false
