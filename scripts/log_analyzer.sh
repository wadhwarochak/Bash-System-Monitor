
#!/bin/bash

# Linux System Monitor
# Module: Log Analyzer

LOG_FILE="logs/application.log"
REPORT_DIR="reports/daily"

mkdir -p "$REPORT_DIR"

REPORT_FILE="$REPORT_DIR/log_report_$(date +%Y%m%d_%H%M%S).txt"

# Check whether log file exists
if [[ ! -f "$LOG_FILE" ]]; then
    echo "ERROR: Log file not found!"
    exit 1
fi

# Count log entries
total=$(wc -l < "$LOG_FILE")

info=$(grep -c "INFO" "$LOG_FILE")
warning=$(grep -c "WARNING" "$LOG_FILE")
error=$(grep -c "ERROR" "$LOG_FILE")
critical=$(grep -c "CRITICAL" "$LOG_FILE")

# Generate report
{
    echo "=================================="
    echo " LINUX SYSTEM MONITOR - LOG REPORT"
    echo "=================================="
    echo "Generated: $(date)"
    echo ""
    echo "Total Log Entries : $total"
    echo "INFO              : $info"
    echo "WARNING           : $warning"
    echo "ERROR             : $error"
    echo "CRITICAL          : $critical"
    echo ""
    echo "LATEST 10 ERRORS"
    echo "=================================="

    grep -E "ERROR|CRITICAL" "$LOG_FILE" | tail -10

} > "$REPORT_FILE"

echo "Log analysis completed!"
echo "Report generated: $REPORT_FILE"
