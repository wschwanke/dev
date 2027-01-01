#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
load_config

BIN_DIR="${HOME}/.local/bin"
STOW_DIR="${ARCH_ROOT}/stow"
BACKUP_DIR="${HOME}/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

mkdir -p "$BIN_DIR"

# --- Link repo helper scripts into ~/.local/bin ------------------------------
log_info "Linking xtm-* helper scripts into ${BIN_DIR}..."
for helper_path in "${ARCH_ROOT}/bin"/xtm-*; do
  [[ -f "$helper_path" ]] || continue
  chmod +x "$helper_path"
  ln -sfn "$helper_path" "${BIN_DIR}/$(basename "$helper_path")"
done

# --- Ensure ~/.config/theme presets & qmlls shim exist -----------------------
mkdir -p "${HOME}/.config/theme" "${HOME}/.local/state/qmlls-shim"
ln -sfn "${ARCH_ROOT}/themes" "${HOME}/.config/theme/source"
ln -sfn "${HOME}/.config/quickshell" "${HOME}/.local/state/qmlls-shim/qs"

# --- Link shared agent skills into ~/.agents/skills and ~/.claude/skills -----
SKILLS_DIR="$(cd -- "${ARCH_ROOT}/.." && pwd)/skills"
if [[ -d "$SKILLS_DIR" ]]; then
  log_info "Linking agent skills into ~/.agents/skills and ~/.claude/skills..."
  for skills_target in "${HOME}/.agents/skills" "${HOME}/.claude/skills"; do
    if [[ -L "$skills_target" ]]; then
      log_error "${skills_target} is a symlink; expected a real directory."
      exit 1
    fi
    mkdir -p "$skills_target"
  done
  for skill_path in "${SKILLS_DIR}"/*; do
    [[ -d "$skill_path" ]] || continue
    skill_name="$(basename "$skill_path")"
    ln -sfn "$skill_path" "${HOME}/.agents/skills/${skill_name}"
    ln -sfn "$skill_path" "${HOME}/.claude/skills/${skill_name}"
  done
fi

# --- Stow packages (backing up any conflicts first) --------------
# True for links stow can manage itself: relative links that resolve into STOW_DIR.
is_stow_link() {
  [[ "$(readlink "$1")" != /* && "$(readlink -m "$1")" == "$(readlink -f "$STOW_DIR")"/* ]]
}

backup_conflicts() {
  local pkg_dir="$1"
  local rel path part target backed_up=false
  local -a parts

  while IFS= read -r -d '' file; do
    rel="${file#"${pkg_dir}/"}"
    IFS='/' read -r -a parts <<< "$rel"
    path=""

    for part in "${parts[@]}"; do
      path="${path:+${path}/}${part}"
      target="${HOME}/${path}"

      if [[ -L "$target" ]]; then
        is_stow_link "$target" && break
        if [[ "$path" == ".config" ]]; then
          log_error "${target} is a symlink; stow needs a real directory there."
          exit 1
        fi
      elif [[ ! -e "$target" ]]; then
        break
      elif [[ -d "$target" && "$path" != "$rel" ]]; then
        continue
      fi

      mkdir -p "${BACKUP_DIR}/$(dirname "$path")"
      mv "$target" "${BACKUP_DIR}/${path}"
      backed_up=true
      break
    done
  done < <(find "$pkg_dir" -type f ! -name .gitignore -print0) # stow ignores .gitignore

  if [[ "$backed_up" == "true" ]]; then
    log_warn "Backed up conflicting files for $(basename "$pkg_dir") to ${BACKUP_DIR}"
  fi
}

STOW_PACKAGES=()
for dir in "${STOW_DIR}"/*; do
  [[ -d "$dir" ]] || continue
  pkg="$(basename "$dir")"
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

# --- Link this machine's Hyprland overrides (hosts/<hostname>/hypr.lua) -------
HOST_HYPR="$(host_dir)/hypr.lua"
HOST_HYPR_LINK="${HOME}/.config/hypr/host.lua"
if [[ -f "$HOST_HYPR" ]]; then
  log_info "Linking ${HOST_HYPR}..."
  ln -sfn "$HOST_HYPR" "$HOST_HYPR_LINK"
elif [[ -L "$HOST_HYPR_LINK" ]]; then
  rm "$HOST_HYPR_LINK"
fi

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

# --- Apply shared color theme (keep the current one on re-runs) --------------
if [[ -f "${HOME}/.config/theme/current.json" ]]; then
  log_info "Re-rendering the current theme..."
  "${ARCH_ROOT}/bin/xtm-theme-apply" --reload
else
  log_info "Applying default theme: ${DEFAULT_THEME}..."
  "${ARCH_ROOT}/bin/xtm-theme-apply" "${DEFAULT_THEME}"
fi
