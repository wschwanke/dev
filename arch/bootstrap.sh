#!/usr/bin/env bash
set -euo pipefail

# Fresh Arch Linux one-command bootstrapper.
# Usage (from a freshly installed Arch Linux base system):
#   curl -fsSL https://raw.githubusercontent.com/wschwanke/dev/main/arch/bootstrap.sh | bash

REPO_URL="${DEV_REPO_URL:-https://github.com/wschwanke/dev.git}"
TARGET_DIR="${DEV_TARGET_DIR:-${HOME}/Personal/dev}"

if [[ $EUID -eq 0 ]]; then
  echo "error: run bootstrap.sh as your regular user (not root)." >&2
  exit 1
fi

if ! command -v git &>/dev/null; then
  echo "==> Installing git..."
  sudo pacman -Sy --noconfirm --needed git
fi

if [[ -d "${TARGET_DIR}/.git" ]]; then
  echo "==> Updating ${TARGET_DIR}..."
  git -C "$TARGET_DIR" pull --ff-only
else
  echo "==> Cloning ${REPO_URL} into ${TARGET_DIR}..."
  mkdir -p "$(dirname "$TARGET_DIR")"
  git clone "$REPO_URL" "$TARGET_DIR"
fi

echo "==> Launching Arch setup..."
exec "${TARGET_DIR}/arch/install.sh" "$@"
