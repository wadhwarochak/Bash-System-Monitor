#!/bin/bash
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
source "$ROOT/config/monitoring.conf" || exit 1
COUNT="${TOP_PROCESS_COUNT:-10}"
[[ "$COUNT" =~ ^[0-9]+$ ]] && (( COUNT > 0 )) || { echo "Invalid TOP_PROCESS_COUNT"; exit 1; }
echo "===== PROCESS MONITORING ====="
echo "Running processes: $(ps -e --no-headers | wc -l)"
echo "Top processes by CPU:"
ps -eo pid,ppid,user,comm,%cpu,%mem --sort=-%cpu | head -n "$((COUNT+1))"
echo "Top processes by memory:"
ps -eo pid,ppid,user,comm,%cpu,%mem --sort=-%mem | head -n "$((COUNT+1))"
