#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STATE="$ROOT/.state"
LOG_DIR="$ROOT/logs"
mkdir -p "$STATE" "$LOG_DIR"
ALERT_LOG="$LOG_DIR/alerts.log"
LAST_FILE="$STATE/last_check.timestamp"
DISK_THRESHOLD=85   # warn if any partition >= 85%

alert(){ echo "[$(date +'%F %T')] ALERT: $*" | tee -a "$ALERT_LOG" >&2; }
info(){  echo "[$(date +'%F %T')] INFO: $*"  | tee -a "$ALERT_LOG"; }

SINCE="1 hour ago"
[[ -f "$LAST_FILE" ]] && SINCE="@$(cat "$LAST_FILE")"

# 1) Kernel / system messages via dmesg (WSL-friendly)
DM=""
if dmesg --help 2>&1 | grep -q -- '--since'; then
  DM="$(dmesg --color=never --since "$SINCE" || true)"
else
  DM="$(dmesg --color=never | tail -n 200 || true)"
fi
ERRS="$(echo "$DM" | grep -Ei 'error|failed|panic|oom' || true)"

BAD=0
if [[ -n "$ERRS" ]]; then
  alert "System errors found since last check:"
  echo "$ERRS" | sed 's/^/    /' | tee -a "$ALERT_LOG" >/dev/null
  BAD=1
else
  info "No new high-priority errors."
fi

# 2) Disk usage
while read -r fs use mnt; do
  u="${use%%%}"
  if (( u >= DISK_THRESHOLD )); then
    alert "Disk usage high: $mnt at ${u}%"
    BAD=1
  fi
done < <(df -P -h | awk 'NR>1 {print $1, $5, $6}')

date +%s > "$LAST_FILE"

if (( BAD )); then exit 1; fi
info "All checks OK."
