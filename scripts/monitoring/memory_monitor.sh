
#!/bin/bash

# ==========================================
# MEMORY MONITORING SCRIPT
# Module 02 - System Monitoring
# ==========================================

# Locate project directory
PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/monitoring.conf"

# Check configuration file
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found!"
    exit 1
fi

# Load configuration
source "$CONFIG_FILE"

# Validate thresholds
if ! [[ "$MEMORY_WARNING_THRESHOLD" =~ ^[0-9]+$ ]] || \
   ! [[ "$MEMORY_CRITICAL_THRESHOLD" =~ ^[0-9]+$ ]]; then
    echo "ERROR: Memory thresholds must be numeric."
    exit 1
fi

if (( MEMORY_WARNING_THRESHOLD >= MEMORY_CRITICAL_THRESHOLD || MEMORY_CRITICAL_THRESHOLD > 100 )); then
    echo "ERROR: Invalid memory thresholds."
    exit 1
fi

# Collect memory information
TOTAL=$(free -m | awk '/^Mem:/ {print $2}')
USED=$(free -m | awk '/^Mem:/ {print $3}')
FREE=$(free -m | awk '/^Mem:/ {print $4}')
AVAILABLE=$(free -m | awk '/^Mem:/ {print $7}')

# Calculate memory utilization
MEMORY_USAGE=$(awk -v total="$TOTAL" -v available="$AVAILABLE" \
    'BEGIN {printf "%.2f", ((total-available)/total)*100}')

# Determine alert status
if awk -v usage="$MEMORY_USAGE" -v threshold="$MEMORY_CRITICAL_THRESHOLD" \
    'BEGIN {exit !(usage > threshold)}'; then
    STATUS="CRITICAL"
elif awk -v usage="$MEMORY_USAGE" -v threshold="$MEMORY_WARNING_THRESHOLD" \
    'BEGIN {exit !(usage >= threshold)}'; then
    STATUS="WARNING"
else
    STATUS="NORMAL"
fi

echo "======================================"
echo "        MEMORY MONITORING"
echo "======================================"

echo ""
echo "MEMORY INFORMATION:"
echo "-------------------"
echo "Total Memory     : ${TOTAL} MB"
echo "Used Memory      : ${USED} MB"
echo "Free Memory      : ${FREE} MB"
echo "Available Memory : ${AVAILABLE} MB"

echo ""
echo "MEMORY UTILIZATION:"
echo "-------------------"
echo "Memory Usage: ${MEMORY_USAGE}%"

echo ""
echo "THRESHOLD CONFIGURATION:"
echo "------------------------"
echo "Warning Threshold  : ${MEMORY_WARNING_THRESHOLD}%"
echo "Critical Threshold : ${MEMORY_CRITICAL_THRESHOLD}%"

echo ""
echo "MEMORY ALERT STATUS:"
echo "-------------------"
echo "Status: $STATUS"

echo ""
echo "SWAP INFORMATION:"
echo "-----------------"
free -h | awk '/^Swap:/ {
    print "Total Swap : " $2
    print "Used Swap  : " $3
    print "Free Swap  : " $4
}'

echo ""
echo "TOP 10 MEMORY-CONSUMING PROCESSES:"
echo "---------------------------------"
ps -eo pid,comm,%mem,rss --sort=-%mem | head -11

echo ""
echo "======================================"
echo "      MEMORY MONITORING COMPLETE"
echo "======================================"


