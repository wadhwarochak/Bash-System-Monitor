#!/bin/bash
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
source "$ROOT/config/monitoring.conf" || exit 1
for v in DISK_WARNING_THRESHOLD DISK_CRITICAL_THRESHOLD; do
  [[ "${!v:-}" =~ ^[0-9]+$ ]] || { echo "Invalid $v"; exit 1; }
done
(( DISK_WARNING_THRESHOLD < DISK_CRITICAL_THRESHOLD && DISK_CRITICAL_THRESHOLD <= 100 )) || { echo "Invalid disk thresholds"; exit 1; }
echo "===== DISK MONITORING ====="
df -hP -x tmpfs -x devtmpfs | awk 'NR==1{print;next} {print}' | while read -r fs size used avail pct mount; do
  n="${pct%%%}"; [[ "$n" =~ ^[0-9]+$ ]] || continue
  if (( n > DISK_CRITICAL_THRESHOLD )); then status=CRITICAL
  elif (( n >= DISK_WARNING_THRESHOLD )); then status=WARNING
  else status=NORMAL; fi
  printf "%-25s %8s %8s %8s %5s %-20s %s\n" "$fs" "$size" "$used" "$avail" "$pct" "$mount" "$status"
done
echo "Warning: $DISK_WARNING_THRESHOLD% | Critical: $DISK_CRITICAL_THRESHOLD%"
