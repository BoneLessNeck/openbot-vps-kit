#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"
require_root
require_openbot_cli

cat <<'NOTICE'
This calls the official `openbot uninstall` command.

According to the upstream documentation, this removes the OpenBot service,
units, AppArmor profile, CLI and application files, but preserves the service
user's home directory and the hosted keyring.

This wrapper does NOT delete user data.
NOTICE

if [[ -t 0 ]]; then
  read -r -p "Continue with OpenBot uninstall? [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]] || die "Cancelled."
else
  die "Uninstall requires an interactive terminal. Run it manually from SSH."
fi

exec openbot uninstall
