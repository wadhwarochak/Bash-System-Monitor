
#!/bin/bash

# ==================================================
# Project    : Bash System Monitor
# Module     : Log Management
# Script     : log_archiver.sh
# Purpose    : Compress and archive old/large logs
# ==================================================

# ------------------------------------------
# 1. PROJECT CONFIGURATION
# ------------------------------------------

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

LOG_DIR="$PROJECT_DIR/logs"
DAILY_DIR="$LOG_DIR/daily"
ARCHIVE_DIR="$PROJECT_DIR/archive/daily"

RETENTION_DAYS=7
MAX_SIZE_MB=5
MAX_SIZE_BYTES=$((MAX_SIZE_MB * 1024 * 1024))

# Default mode is DRY RUN
MODE="DRY_RUN"

# ------------------------------------------
# 2. PROCESS COMMAND LINE ARGUMENTS
# ------------------------------------------

case "${1:-}" in
    --execute)
        MODE="EXECUTE"
        ;;
    --dry-run|"")
        MODE="DRY_RUN"
        ;;
    --help)
        echo "Usage: $0 [--dry-run | --execute]"
        exit 0
        ;;
    *)
        echo "Invalid argument: $1"
        echo "Use --help for usage."
        exit 1
        ;;
esac

# ------------------------------------------
# 3. VALIDATE DIRECTORIES
# ------------------------------------------

if [[ ! -d "$DAILY_DIR" ]]; then
    echo "ERROR: Daily log directory not found."
    exit 1
fi

mkdir -p "$ARCHIVE_DIR"

# ------------------------------------------
# 4. INITIALIZE COUNTERS
# ------------------------------------------

TOTAL_FILES=0
ARCHIVE_CANDIDATES=0
ARCHIVED_FILES=0
SKIPPED_FILES=0
FAILED_FILES=0

CURRENT_TIME=$(date +%s)

# ------------------------------------------
# 5. DISPLAY EXECUTION INFORMATION
# ------------------------------------------

echo ""
echo "=========================================="
echo "          LINUX LOG ARCHIVER"
echo "=========================================="

echo "Execution Mode : $MODE"
echo "Retention Days : $RETENTION_DAYS"
echo "Maximum Size   : ${MAX_SIZE_MB} MB"
echo "Source         : $DAILY_DIR"
echo "Destination    : $ARCHIVE_DIR"

echo "=========================================="
echo ""

# ------------------------------------------
# 6. PROCESS DAILY LOG FILES
# ------------------------------------------

while IFS= read -r -d '' file
do

    TOTAL_FILES=$((TOTAL_FILES + 1))

    filename=$(basename "$file")

    # Extract date from filename
    file_date=$(echo "$filename" | sed -nE \
        's/^application_([0-9]{4}-[0-9]{2}-[0-9]{2})\.log$/\1/p')

    # Validate filename date
    if [[ -z "$file_date" ]]; then
        echo "SKIPPED: Invalid filename: $filename"
        SKIPPED_FILES=$((SKIPPED_FILES + 1))
        continue
    fi

    # Convert filename date into epoch timestamp
    FILE_TIME=$(date -d "$file_date" +%s 2>/dev/null)

    if [[ -z "$FILE_TIME" ]]; then
        echo "SKIPPED: Invalid date: $filename"
        SKIPPED_FILES=$((SKIPPED_FILES + 1))
        continue
    fi

    # Calculate file age
    AGE_DAYS=$(( (CURRENT_TIME - FILE_TIME) / 86400 ))

    # Get file size in bytes
    FILE_SIZE=$(stat -c%s "$file")

    # Determine whether archiving is required
    REASON=""

    if (( AGE_DAYS > RETENTION_DAYS )); then
        REASON="OLDER THAN ${RETENTION_DAYS} DAYS"
    fi

    if (( FILE_SIZE > MAX_SIZE_BYTES )); then
        if [[ -n "$REASON" ]]; then
            REASON="$REASON AND LARGER THAN ${MAX_SIZE_MB} MB"
        else
            REASON="LARGER THAN ${MAX_SIZE_MB} MB"
        fi
    fi

    # Keep files that do not meet criteria
    if [[ -z "$REASON" ]]; then
        SKIPPED_FILES=$((SKIPPED_FILES + 1))
        continue
    fi

    ARCHIVE_CANDIDATES=$((ARCHIVE_CANDIDATES + 1))

    archive_file="$ARCHIVE_DIR/${filename}.gz"

    echo "------------------------------------------"
    echo "File   : $filename"
    echo "Age    : $AGE_DAYS days"
    echo "Size   : $((FILE_SIZE / 1024)) KB"
    echo "Reason : $REASON"

    # Check whether archive already exists
    if [[ -f "$archive_file" ]]; then
        echo "Status : SKIPPED - Archive already exists"
        SKIPPED_FILES=$((SKIPPED_FILES + 1))
        continue
    fi

    # --------------------------------------
    # DRY RUN MODE
    # --------------------------------------

    if [[ "$MODE" == "DRY_RUN" ]]; then

        echo "Status : WOULD BE ARCHIVED"

    # --------------------------------------
    # EXECUTION MODE
    # --------------------------------------

    else

        if gzip -c "$file" > "$archive_file" &&
           gzip -t "$archive_file"; then

            rm -- "$file"

            echo "Status : ARCHIVED SUCCESSFULLY"

            ARCHIVED_FILES=$((ARCHIVED_FILES + 1))

        else

            rm -f "$archive_file"

            echo "Status : ARCHIVING FAILED"

            FAILED_FILES=$((FAILED_FILES + 1))

        fi

    fi

done < <(find "$DAILY_DIR" -maxdepth 1 -type f \
    -name 'application_*.log' -print0)

# ------------------------------------------
# 7. EXECUTION SUMMARY
# ------------------------------------------

echo ""
echo "=========================================="
echo "             ARCHIVER SUMMARY"
echo "=========================================="

echo "Execution Mode    : $MODE"
echo "Total Files       : $TOTAL_FILES"
echo "Archive Candidates: $ARCHIVE_CANDIDATES"
echo "Archived Files    : $ARCHIVED_FILES"
echo "Skipped Files     : $SKIPPED_FILES"
echo "Failed Files      : $FAILED_FILES"

if [[ "$MODE" == "DRY_RUN" ]]; then
    echo ""
    echo "No files were modified."
    echo "Run with --execute to perform archiving."
fi

echo "=========================================="
