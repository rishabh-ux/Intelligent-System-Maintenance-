#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
B="$ROOT/bin"
L="$ROOT/logs"; mkdir -p "$L"

pause(){ read -rp "Press Enter to continue..."; }

while true; do
  clear
  cat <<'MENU'
========== System Maintenance (WSL Ubuntu) ==========
1) Run Backup now
2) Preview System Update & Cleanup
3) Apply System Update & Cleanup
4) Run Log Monitor
5) Show latest logs
6) Exit
=====================================================
MENU
  read -rp "Choose [1-6]: " c
  case "$c" in
    1) "$B/backup.sh"; pause;;
    2) "$B/update_cleanup.sh"; pause;;
    3) read -rp "Apply updates? (y/N): " yn; [[ "$yn" =~ ^[Yy]$ ]] && "$B/update_cleanup.sh" --apply || echo "Skipped"; pause;;
    4) "$B/log_monitor.sh" || true; pause;;
    5) echo -e "\n--- backup.log ---"; tail -n 40 "$L/backup.log" 2>/dev/null || true
       echo -e "\n--- update_cleanup.log ---"; tail -n 40 "$L/update_cleanup.log" 2>/dev/null || true
       echo -e "\n--- alerts.log ---"; tail -n 40 "$L/alerts.log" 2>/dev/null || true
       pause;;
    6) exit 0;;
    *) echo "Invalid option"; sleep 1;;
  esac
done
