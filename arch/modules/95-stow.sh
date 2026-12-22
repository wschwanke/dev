#!/usr/bin/env bash
set -euo pipefail

# Link helper binaries, stow dotfiles safely, clone Neovim config if set,
# and apply the default shared color theme.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
# shellcheck source=../config.env
source "${ARCH_ROOT}/config.env"

BIN_DIR="${HOME}/.local/bin"
STOW_DIR="${ARCH_ROOT}/stow"
BACKUP_DIR="${HOME}/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

mkdir -p "$BIN_DIR"

# --- Link repo helper scripts into ~/.local/bin ------------------------------
log_info "Linking helper scripts into ${BIN_DIR}..."
for helper in theme-apply update-odin webapp-install arch-doctor; do
  if [[ -f "${ARCH_ROOT}/bin/${helper}" ]]; then
    chmod +x "${ARCH_ROOT}/bin/${helper}"
    ln -sfn "${ARCH_ROOT}/bin/${helper}" "${BIN_DIR}/${helper}"
  fi
done

# --- Ensure ~/.config/theme presets exist ------------------------------------
mkdir -p "${HOME}/.config/theme"
ln -sfn "${ARCH_ROOT}/themes" "${HOME}/.config/theme/source"

# --- Stow packages (backing up any non-symlink conflicts first) --------------
backup_conflicts() {
  local pkg_dir="$1"
  local rel target backed_up=false

  while IFS= read -r -d '' file; do
    rel="${file#"${pkg_dir}/"}"
    target="${HOME}/${rel}"
    if [[ -e "$target" && ! -L "$target" ]]; then
      mkdir -p "${BACKUP_DIR}/$(dirname "$rel")"
      mv "$target" "${BACKUP_DIR}/${rel}"
      backed_up=true
    fi
  done < <(find "$pkg_dir" -type f -print0)

  if [[ "$backed_up" == "true" ]]; then
    log_warn "Backed up conflicting files for $(basename "$pkg_dir") to ${BACKUP_DIR}"
  fi
}

STOW_PACKAGES=()
for dir in "${STOW_DIR}"/*; do
  [[ -d "$dir" ]] || continue
  pkg="$(basename "$dir")"
  # Skip stow/nvim if NVIM_CONFIG_REPO is configured
  if [[ "$pkg" == "nvim" && -n "${NVIM_CONFIG_REPO:-}" ]]; then
    continue
  fi
  STOW_PACKAGES+=("$pkg")
done

for pkg in "${STOW_PACKAGES[@]}"; do
  log_info "Stowing ${pkg}..."
  backup_conflicts "${STOW_DIR}/${pkg}"
  stow --no-folding --restow --dir="$STOW_DIR" --target="$HOME" "$pkg"
done

# --- Neovim external config repo (if configured) -----------------------------
if [[ -n "${NVIM_CONFIG_REPO:-}" ]]; then
  NVIM_TARGET="${HOME}/.config/nvim"
  if [[ -d "${NVIM_TARGET}/.git" ]]; then
    log_info "Updating Neovim config in ${NVIM_TARGET}..."
    git -C "$NVIM_TARGET" pull --ff-only || log_warn "Could not fast-forward ${NVIM_TARGET}"
  elif [[ -e "$NVIM_TARGET" ]]; then
    log_warn "${NVIM_TARGET} already exists (not a git repo); leaving untouched."
  else
    log_info "Cloning Neovim config from ${NVIM_CONFIG_REPO}..."
    git clone "$NVIM_CONFIG_REPO" "$NVIM_TARGET"
  fi
fi

# --- Apply default shared color theme ----------------------------------------
log_info "Applying default theme: ${DEFAULT_THEME}..."
"${ARCH_ROOT}/bin/theme-apply" "${DEFAULT_THEME}"
