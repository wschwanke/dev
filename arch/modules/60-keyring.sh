#!/usr/bin/env bash
set -euo pipefail

# Initialize an unlocked default GNOME Keyring for LUKS + TTY autologin.
# Because autologin bypasses a PAM password prompt, a password-protected login
# keyring would trigger unlock popups on first browser/CLI use. Disk encryption
# (LUKS) protects the keyring at rest.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

if ! root_is_encrypted; then
  log_warn "Root filesystem is not LUKS-encrypted; skipping the unencrypted default keyring."
  exit 0
fi

KEYRING_DIR="${HOME}/.local/share/keyrings"
KEYRING_FILE="${KEYRING_DIR}/Default_keyring.keyring"
DEFAULT_FILE="${KEYRING_DIR}/default"

mkdir -p "$KEYRING_DIR"

if [[ ! -f "$KEYRING_FILE" ]]; then
  log_info "Creating default keyring at ${KEYRING_FILE}..."
  cat > "$KEYRING_FILE" <<EOF
[keyring]
display-name=Default keyring
ctime=$(date +%s)
mtime=0
lock-on-idle=false
lock-after=false
EOF
else
  log_info "Default keyring already exists at ${KEYRING_FILE}."
fi

if [[ ! -f "$DEFAULT_FILE" ]]; then
  printf 'Default_keyring\n' > "$DEFAULT_FILE"
fi

chmod 700 "$KEYRING_DIR"
chmod 600 "$KEYRING_FILE"
chmod 644 "$DEFAULT_FILE"

log_info "GNOME Keyring initialized."
