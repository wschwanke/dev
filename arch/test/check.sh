#!/usr/bin/env bash
set -euo pipefail

ARCH_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
export ARCH_ROOT
# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"
cd "$ARCH_ROOT"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=()

check() {
  local name="$1" tool="$2" output status=0
  shift 2
  if ! command -v "$tool" &>/dev/null; then
    log_warn "skip  ${name} (${tool} is not installed)"
    return
  fi
  output="$("$@" 2>&1)" || status=$?
  if (( status == 0 )); then
    log_info "pass  ${name}"
  elif (( status == 77 )); then
    log_warn "skip  ${name}${output:+ (${output})}"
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
  pacman -Si "${pkgs[@]}" >/dev/null
}

aur_packages() {
  command -v jq &>/dev/null || { echo "jq is not installed"; return 77; }
  local -a pkgs args
  local list raw found
  mapfile -t pkgs < <(for list in packages/aur.txt hosts/*/aur.txt; do read_pkg_list "$list"; done)
  (( ${#pkgs[@]} > 0 )) || return 1
  args=("${pkgs[@]/#/--data-urlencode=arg[]=}")
  raw="$(curl -fsS --max-time 10 --retry 2 -G https://aur.archlinux.org/rpc/v5/info "${args[@]}" 2>/dev/null)" || {
    echo "AUR RPC unreachable"
    return 77
  }
  found="$(jq -er '.results[].Name' <<<"$raw" | sort)" || return 1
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

nvim_themes() {
  XDG_STATE_HOME="${TMP}/nvim-state" XDG_DATA_HOME="${TMP}/nvim-data" \
    nvim --clean -l test/nvim-themes.lua themes/*.json
}

nvim_docgen() {
  local data_home="${XDG_DATA_HOME:-${HOME}/.local/share}"
  if [[ ! -d "${data_home}/nvim/lazy/plenary.nvim" ]]; then
    echo "plenary.nvim is not installed"
    return 77
  fi
  XDG_STATE_HOME="${TMP}/nvim-state" bash stow/nvim/.config/nvim/tests/run.sh
}

doom_config() {
  HOME="$TMP" emacs --batch --eval '
    (dolist (f command-line-args-left)
      (with-temp-buffer
        (insert-file-contents f)
        (goto-char (point-min))
        (condition-case err
            (while t (read (current-buffer)))
          (end-of-file nil)
          (error (message "%s: %S" f err) (kill-emacs 1)))))
    (setq command-line-args-left nil)' \
    stow/doom/.config/doom/init.el \
    stow/doom/.config/doom/packages.el \
    stow/doom/.config/doom/config.el
}

qml_config() {
  local qmllint_bin=""
  if [[ -x /usr/lib/qt6/bin/qmllint ]]; then
    qmllint_bin="/usr/lib/qt6/bin/qmllint"
  elif command -v qmllint6 &>/dev/null; then
    qmllint_bin="$(command -v qmllint6)"
  else
    echo "Qt6 qmllint is not installed"
    return 77
  fi
  if [[ ! -d /usr/lib/qt6/qml/Quickshell ]]; then
    echo "Quickshell QML module is not installed"
    return 77
  fi
  command -v python3 &>/dev/null || { echo "python3 is not installed"; return 77; }

  local report="${TMP}/qmllint.json" err="${TMP}/qmllint.err"
  "$qmllint_bin" \
    --json "$report" \
    -I /usr/lib/qt6/qml \
    -i stow/quickshell/.config/quickshell/qmldir \
    --unqualified disable \
    --uncreatable-type disable \
    stow/quickshell/.config/quickshell/*.qml \
    stow/quickshell/.config/quickshell/components/*.qml \
    stow/quickshell/.config/quickshell/drawers/*.qml >"$err" 2>&1 || true

  if [[ -s "$err" ]]; then
    cat "$err"
    return 1
  fi
  if [[ ! -s "$report" ]]; then
    return 1
  fi

  # Ignore known upstream qmltypes/qmldir metadata bugs in Arch extra/quickshell 0.3.2-1
  # (fixed upstream in commit 2b4501a / tracked in Quickshell #1558 & QTBUG-152042).
  python3 - "$report" <<'EOF'
import json, pathlib, re, sys

data = json.loads(pathlib.Path(sys.argv[1]).read_text())

KNOWN_UPSTREAM = (
    ("unresolved-type", re.compile(r'^Type margins is used but it is not resolved$')),
    ("missing-property", re.compile(r'^Member "values" not found on type "UntypedObjectModel"$')),
    ("unresolved-type", re.compile(r'^Type "(AuthFlow|BluetoothAdapter|WifiSecurityType::Enum)" of property "[^"]+" not found\.')),
    ("import", re.compile(r'^(Warnings occurred while importing module "Quickshell\.Hyprland":|Failed to import Quickshell\.Hyprland\.)')),
)
MARGIN_EDGE_RE = re.compile(r'^Could not find property "(top|bottom|left|right)"\.$')

line_cache = {}
def in_margins_block(filename, line_no):
    lines = line_cache.get(filename)
    if lines is None:
        lines = pathlib.Path(filename).read_text().splitlines()
        line_cache[filename] = lines
    for idx in range(line_no - 2, max(-1, line_no - 8), -1):
        stripped = lines[idx].strip()
        if stripped == "margins {":
            return True
        if stripped == "}":
            return False
    return False

errors = []
for entry in data.get("files", []):
    filename = entry.get("filename", "<unknown>")
    for warn in entry.get("warnings", []):
        wid = warn.get("id", "")
        msg = warn.get("message", "")
        line = warn.get("line", 0)
        col = warn.get("column", 0)
        if any(wid == k_id and pat.search(msg) for k_id, pat in KNOWN_UPSTREAM):
            continue
        if wid == "missing-property" and MARGIN_EDGE_RE.search(msg) and in_margins_block(filename, line):
            continue
        errors.append(f"{filename}:{line}:{col}: {msg} [{wid}]")

if errors:
    print("\n".join(errors))
    sys.exit(1)
EOF
}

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
check "AUR package names" curl aur_packages
check "themes" python3 themes
check "editor theme for each preset" nvim nvim_themes
check "Neovim docgen specs" nvim nvim_docgen
check "Doom Emacs config" emacs doom_config
check "Quickshell QML" bash qml_config
check "Hyprland config" Hyprland hyprland_config
check "systemd units" systemd-analyze units

if (( ${#FAILED[@]} > 0 )); then
  log_error "${#FAILED[@]} check(s) failed"
  exit 1
fi
log_info "All checks passed"
