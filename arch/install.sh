#!/usr/bin/env bash
set -euo pipefail

ARCH_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export ARCH_ROOT

# shellcheck source=lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
# shellcheck source=config.env
source "${ARCH_ROOT}/config.env"

MODULES=(
  "00-pacman"
  "10-paru"
  "20-hardware"
  "30-packages"
  "40-odin"
  "50-runtimes"
  "60-keyring"
  "70-shell"
  "80-webapps"
  "90-services"
  "95-stow"
)

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --list                List available modules
  --check               Run read-only system health check (xtm-doctor)
  --only=a,b,c          Run only the specified modules (match by full name or suffix, e.g. hardware,stow)
  --skip=a,b,c          Skip the specified modules
  -h, --help            Show this help message
EOF
}

ONLY_LIST=""
SKIP_LIST=""

for arg in "$@"; do
  case "$arg" in
    --list)
      printf '%s\n' "${MODULES[@]}"
      exit 0
      ;;
    --check)
      exec bash "${ARCH_ROOT}/bin/xtm-doctor"
      ;;
    --only=*)
      ONLY_LIST="${arg#--only=}"
      ;;
    --skip=*)
      SKIP_LIST="${arg#--skip=}"
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      log_error "Unknown argument: $arg"
      usage
      exit 1
      ;;
  esac
done

matches_csv() {
  local mod="$1"
  local csv="$2"
  local short="${mod#*-}"
  local item
  IFS=',' read -r -a items <<< "$csv"
  for item in "${items[@]}"; do
    [[ -z "$item" ]] && continue
    if [[ "$mod" == "$item" || "$short" == "$item" ]]; then
      return 0
    fi
  done
  return 1
}

# Exit if a --only/--skip list names a module that doesn't exist.
validate_csv() {
  local flag="$1" csv="$2" item mod
  local -a items
  IFS=',' read -r -a items <<< "$csv"
  for item in "${items[@]}"; do
    [[ -z "$item" ]] && continue
    for mod in "${MODULES[@]}"; do
      [[ "$mod" == "$item" || "${mod#*-}" == "$item" ]] && continue 2
    done
    log_error "Unknown module in ${flag}: ${item} (see --list)"
    exit 1
  done
}

should_run() {
  local mod="$1"
  if [[ -n "$ONLY_LIST" ]] && ! matches_csv "$mod" "$ONLY_LIST"; then
    return 1
  fi
  if [[ -n "$SKIP_LIST" ]] && matches_csv "$mod" "$SKIP_LIST"; then
    return 1
  fi
  return 0
}

main() {
  require_non_root
  validate_csv --only "$ONLY_LIST"
  validate_csv --skip "$SKIP_LIST"

  log_section "Arch Linux Setup (${ARCH_ROOT})"
  log_info "Caching sudo credentials..."
  sudo -v

  # Keep sudo alive until this script exits
  (
    while true; do
      sudo -n true
      sleep 50
      kill -0 "$$" 2>/dev/null || exit
    done
  ) &
  SUDO_KEEPALIVE_PID=$!
  trap 'kill "${SUDO_KEEPALIVE_PID}" 2>/dev/null || true' EXIT

  local mod script
  for mod in "${MODULES[@]}"; do
    if ! should_run "$mod"; then
      log_info "Skipping ${mod}"
      continue
    fi

    script="${ARCH_ROOT}/modules/${mod}.sh"
    if [[ ! -f "$script" ]]; then
      log_error "Missing module script: ${script}"
      exit 1
    fi

    log_section "Running ${mod}"
    bash "$script"
  done

  log_section "Setup complete"
  log_info "Reboot to apply kernel/initramfs, autologin, and GPU changes."
}

main
