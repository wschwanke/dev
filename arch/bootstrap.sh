#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${DEV_REPO_URL:-https://github.com/wschwanke/dev.git}"
REPO_BRANCH="${DEV_REPO_BRANCH:-main}"
TARGET_DIR="${DEV_TARGET_DIR:-${HOME}/Personal/dev}"

if [[ $EUID -eq 0 ]]; then
  echo "error: run bootstrap.sh as your regular user (not root)." >&2
  exit 1
fi

if ! command -v git &>/dev/null; then
  echo "==> Installing git..."
  sudo pacman -Syu --noconfirm --needed git
fi

if [[ -d "${TARGET_DIR}/.git" ]]; then
  echo "==> Updating ${TARGET_DIR}..."
  if [[ "$(git -C "$TARGET_DIR" branch --show-current)" != "$REPO_BRANCH" ]]; then
    git -C "$TARGET_DIR" fetch origin "${REPO_BRANCH}:refs/remotes/origin/${REPO_BRANCH}"
    git -C "$TARGET_DIR" switch "$REPO_BRANCH"
  fi
  git -C "$TARGET_DIR" pull --ff-only origin "$REPO_BRANCH"
else
  echo "==> Cloning ${REPO_URL} (${REPO_BRANCH}) into ${TARGET_DIR}..."
  mkdir -p "$(dirname "$TARGET_DIR")"
  git clone --branch "$REPO_BRANCH" "$REPO_URL" "$TARGET_DIR"
fi

echo "==> Launching Arch setup..."
exec "${TARGET_DIR}/arch/install.sh" "$@"
