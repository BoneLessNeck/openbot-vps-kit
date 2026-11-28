#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

detect_platform

printf '\nOpenBot VPS Kit — preflight\n'
printf '%-20s %s\n' "OS:" "$OS_PRETTY_NAME"
printf '%-20s %s\n' "Architecture:" "$ARCH"
printf '%-20s %s\n' "Init:" "$INIT_SYSTEM"
printf '%-20s %s\n' "Kernel:" "$(uname -r)"
printf '%-20s %s\n' "CPU threads:" "$(nproc 2>/dev/null || echo unknown)"
printf '%-20s %s\n' "RAM:" "$(awk '/MemTotal/ {printf "%.1f GiB", $2/1024/1024}' /proc/meminfo)"
printf '%-20s %s\n' "Root filesystem:" "$(df -hP / | awk 'NR==2 {print $4 " free of " $2}')"

if [[ "$OS_ID" != "ubuntu" || ( "$OS_VERSION" != "24.04" && "$OS_VERSION" != "26.04" ) ]]; then
  warn "This OS/version is not supported by this kit."
else
  log "OS version is in the supported list."
fi

case "$ARCH" in
  amd64|x86_64|arm64|aarch64) log "Architecture is supported." ;;
  *) warn "Architecture is not supported by this kit." ;;
esac

if [[ "$INIT_SYSTEM" == "systemd" ]]; then
  log "systemd detected."
else
  warn "systemd not detected."
fi

for cmd in curl bash tar sha512sum; do
  if command -v "$cmd" >/dev/null 2>&1; then
    log "Found command: $cmd"
  else
    warn "Missing command: $cmd"
  fi
done

if [[ "$OS_ID" == "ubuntu" && "$OS_VERSION" == "26.04" ]]; then
  warn "Ubuntu 26.04 full native systemd installation is not confirmed upstream."
fi

printf '\nPreflight complete. This script did not modify the system.\n'
