#!/bin/bash

# File Organizer & Backup Script
# Author: Pranjal Agarwal

# 1) Configuration


GREEN="\e[32m"
YELLOW="\e[33m"
RESET="\e[0m"


TARGET_DIR="$HOME/organizer_backup_project/target"
BACKUP_DIR="$HOME/organizer_backup_project/backups"

# Create backup filename with timestamp
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"

echo "Target directory : $TARGET_DIR"
echo "Backup directory : $BACKUP_DIR"
echo "Backup file      : $BACKUP_FILE"

echo ""
echo "=== Organizing Files in Target Directory ==="

# Create category folders if they don't exist
mkdir -p "$TARGET_DIR/Documents" "$TARGET_DIR/Scripts" "$TARGET_DIR/Images" "$TARGET_DIR/Logs" "$TARGET_DIR/Others"

# Loop through all files in target directory
for file in "$TARGET_DIR"/*; do
    # Skip if it's a directory
    [ -d "$file" ] && continue

    case "$file" in
        *.txt|*.pdf|*.doc|*.docx)  mv "$file" "$TARGET_DIR/Documents/" ;;
        *.sh|*.py|*.js)            mv "$file" "$TARGET_DIR/Scripts/" ;;
        *.jpg|*.jpeg|*.png)        mv "$file" "$TARGET_DIR/Images/" ;;
        *.log)                     mv "$file" "$TARGET_DIR/Logs/" ;;
        *)                         mv "$file" "$TARGET_DIR/Others/" ;;
    esac
done



echo "File organization completed."


echo ""
echo "=== Creating Backup Archive ==="


# Stop if target folder is empty
if [ -z "$(ls -A "$TARGET_DIR")" ]; then
    echo "Target directory is empty, nothing to backup."
    exit 1
fi



tar -czf "$BACKUP_FILE" -C "$TARGET_DIR" .

if [ $? -eq 0 ]; then
	echo "Backup created successfully: $BACKUP_FILE"
else
    echo "Backup failed!"
fi


echo ""
echo "=== Checking Backup Retention Policy (Keep last 5 backups only) ==="


# Count and delete older backups if more than 5 exist
BACKUP_COUNT=$(ls "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null | wc -l)

if [ "$BACKUP_COUNT" -gt 5 ]; then
    echo "More than 5 backups found — deleting older ones..."
    ls -t "$BACKUP_DIR"/backup_*.tar.gz | sed -e '1,5d' | xargs -d '\n' rm -f
    echo "Old backups removed."
else
    echo "No old backups to delete — total backups: $BACKUP_COUNT"
fi


echo -e "${GREEN}"
echo "=========================================="
echo "🎉 Organizing & Backup Completed Successfully!"
echo "📌 Backup saved at: $BACKUP_FILE"
echo "=========================================="
echo -e "${RESET}"

