
#!/bin/bash

# ---------------------------------------
# Project: Linux System Monitor
# Module: Log Generator
# Purpose: Generate application logs
# ---------------------------------------

LOG_DIR="logs"
LOG_FILE="$LOG_DIR/application.log"

# Create logs directory if it does not exist
mkdir -p "$LOG_DIR"

# Define possible log messages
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

# Generate 100 log entries
for i in {1..100}
do

    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    order_id=$((1000 + RANDOM % 9000))

    index=$((RANDOM % ${#messages[@]}))

    log_entry="$timestamp ${messages[$index]} - Order ID: $order_id"

    echo "$log_entry" >> "$LOG_FILE"

done

echo "--------------------------------"
echo "Log generation completed!"
echo "Total entries generated: 100"
echo "Log file: $LOG_FILE"
echo "--------------------------------"
