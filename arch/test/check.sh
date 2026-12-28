#!/usr/bin/env bash
set -euo pipefail

# Static checks that install nothing: scripts, package names, themes, Hyprland config, systemd units.
# Runs on any Arch system and in CI. A check is skipped when its tool isn't installed.

ARCH_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
export ARCH_ROOT
# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
cd "$ARCH_ROOT"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=()

check() {
  local name="$1" tool="$2" output
  shift 2
  if ! command -v "$tool" &>/dev/null; then
    log_warn "skip  ${name} (${tool} is not installed)"
  elif output="$("$@" 2>&1)"; then
    log_info "pass  ${name}"
  else
    log_error "FAIL  ${name}"
    printf '%s\n' "$output"
    FAILED+=("$name")
  fi
}

scripts() {
  local -a bash_files
  mapfile -t bash_files < <(grep -rlE '^#!(/usr/bin/env |/bin/)bash' install.sh bootstrap.sh bin lib modules test)
  shellcheck --severity=warning "${bash_files[@]}" lib/common.sh
}

zsh_config() {
  local file
  for file in stow/zsh/.zprofile stow/zsh/.zshrc stow/zsh/.config/zsh/*.zsh; do
    zsh -n "$file" || return 1
  done
}

module_list() {
  diff <(./install.sh --list) <(basename -s .sh -a modules/*.sh)
}

repo_packages() {
  local list
  local -a pkgs
  mapfile -t pkgs < <(for list in packages/{base,desktop,dev}.txt hosts/*/packages.txt; do read_pkg_list "$list"; done)
  (( ${#pkgs[@]} > 0 )) || return 1
  pacman -Si "${pkgs[@]}" >/dev/null # names each missing package on stderr
}

aur_packages() {
  local -a pkgs args
  local list found
  mapfile -t pkgs < <(for list in packages/aur.txt hosts/*/aur.txt; do read_pkg_list "$list"; done)
  (( ${#pkgs[@]} > 0 )) || return 1
  args=("${pkgs[@]/#/--data-urlencode=arg[]=}")
  found="$(curl -fsS --retry 3 -G https://aur.archlinux.org/rpc/v5/info "${args[@]}" | jq -r '.results[].Name' | sort)" || return 1
  comm -23 <(printf '%s\n' "${pkgs[@]}" | sort) <(printf '%s\n' "$found") | sed 's/^/not in the AUR: /' | tee "${TMP}/aur"
  [[ ! -s "${TMP}/aur" ]]
}

themes() {
  local theme
  for theme in $(bin/xtm-theme-apply --list); do
    bin/xtm-theme-apply --no-reload --config-home "${TMP}/themes/${theme}" "$theme" || return 1
    python3 - "${TMP}/themes/${theme}" <<'EOF' || return 1
import pathlib, sys, tomllib
for path in pathlib.Path(sys.argv[1]).rglob("*.toml"):
    tomllib.loads(path.read_text())
EOF
  done
}

# Load the config the way a fresh install has it, once per host folder.
hyprland_config() {
  local host status _
  for host in none hosts/*/; do
    local home="${TMP}/hypr-${host//\//_}"
    mkdir -p "${home}/.config" "${home}/run"
    chmod 700 "${home}/run"
    cp -R stow/hypr/.config/hypr "${home}/.config/hypr"
    bin/xtm-theme-apply --no-reload --config-home "${home}/.config" everforest
    [[ ! -f "${host}/hypr.lua" ]] || cp "${host}/hypr.lua" "${home}/.config/hypr/host.lua"
    for _ in 1 2 3; do
      status=0
      env -u XDG_CONFIG_HOME -u HYPRLAND_INSTANCE_SIGNATURE HOME="$home" XDG_RUNTIME_DIR="${home}/run" \
        Hyprland --verify-config --config "${home}/.config/hypr/hyprland.lua" || status=$?
      # Hyprland itself sometimes segfaults while exiting from this mode.
      (( status == 139 || status == 134 )) || break
    done
    (( status == 0 )) || return 1
  done
}

units() {
  local output
  # Units from packages that aren't installed here can't be checked, only our own files.
  output="$(XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-$TMP}" systemd-analyze --user verify --recursive-errors=no stow/systemd/.config/systemd/user/*.{service,target} 2>&1 |
    grep -vE 'is not executable: No such file|Unit .* not found' || true)"
  printf '%s\n' "$output"
  [[ -z "$output" ]]
}

log_section "Checking ${ARCH_ROOT}"
check "shell scripts" shellcheck scripts
check "zsh config" zsh zsh_config
check "module list matches modules/" bash module_list
check "Arch package names" pacman repo_packages
check "AUR package names" jq aur_packages
check "themes" python3 themes
check "Hyprland config" Hyprland hyprland_config
check "systemd units" systemd-analyze units

if (( ${#FAILED[@]} > 0 )); then
  log_error "${#FAILED[@]} check(s) failed"
  exit 1
fi
log_info "All checks passed"
