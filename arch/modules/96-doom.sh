#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

DOOM_DIR="${HOME}/.config/emacs"
export PATH="${HOME}/.local/bin:${HOME}/.local/share/mise/shims:${HOME}/.cargo/bin:${DOOM_DIR}/bin:${PATH}"

if [[ -e "${HOME}/.emacs.d" ]]; then
  log_error "${HOME}/.emacs.d exists and shadows ${DOOM_DIR}. Move it away first."
  exit 1
fi

if [[ ! -x "${DOOM_DIR}/bin/doom" ]]; then
  if [[ -e "$DOOM_DIR" ]]; then
    log_error "${DOOM_DIR} already exists and isn't Doom Emacs. Move it away first."
    exit 1
  fi
  log_info "Cloning Doom Emacs into ${DOOM_DIR}..."
  git clone --depth 1 https://github.com/doomemacs/core.git "$DOOM_DIR"
  log_info "Installing Doom packages (about 10 minutes the first time)..."
  "${DOOM_DIR}/bin/doom" install --force --no-config
else
  log_info "Syncing Doom Emacs configuration and environment..."
  "${DOOM_DIR}/bin/doom" env
  "${DOOM_DIR}/bin/doom" sync --force
fi
