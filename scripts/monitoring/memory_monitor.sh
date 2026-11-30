#!/bin/bash
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
source "$ROOT/config/monitoring.conf" || exit 1
for v in MEMORY_WARNING_THRESHOLD MEMORY_CRITICAL_THRESHOLD; do
  [[ "${!v:-}" =~ ^[0-9]+$ ]] || { echo "Invalid $v"; exit 1; }
done
(( MEMORY_WARNING_THRESHOLD < MEMORY_CRITICAL_THRESHOLD && MEMORY_CRITICAL_THRESHOLD <= 100 )) || { echo "Invalid memory thresholds"; exit 1; }
read -r TOTAL USED FREE AVAILABLE < <(free -m | awk '/^Mem:/ {print $2,$3,$4,$7}')
(( TOTAL > 0 )) || { echo "Cannot read memory"; exit 1; }
USAGE="$(awk -v t="$TOTAL" -v a="$AVAILABLE" 'BEGIN{printf "%.2f",(t-a)*100/t}')"
if awk -v u="$USAGE" -v t="$MEMORY_CRITICAL_THRESHOLD" 'BEGIN{exit !(u>t)}'; then S=CRITICAL
elif awk -v u="$USAGE" -v t="$MEMORY_WARNING_THRESHOLD" 'BEGIN{exit !(u>=t)}'; then S=WARNING
else S=NORMAL; fi
echo "===== MEMORY MONITORING ====="
echo "Total: ${TOTAL} MB | Used: ${USED} MB | Free: ${FREE} MB | Available: ${AVAILABLE} MB"
echo "Usage: $USAGE%"
echo "Warning: $MEMORY_WARNING_THRESHOLD% | Critical: $MEMORY_CRITICAL_THRESHOLD%"
echo "Status: $S"
echo "Swap:"
free -h | awk '/^Swap:/'
echo "Top memory processes:"
ps -eo pid,comm,%mem,rss --sort=-%mem | head -11
