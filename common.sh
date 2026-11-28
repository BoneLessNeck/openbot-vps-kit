#!/usr/bin/env bash
# Shared helpers for openbot-vps-kit.
set -Eeuo pipefail

KIT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_INSTALLER_URL="https://raw.githubusercontent.com/nightly-labs/openbot/main/scripts/install-server.sh"
UPSTREAM_REPO_URL="https://github.com/nightly-labs/openbot"

log()  { printf '[INFO] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }
die()  { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    die "Run this command with sudo, for example: sudo $0"
  fi
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

detect_platform() {
  [[ -r /etc/os-release ]] || die "Cannot identify OS: /etc/os-release is missing."
  # shellcheck disable=SC1091
  . /etc/os-release
  OS_ID="${ID:-unknown}"
  OS_VERSION="${VERSION_ID:-unknown}"
  OS_PRETTY_NAME="${PRETTY_NAME:-$OS_ID $OS_VERSION}"
  OS_CODENAME="${VERSION_CODENAME:-unknown}"
  ARCH="$(dpkg --print-architecture 2>/dev/null || uname -m)"
  INIT_SYSTEM="unknown"
  [[ -d /run/systemd/system ]] && INIT_SYSTEM="systemd"
}

check_supported_platform() {
  detect_platform
  [[ "$OS_ID" == "ubuntu" ]] || die "Unsupported OS: $OS_PRETTY_NAME. This kit currently supports Ubuntu 24.04 and 26.04 only."
  case "$OS_VERSION" in
    24.04) ;;
    26.04)
      warn "Ubuntu 26.04 is listed upstream, but the full native systemd install is not confirmed in upstream documentation."
      if [[ "${OPENBOT_KIT_ALLOW_UNTESTED_OS:-0}" != "1" ]]; then
        if [[ -t 0 ]]; then
          read -r -p "Continue on Ubuntu 26.04 at your own risk? [y/N] " answer
          [[ "$answer" =~ ^[Yy]$ ]] || die "Cancelled. Re-run with OPENBOT_KIT_ALLOW_UNTESTED_OS=1 to explicitly allow."
        else
          die "Non-interactive install on Ubuntu 26.04 requires OPENBOT_KIT_ALLOW_UNTESTED_OS=1."
        fi
      fi
      ;;
    *) die "Unsupported Ubuntu version: $OS_VERSION. Supported versions: 24.04 and 26.04." ;;
  esac

  case "$ARCH" in
    amd64|x86_64|arm64|aarch64) ;;
    *) die "Unsupported architecture: $ARCH. Supported: x86_64/amd64 and arm64/aarch64." ;;
  esac

  [[ "$INIT_SYSTEM" == "systemd" ]] || die "systemd is required. Detected init: $INIT_SYSTEM."
}

require_openbot_cli() {
  command -v openbot >/dev/null 2>&1 || die "OpenBot CLI not found. Run scripts/install-openbot.sh first."
}
