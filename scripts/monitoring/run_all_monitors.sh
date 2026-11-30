#!/bin/bash
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="$ROOT/reports/monitoring"
mkdir -p "$OUT"
REPORT="$OUT/monitoring_$(date +%Y%m%d_%H%M%S).txt"
{
 echo "SYSTEM MONITORING REPORT"
 echo "Generated: $(date)"
 echo "Host: $(hostname)"
 for name in system_info cpu_monitor memory_monitor disk_monitor process_monitor; do
   echo
   echo "========== $name =========="
   "$ROOT/scripts/monitoring/$name.sh" 2>&1
   rc=$?
   (( rc == 0 )) || echo "ERROR: $name exited with code $rc"
 done
} | tee "$REPORT"
echo "Report saved: $REPORT"
