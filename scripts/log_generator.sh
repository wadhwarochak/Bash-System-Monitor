
#!/bin/bash

# ==================================================
# Project    : Linux System Monitor
# Module     : Log Generator
# Script     : log_generator.sh
# Purpose    : Generate consolidated and daily logs
# ==================================================

# ------------------------------------------
# 1. IDENTIFY PROJECT DIRECTORY
# ------------------------------------------

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# ------------------------------------------
# 2. CONFIGURATION
# ------------------------------------------

LOG_DIR="$PROJECT_DIR/logs"
DAILY_DIR="$LOG_DIR/daily"

TOTAL_ENTRIES=100

# ------------------------------------------
# 3. CREATE DIRECTORIES
# ------------------------------------------

mkdir -p "$LOG_DIR"
mkdir -p "$DAILY_DIR"

# ------------------------------------------
# 4. DEFINE LOG FILES
# ------------------------------------------

LOG_FILE="$LOG_DIR/application.log"

TODAY=$(date '+%Y-%m-%d')

DAILY_LOG="$DAILY_DIR/application_$TODAY.log"

# ------------------------------------------
# 5. DEFINE LOG MESSAGES
# ------------------------------------------

messages=(
    "INFO Order processed successfully"
    "INFO Payment completed successfully"
    "INFO Database connection established"
    "INFO Customer details retrieved"
    "WARNING Payment response delayed"
    "WARNING High response time detected"
    "WARNING Database query taking longer"
    "ERROR Database connection failed"
    "ERROR Payment transaction failed"
    "ERROR Unable to process order"
    "CRITICAL Application service unavailable"
    "CRITICAL Database server unreachable"
)

# ------------------------------------------
# 6. GENERATE LOG ENTRIES
# ------------------------------------------

echo "Starting log generation..."

for ((i=1; i<=TOTAL_ENTRIES; i++))
do
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    order_id=$((1000 + RANDOM % 9000))

    index=$((RANDOM % ${#messages[@]}))

    log_entry="$timestamp ${messages[$index]} - Order ID: $order_id"

    # Consolidated log
    echo "$log_entry" >> "$LOG_FILE"

    # Daily log
    echo "$log_entry" >> "$DAILY_LOG"
done

# ------------------------------------------
# 7. DISPLAY EXECUTION SUMMARY
# ------------------------------------------

echo ""
echo "=========================================="
echo "       LOG GENERATION SUMMARY"
echo "=========================================="

echo "Project Directory : $PROJECT_DIR"
echo "Generation Date   : $TODAY"
echo "Entries Generated : $TOTAL_ENTRIES"

echo ""
echo "Consolidated Log:"
echo "$LOG_FILE"

echo ""
echo "Daily Log:"
echo "$DAILY_LOG"

echo ""
echo "Total Consolidated Entries:"
wc -l < "$LOG_FILE"

echo ""
echo "Total Today's Entries:"
wc -l < "$DAILY_LOG"

echo "=========================================="
echo "Log generation completed successfully!"
echo "=========================================="
