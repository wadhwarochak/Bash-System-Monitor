#!/bin/bash
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
source "$ROOT/config/monitoring.conf" || exit 1
for v in CPU_WARNING_THRESHOLD CPU_CRITICAL_THRESHOLD; do
  [[ "${!v:-}" =~ ^[0-9]+$ ]] || { echo "Invalid $v"; exit 1; }
done
(( CPU_WARNING_THRESHOLD < CPU_CRITICAL_THRESHOLD && CPU_CRITICAL_THRESHOLD <= 100 )) || { echo "Invalid CPU thresholds"; exit 1; }
LINE="$(top -bn2 | awk '/%Cpu\\(s\\)/ {x=$0} END{print x}')"
IDLE="$(awk -F, '{for(i=1;i<=NF;i++) if($i~/id/){gsub(/[^0-9.]/,"",$i);print $i;exit}}' <<< "$LINE")"
[[ "$IDLE" =~ ^[0-9]+([.][0-9]+)?$ ]] || { echo "Could not read CPU idle"; exit 1; }
USAGE="$(awk -v i="$IDLE" 'BEGIN{printf "%.2f",100-i}')"
if awk -v u="$USAGE" -v t="$CPU_CRITICAL_THRESHOLD" 'BEGIN{exit !(u>t)}'; then S=CRITICAL
elif awk -v u="$USAGE" -v t="$CPU_WARNING_THRESHOLD" 'BEGIN{exit !(u>=t)}'; then S=WARNING
else S=NORMAL; fi
echo "===== CPU MONITORING ====="
echo "Cores: $(nproc)"
echo "CPU usage: $USAGE%"
echo "Warning: $CPU_WARNING_THRESHOLD% | Critical: $CPU_CRITICAL_THRESHOLD%"
echo "Status: $S"
echo "Top CPU processes:"
ps -eo pid,ppid,comm,%cpu,%mem --sort=-%cpu | head -11
