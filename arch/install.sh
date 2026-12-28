#!/usr/bin/env bash
set -euo pipefail

ARCH_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export ARCH_ROOT

# shellcheck source=lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
load_config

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
  "92-snapshots"
  "95-stow"
)

# A failure here is reported at the end instead of stopping the install.
OPTIONAL_MODULES=(
  "40-odin"
  "50-runtimes"
  "80-webapps"
  "92-snapshots"
)

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --list                List available modules
  --check               Run read-only system health check (xtm-doctor)
  --only=a,b,c          Run only the specified modules (match by full name or suffix, e.g. hardware,stow)
  --skip=a,b,c          Skip the specified modules
  --from=a              Start at the specified module (resume after a failure)
  -h, --help            Show this help message
EOF
}

ONLY_LIST=""
SKIP_LIST=""
FROM_MODULE=""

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
    --from=*)
      FROM_MODULE="${arg#--from=}"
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

# Exit if a --only/--skip/--from list names a module that doesn't exist.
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

is_optional() {
  local mod
  for mod in "${OPTIONAL_MODULES[@]}"; do
    [[ "$mod" == "$1" ]] && return 0
  done
  return 1
}

print_problems() {
  [[ -s "$XTM_PROBLEMS_FILE" ]] || return 0
  log_section "Needs attention"
  local line
  while IFS= read -r line; do
    log_warn "$line"
  done <"$XTM_PROBLEMS_FILE"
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
  validate_csv --from "$FROM_MODULE"

  XTM_PROBLEMS_FILE="$(mktemp)"
  export XTM_PROBLEMS_FILE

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
  trap 'kill "${SUDO_KEEPALIVE_PID}" 2>/dev/null || true; rm -f "$XTM_PROBLEMS_FILE"' EXIT

  local mod script status started=true
  [[ -n "$FROM_MODULE" ]] && started=false
  for mod in "${MODULES[@]}"; do
    [[ "$started" == "false" ]] && matches_csv "$mod" "$FROM_MODULE" && started=true
    [[ "$started" == "true" ]] || continue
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
    status=0
    bash "$script" || status=$?
    (( status == 0 )) && continue
    (( status == 130 )) && exit 130

    if is_optional "$mod"; then
      record_problem "Module ${mod} failed (retry: ./install.sh --only=${mod#*-})"
    else
      print_problems
      log_error "Module ${mod} failed. Fix the error above, then resume with: ./install.sh --from=${mod#*-}"
      exit "$status"
    fi
  done

  if [[ -s "$XTM_PROBLEMS_FILE" ]]; then
    print_problems
    log_section "Setup finished with problems"
    log_info "Reboot to apply kernel/initramfs, autologin, and GPU changes."
    exit 1
  fi

  log_section "Setup complete"
  log_info "Reboot to apply kernel/initramfs, autologin, and GPU changes."
}

main
