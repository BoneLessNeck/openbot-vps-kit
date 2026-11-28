#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"
require_openbot_cli
if [[ "${1:-}" == "--follow" || "${1:-}" == "-f" ]]; then
  exec openbot logs -f
elif [[ $# -eq 0 ]]; then
  exec openbot logs
else
  die "Usage: $0 [--follow]"
fi
