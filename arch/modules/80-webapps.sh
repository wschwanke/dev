#!/usr/bin/env bash
set -euo pipefail

# Install isolated Helium PWA launchers for multi-account Teams and WhatsApp.

# shellcheck source=../lib/common.sh
source "${ARCH_ROOT}/lib/common.sh"

INSTALLER="${ARCH_ROOT}/bin/xtm-webapp-install"
chmod +x "$INSTALLER"

log_info "Creating isolated web app launchers (Teams Werx, Teams HillCountry, WhatsApp)..."

"$INSTALLER" \
  "teams-werx" \
  "Teams - Werx" \
  "https://teams.microsoft.com" \
  "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/microsoft-teams.png"

"$INSTALLER" \
  "teams-hillcountry" \
  "Teams - HillCountry Devs" \
  "https://teams.microsoft.com" \
  "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/microsoft-teams.png"

"$INSTALLER" \
  "whatsapp" \
  "WhatsApp" \
  "https://web.whatsapp.com" \
  "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/whatsapp.png"

log_info "Web app launchers created in ~/.local/share/applications/."
