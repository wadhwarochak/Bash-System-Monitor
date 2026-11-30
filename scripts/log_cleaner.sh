
#!/bin/bash

# ==================================================
# Project    : Bash System Monitor
# Module     : Log Management
# Script     : log_cleaner.sh
# Purpose    : Delete expired compressed log archives
# ==================================================

# ------------------------------------------
# 1. PROJECT CONFIGURATION
# ------------------------------------------

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ARCHIVE_DIR="$PROJECT_DIR/archive/daily"

RETENTION_DAYS=30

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
        exit 1
        ;;
esac

# ------------------------------------------
# 3. VALIDATE ARCHIVE DIRECTORY
# ------------------------------------------

if [[ ! -d "$ARCHIVE_DIR" ]]; then
    echo "ERROR: Archive directory not found!"
    exit 1
fi

# ------------------------------------------
# 4. INITIALIZE COUNTERS
# ------------------------------------------

TOTAL_FILES=0
EXPIRED_FILES=0
DELETED_FILES=0
KEPT_FILES=0
SKIPPED_FILES=0
FAILED_FILES=0
STORAGE_RECLAIMED=0

CURRENT_TIME=$(date +%s)

# ------------------------------------------
# 5. DISPLAY EXECUTION DETAILS
# ------------------------------------------

echo ""
echo "=========================================="
echo "             LOG CLEANER"
echo "=========================================="

echo "Execution Mode : $MODE"
echo "Retention Days : $RETENTION_DAYS"
echo "Archive Folder : $ARCHIVE_DIR"

# ------------------------------------------
# 6. PROCESS ARCHIVE FILES
# ------------------------------------------

while IFS= read -r -d '' file
do

    TOTAL_FILES=$((TOTAL_FILES + 1))

    filename=$(basename "$file")

    # Extract date from archive filename
    file_date=$(echo "$filename" | sed -nE \
        's/^application_([0-9]{4}-[0-9]{2}-[0-9]{2})\.log\.gz$/\1/p')

    # Skip invalid filenames
    if [[ -z "$file_date" ]]; then
        echo "SKIPPED: Invalid filename: $filename"
        SKIPPED_FILES=$((SKIPPED_FILES + 1))
        continue
    fi

    # Convert date into timestamp
    FILE_TIME=$(date -d "$file_date" +%s 2>/dev/null)

    if [[ -z "$FILE_TIME" ]]; then
        echo "SKIPPED: Invalid date: $filename"
        SKIPPED_FILES=$((SKIPPED_FILES + 1))
        continue
    fi

    # Calculate age
    AGE_DAYS=$(( (CURRENT_TIME - FILE_TIME) / 86400 ))

    FILE_SIZE=$(stat -c%s "$file")

    # Keep recent archives
    if (( AGE_DAYS <= RETENTION_DAYS )); then

        echo "KEEP    : $filename | Age: $AGE_DAYS days"

        KEPT_FILES=$((KEPT_FILES + 1))

        continue
    fi

    # Identify expired archives
    EXPIRED_FILES=$((EXPIRED_FILES + 1))

    echo "EXPIRED : $filename | Age: $AGE_DAYS days"

    # --------------------------------------
    # DRY RUN
    # --------------------------------------

    if [[ "$MODE" == "DRY_RUN" ]]; then

        echo "ACTION  : WOULD DELETE"

    # --------------------------------------
    # ACTUAL DELETION
    # --------------------------------------

    else

        if rm -- "$file"; then

            echo "ACTION  : DELETED"

            DELETED_FILES=$((DELETED_FILES + 1))

            STORAGE_RECLAIMED=$((STORAGE_RECLAIMED + FILE_SIZE))

        else

            echo "ACTION  : DELETE FAILED"

            FAILED_FILES=$((FAILED_FILES + 1))

        fi

    fi

done < <(find "$ARCHIVE_DIR" -maxdepth 1 -type f \
    -name '*.gz' -print0)

# ------------------------------------------
# 7. DISPLAY SUMMARY
# ------------------------------------------

echo ""
echo "=========================================="
echo "             CLEANER SUMMARY"
echo "=========================================="

echo "Execution Mode   : $MODE"
echo "Total Files      : $TOTAL_FILES"
echo "Expired Files    : $EXPIRED_FILES"
echo "Kept Files       : $KEPT_FILES"
echo "Deleted Files    : $DELETED_FILES"
echo "Skipped Files    : $SKIPPED_FILES"
echo "Failed Files     : $FAILED_FILES"

echo "Storage Reclaimed: $((STORAGE_RECLAIMED / 1024)) KB"

if [[ "$MODE" == "DRY_RUN" ]]; then
    echo ""
    echo "No files were deleted."
    echo "Use --execute to perform cleanup."
fi

echo "=========================================="
