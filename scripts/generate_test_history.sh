
#!/bin/bash

# ==============================================
# Project: Bash System Monitor
# Purpose: Generate 60 days of historical logs
# ==============================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

DAILY_DIR="$PROJECT_DIR/logs/daily"

DAYS=60
NORMAL_LINES=100
LARGE_LINES=6000

# Create daily directory
mkdir -p "$DAILY_DIR"

# Log messages
messages=(
    "INFO Order processed successfully"
    "INFO Payment completed successfully"
    "INFO Database connection established"
    "WARNING Payment response delayed"
    "WARNING High response time detected"
    "ERROR Database connection failed"
    "ERROR Payment transaction failed"
    "CRITICAL Application service unavailable"
)

# Generate approximately 1 KB additional data per large entry
payload=$(printf '%1024s' '' | tr ' ' 'X')

echo "Starting historical log generation..."
echo "Target: $DAILY_DIR"
echo ""

for ((day=0; day<DAYS; day++))
do

    # Calculate historical date
    log_date=$(date -d "$((DAYS - 1 - day)) days ago" '+%Y-%m-%d')

    log_file="$DAILY_DIR/application_$log_date.log"

    # Generate 3 large files
    if (( day == 10 || day == 30 || day == 50 ))
    then
        total_lines=$LARGE_LINES
        file_type="LARGE"
    else
        total_lines=$NORMAL_LINES
        file_type="NORMAL"
    fi

    # Generate log entries
    for ((i=1; i<=total_lines; i++))
    do

        timestamp="$log_date 12:00:00"

        index=$((RANDOM % ${#messages[@]}))

        order_id=$((1000 + RANDOM % 9000))

        log_entry="$timestamp ${messages[$index]} - Order ID: $order_id"

        if [[ "$file_type" == "LARGE" ]]
        then
            echo "$log_entry - Additional Details: $payload" >> "$log_file"
        else
            echo "$log_entry" >> "$log_file"
        fi

    done

    file_size=$(du -h "$log_file" | awk '{print $1}')

    echo "$log_date | $total_lines lines | $file_type | $file_size"

done

echo ""
echo "======================================"
echo "HISTORICAL LOG GENERATION COMPLETED"
echo "======================================"

echo "Total files generated: $(find "$DAILY_DIR" -name '*.log' | wc -l)"

echo "Total storage:"
du -sh "$DAILY_DIR"

echo "======================================"
