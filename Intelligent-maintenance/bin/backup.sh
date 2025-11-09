#!/usr/bin/env bash
set -euo pipefail

CONF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../config" && pwd)"
LOG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../logs" && pwd)"
. "$CONF_DIR/backup.conf"

mkdir -p "$BACKUP_DEST" "$LOG_DIR"
LOG_FILE="$LOG_DIR/backup.log"

log(){ echo "[$(date +'%F %T')] $*" | tee -a "$LOG_FILE"; }

STAMP="$(date +'%Y%m%d_%H%M%S')"
ARCHIVE="$BACKUP_DEST/backup_${STAMP}.tar.gz"

log "Starting backup..."
tar -czf "$ARCHIVE" --warning=no-file-changed --ignore-failed-read $SOURCE_DIRS 2>>"$LOG_FILE" || {
  log "ERROR: tar failed"
  exit 1
}
log "Created: $ARCHIVE ($(du -h "$ARCHIVE" | awk '{print $1}'))"

# delete older archives
if [[ "${RETENTION_DAYS:-0}" -gt 0 ]]; then
  log "Pruning backups older than $RETENTION_DAYS days..."
  find "$BACKUP_DEST" -name 'backup_*.tar.gz' -type f -mtime +"$RETENTION_DAYS" -print -delete | tee -a "$LOG_FILE" || true
fi

log "Backup complete."
