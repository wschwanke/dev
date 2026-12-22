#!/usr/bin/env bash
set -euo pipefail

# Clone and build Odin and OLS (+ odinfmt) from GitHub.
# Automatically matches the highest LLVM major version supported by Odin's
# build_odin.sh against Arch's default or versioned llvmXX packages.
# Re-runnable via ./install.sh --only=odin or `xtm-update-odin`.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
# shellcheck source=../config.env
source "${ARCH_ROOT}/config.env"

BIN_DIR="${HOME}/.local/bin"
mkdir -p "$BIN_DIR" "$(dirname "$ODIN_DIR")" "$(dirname "$OLS_DIR")"

pacman_install git clang make

# --- Clone / Update Odin first so we can inspect supported LLVM versions -----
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

# Resolve the highest LLVM major version supported by Odin's build script.
resolve_odin_llvm_config() {
  local supported_majors=()
  if [[ -f "${ODIN_DIR}/build_odin.sh" ]]; then
    mapfile -t supported_majors < <(
      grep -oE 'LLVM_VERSION.*(1[4-9]|2[0-9])|case.*(1[4-9]|2[0-9])|"1[4-9]"|"2[0-9]"|\b(1[89]|2[0-5])\b' "${ODIN_DIR}/build_odin.sh" \
        | grep -oE '\b(1[89]|2[0-5])\b' \
        | sort -rn -u
    )
  fi
  if (( ${#supported_majors[@]} == 0 )); then
    supported_majors=(22 21 20 19 18)
  fi

  # 1. Check if default /usr/bin/llvm-config already matches a supported major
  if command -v llvm-config &>/dev/null; then
    local sys_major
    sys_major="$(llvm-config --version | cut -d. -f1)"
    local m
    for m in "${supported_majors[@]}"; do
      if [[ "$sys_major" == "$m" ]]; then
        command -v llvm-config
        return 0
      fi
    done
  fi

  # 2. Check already-installed versioned Arch LLVM toolchains (/usr/lib/llvmXX/bin/llvm-config)
  local m
  for m in "${supported_majors[@]}"; do
    if [[ -x "/usr/lib/llvm${m}/bin/llvm-config" ]]; then
      echo "/usr/lib/llvm${m}/bin/llvm-config"
      return 0
    fi
    if command -v "llvm-config-${m}" &>/dev/null; then
      command -v "llvm-config-${m}"
      return 0
    fi
  done

  # 3. Install the highest supported versioned llvmXX available in Arch repos
  for m in "${supported_majors[@]}"; do
    if pacman -Si "llvm${m}" &>/dev/null; then
      log_info "Installing compatible Arch LLVM toolchain: llvm${m} llvm${m}-libs" >&2
      pacman_install "llvm${m}" "llvm${m}-libs" >&2
      if [[ -x "/usr/lib/llvm${m}/bin/llvm-config" ]]; then
        echo "/usr/lib/llvm${m}/bin/llvm-config"
        return 0
      fi
      if command -v "llvm-config-${m}" &>/dev/null; then
        command -v "llvm-config-${m}"
        return 0
      fi
    fi
  done

  # 4. Fallback to system llvm
  pacman_install llvm llvm-libs >&2
  command -v llvm-config
}

LLVM_CONFIG_BIN="$(resolve_odin_llvm_config)"
if [[ -z "$LLVM_CONFIG_BIN" || ! -x "$LLVM_CONFIG_BIN" ]]; then
  log_error "Could not locate a working llvm-config binary."
  exit 1
fi

export LLVM_CONFIG="$LLVM_CONFIG_BIN"
log_info "Building Odin with LLVM_CONFIG=${LLVM_CONFIG} ($("$LLVM_CONFIG" --version))..."
(
  cd "$ODIN_DIR"
  make release-native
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
