#!/usr/bin/env bash
set -euo pipefail

# Configure rustup, mise runtimes (node, pnpm, python, dotnet), and rootless podman.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

# --- Rustup ------------------------------------------------------------------
if command -v rustup &>/dev/null; then
  log_info "Configuring rustup stable toolchain + components..."
  rustup default stable
  rustup component add rust-analyzer clippy rustfmt
else
  log_warn "rustup not found; skipping Rust setup."
fi

# --- Mise (Node, pnpm, Python, .NET, etc.) -----------------------------------
if command -v mise &>/dev/null; then
  log_info "Ensuring mise config is ready and installing global runtimes..."
  mkdir -p "${HOME}/.config/mise"
  # Copy default config only if none exists yet (stow will manage it in 95-stow)
  if [[ ! -e "${HOME}/.config/mise/config.toml" ]]; then
    cp "${ARCH_ROOT}/stow/mise/.config/mise/config.toml" "${HOME}/.config/mise/config.toml"
  fi
  mise trust --all || true
  mise install -y
else
  log_warn "mise not found; skipping mise runtime installation."
fi

# --- Rootless Podman subuid / subgid -----------------------------------------
if command -v podman &>/dev/null; then
  if ! grep -q "^${USER}:" /etc/subuid 2>/dev/null; then
    log_info "Configuring subuid/subgid ranges for rootless podman (${USER})..."
    sudo usermod --add-subuids 100000-165535 --add-subgids 100000-165535 "$USER"
    podman system migrate || true
  else
    log_info "Rootless podman subuid/subgid already configured for ${USER}."
  fi
fi
