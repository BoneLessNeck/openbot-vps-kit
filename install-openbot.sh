#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

NAME=""
DISPLAY_SIZE=""
USER_NAME=""

usage() {
  cat <<'USAGE'
Usage:
  sudo ./scripts/install-openbot.sh [options]

Options:
  --name NAME              OpenBot server name (6–32 characters)
  --user USER              Linux service user (default: upstream default)
  --display-size WxH       Virtual display size, e.g. 1600x900
  -h, --help               Show this help

Environment:
  OPENBOT_KIT_ALLOW_UNTESTED_OS=1
      Explicitly allow installation on Ubuntu 26.04 without interactive confirmation.
USAGE
}

while (($#)); do
  case "$1" in
    --name)
      [[ $# -ge 2 ]] || die "--name requires a value."
      NAME="$2"; shift 2 ;;
    --user)
      [[ $# -ge 2 ]] || die "--user requires a value."
      USER_NAME="$2"; shift 2 ;;
    --display-size)
      [[ $# -ge 2 ]] || die "--display-size requires a value."
      DISPLAY_SIZE="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown option: $1 (use --help)." ;;
  esac
done

require_root
check_supported_platform
require_command curl
require_command mktemp

if [[ -n "$NAME" ]]; then
  (( ${#NAME} >= 6 && ${#NAME} <= 32 )) || die "Server name must be 6–32 characters."
fi

if [[ -n "$USER_NAME" ]]; then
  [[ "$USER_NAME" =~ ^[a-z_][a-z0-9_-]*[$]?$ ]] || die "Invalid Linux username: $USER_NAME"
fi

if [[ -n "$DISPLAY_SIZE" ]]; then
  [[ "$DISPLAY_SIZE" =~ ^[0-9]{3,4}x[0-9]{3,4}$ ]] || die "Display size must look like 1600x900."
  width="${DISPLAY_SIZE%x*}"
  height="${DISPLAY_SIZE#*x}"
  (( 10#$width >= 640 && 10#$width <= 2576 && 10#$height >= 480 && 10#$height <= 2576 )) || die "Display dimensions are outside the upstream documented range."
fi

log "Platform checks passed: $OS_PRETTY_NAME / $ARCH."
log "The official upstream installer will now be downloaded to a temporary file."
log "Source: $UPSTREAM_INSTALLER_URL"

tmp_installer="$(mktemp -t openbot-install.XXXXXX)"
cleanup() { rm -f -- "$tmp_installer"; }
trap cleanup EXIT

curl --fail --show-error --silent --location \
  --proto '=https' --tlsv1.2 \
  "$UPSTREAM_INSTALLER_URL" -o "$tmp_installer"

[[ -s "$tmp_installer" ]] || die "Downloaded installer is empty."
bash -n "$tmp_installer" || die "Downloaded upstream installer failed bash syntax validation."

log "Downloaded installer passed basic syntax validation."
warn "You are about to execute the official upstream installer as root."
warn "Review upstream source if you want to inspect it first: $UPSTREAM_INSTALLER_URL"
if [[ -t 0 ]]; then
  read -r -p "Proceed with OpenBot installation? [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]] || die "Installation cancelled."
fi

args=()
[[ -n "$NAME" ]] && args+=(--name "$NAME")
[[ -n "$USER_NAME" ]] && args+=(--user "$USER_NAME")
[[ -n "$DISPLAY_SIZE" ]] && args+=(--display-size "$DISPLAY_SIZE")

log "Running official OpenBot installer..."
bash "$tmp_installer" "${args[@]}"

log "Installer finished. Next step: sudo ./scripts/login.sh"
