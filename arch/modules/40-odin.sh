#!/usr/bin/env bash
set -euo pipefail

# Clone and build Odin and OLS (+ odinfmt) from GitHub.
# Re-runnable via ./install.sh --only=odin or `update-odin`.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
# shellcheck source=../config.env
source "${ARCH_ROOT}/config.env"

BIN_DIR="${HOME}/.local/bin"
mkdir -p "$BIN_DIR" "$(dirname "$ODIN_DIR")" "$(dirname "$OLS_DIR")"

# Ensure build dependencies exist
pacman_install git clang llvm llvm-libs make

# Pick a compatible llvm-config. Odin's build script checks LLVM versions
# supported by the current compiler tree; if Arch's default llvm-config is too
# new, fall back to any installed versioned llvm-config (e.g. llvm-config-21/20/19).
find_llvm_config() {
  local candidate
  for candidate in llvm-config llvm-config-22 llvm-config-21 llvm-config-20 llvm-config-19 llvm-config-18; do
    if command -v "$candidate" &>/dev/null; then
      command -v "$candidate"
      return 0
    fi
  done
  return 1
}

LLVM_CONFIG_BIN="$(find_llvm_config || true)"
if [[ -z "$LLVM_CONFIG_BIN" ]]; then
  log_error "No llvm-config binary found in PATH."
  exit 1
fi
export LLVM_CONFIG="$LLVM_CONFIG_BIN"
log_info "Using LLVM_CONFIG=${LLVM_CONFIG} ($("$LLVM_CONFIG" --version))"

# --- Clone / Update Odin -----------------------------------------------------
if [[ -d "${ODIN_DIR}/.git" ]]; then
  log_info "Updating Odin repository in ${ODIN_DIR}..."
  git -C "$ODIN_DIR" fetch --tags --prune
  if [[ -n "${ODIN_REF:-}" ]]; then
    git -C "$ODIN_DIR" checkout "$ODIN_REF"
  else
    git -C "$ODIN_DIR" pull --ff-only
  fi
else
  log_info "Cloning Odin into ${ODIN_DIR}..."
  git clone https://github.com/odin-lang/Odin.git "$ODIN_DIR"
  if [[ -n "${ODIN_REF:-}" ]]; then
    git -C "$ODIN_DIR" checkout "$ODIN_REF"
  fi
fi

log_info "Building Odin (release-native)..."
(
  cd "$ODIN_DIR"
  if ! make release-native; then
    log_warn "Build with ${LLVM_CONFIG} failed; check if Odin requires an older versioned Arch LLVM package (e.g. llvm21/llvm22)."
    exit 1
  fi
)

# Symlink odin into ~/.local/bin (Odin resolves base/core/vendor via realpath)
ln -sfn "${ODIN_DIR}/odin" "${BIN_DIR}/odin"
export PATH="${BIN_DIR}:${PATH}"
log_info "Built Odin: $("${BIN_DIR}/odin" version)"

# --- Clone / Update OLS (+ odinfmt) ------------------------------------------
if [[ -d "${OLS_DIR}/.git" ]]; then
  log_info "Updating OLS repository in ${OLS_DIR}..."
  git -C "$OLS_DIR" fetch --tags --prune
  if [[ -n "${OLS_REF:-}" ]]; then
    git -C "$OLS_DIR" checkout "$OLS_REF"
  else
    git -C "$OLS_DIR" pull --ff-only
  fi
else
  log_info "Cloning OLS into ${OLS_DIR}..."
  git clone https://github.com/DanielGavin/ols.git "$OLS_DIR"
  if [[ -n "${OLS_REF:-}" ]]; then
    git -C "$OLS_DIR" checkout "$OLS_REF"
  fi
fi

log_info "Building OLS and odinfmt..."
(
  cd "$OLS_DIR"
  chmod +x ./build.sh
  ./build.sh
  if [[ -x ./odinfmt.sh ]]; then
    ./odinfmt.sh
  fi
)

[[ -x "${OLS_DIR}/ols" ]] && ln -sfn "${OLS_DIR}/ols" "${BIN_DIR}/ols"
[[ -x "${OLS_DIR}/odinfmt" ]] && ln -sfn "${OLS_DIR}/odinfmt" "${BIN_DIR}/odinfmt"

log_info "Odin and OLS installed into ${BIN_DIR}."
