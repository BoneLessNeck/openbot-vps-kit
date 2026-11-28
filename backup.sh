#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"
require_root

SERVICE_USER="openbot"
DEST_DIR="/var/backups/openbot-vps-kit"

while (($#)); do
  case "$1" in
    --user) [[ $# -ge 2 ]] || die "--user requires a value."; SERVICE_USER="$2"; shift 2 ;;
    --destination) [[ $# -ge 2 ]] || die "--destination requires a value."; DEST_DIR="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: sudo $0 [--user USER] [--destination DIRECTORY]"
      exit 0 ;;
    *) die "Unknown option: $1" ;;
  esac
done

[[ "$SERVICE_USER" =~ ^[a-z_][a-z0-9_-]*[$]?$ ]] || die "Invalid username."
SERVICE_HOME="/var/lib/$SERVICE_USER"
[[ -d "$SERVICE_HOME" ]] || die "Service data directory not found: $SERVICE_HOME"

mkdir -p -- "$DEST_DIR"
chmod 700 -- "$DEST_DIR"
timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
archive="$DEST_DIR/openbot-${SERVICE_USER}-${timestamp}.tar.gz"

paths=("var/lib/$SERVICE_USER")
[[ -d /srv/openbot-hosted ]] && paths+=("srv/openbot-hosted")
[[ -f /opt/OpenBot/hosted/openbot.env ]] && paths+=("opt/OpenBot/hosted/openbot.env")

log "Creating backup archive: $archive"
tar -czpf "$archive" -C / "${paths[@]}"
chmod 600 "$archive"
log "Backup created. It may contain sensitive data; copy it off-server securely."
printf '%s\n' "$archive"
