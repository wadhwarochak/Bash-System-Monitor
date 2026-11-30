
#!/bin/bash

# ==========================================
# CPU MONITORING SCRIPT
# Module 02 - System Monitoring
# ==========================================

# Project configuration
PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/monitoring.conf"

# Load configuration
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found!"
    exit 1
fi

source "$CONFIG_FILE"

# Validate thresholds
if [[ ! "$CPU_WARNING_THRESHOLD" =~ ^[0-9]+$ ]] ||
   [[ ! "$CPU_CRITICAL_THRESHOLD" =~ ^[0-9]+$ ]] ||
   (( CPU_WARNING_THRESHOLD >= CPU_CRITICAL_THRESHOLD )) ||
   (( CPU_CRITICAL_THRESHOLD > 100 )); then

    echo "ERROR: Invalid CPU threshold configuration"
    exit 1
fi

# ==========================================
# CPU INFORMATION
# ==========================================

echo "======================================"
echo "          CPU MONITORING"
echo "======================================"

echo ""
echo "CPU INFORMATION:"
echo "----------------"

echo "CPU Cores: $(nproc)"

CPU_MODEL=$(lscpu | grep 'Model name' | cut -d ':' -f 2 | xargs)

echo "CPU Model: $CPU_MODEL"

# ==========================================
# CPU LOAD AVERAGE
# ==========================================

echo ""
echo "CPU LOAD AVERAGE:"
echo "-----------------"

uptime | awk -F'load average:' '{print $2}'

# ==========================================
# CPU UTILIZATION
# ==========================================

echo ""
echo "CPU UTILIZATION:"
echo "----------------"

CPU_STATS=$(top -bn2 | grep "%Cpu(s)" | tail -1)

echo "$CPU_STATS"

CPU_IDLE=$(echo "$CPU_STATS" | awk -F',' '{
    for (i=1; i<=NF; i++) {
        if ($i ~ / id/) {
            gsub(/[^0-9.]/, "", $i)
            print $i
        }
    }
}')

CPU_USAGE=$(awk -v idle="$CPU_IDLE" 'BEGIN {
    printf "%.2f", 100 - idle
}')

echo ""
echo "CPU Usage: $CPU_USAGE%"

# ==========================================
# CPU THRESHOLD ALERT
# ==========================================

echo ""
echo "CPU HEALTH STATUS:"
echo "------------------"

if awk -v usage="$CPU_USAGE" -v threshold="$CPU_CRITICAL_THRESHOLD" \
    'BEGIN {exit !(usage > threshold)}'
then
    echo "CRITICAL: CPU usage is above $CPU_CRITICAL_THRESHOLD%"

elif awk -v usage="$CPU_USAGE" -v threshold="$CPU_WARNING_THRESHOLD" \
    'BEGIN {exit !(usage >= threshold)}'
then
    echo "WARNING: CPU usage is at or above $CPU_WARNING_THRESHOLD%"

else
    echo "NORMAL: CPU usage is within acceptable limits"
fi

# ==========================================
# TOP CPU-CONSUMING PROCESSES
# ==========================================

echo ""
echo "TOP 10 CPU-CONSUMING PROCESSES:"
echo "-------------------------------"

ps -eo pid,ppid,comm,%cpu,%mem --sort=-%cpu | head -11

# ==========================================
# COMPLETION
# ==========================================

echo ""
echo "======================================"
echo "       CPU MONITORING COMPLETE"
echo "======================================"

