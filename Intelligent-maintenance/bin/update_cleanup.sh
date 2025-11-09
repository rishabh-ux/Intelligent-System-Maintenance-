#!/usr/bin/env bash
set -euo pipefail
LOG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../logs" && pwd)"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/update_cleanup.log"

# default: preview only; use --apply to actually change the system
APPLY=false
[[ "${1:-}" == "--apply" ]] && APPLY=true

log(){ echo "[$(date +'%F %T')] $*" | tee -a "$LOG_FILE"; }

if ! command -v apt-get >/dev/null 2>&1; then
  log "ERROR: apt not found (this script is for Ubuntu/Debian)."
  exit 1
fi

if "$APPLY"; then
  log "Applying updates & cleanup..."
  sudo apt-get update | tee -a "$LOG_FILE"
  sudo apt-get -y upgrade | tee -a "$LOG_FILE"
  sudo apt-get -y autoremove | tee -a "$LOG_FILE"
  sudo apt-get clean | tee -a "$LOG_FILE"
  log "Done."
else
  log "Preview mode. To apply changes: ./bin/update_cleanup.sh --apply"
fi
