#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"
require_openbot_cli
openbot status
printf '\n'
if command -v systemctl >/dev/null 2>&1; then
  systemctl --no-pager --full status openbot.service || true
fi
