#!/bin/bash

# 1. Get the folder where the_file.sh lives (.../program_tool/modules)
MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# 2. Step up one level to the main program_tool folder
SCRIPT_DIR="$(dirname "$MODULE_DIR")"
# 3. Point to cheats folder cleanly!
CHEAT_DIR="$SCRIPT_DIR/cheats/Terminal"

# Set output directory to existing cheat folder
OUTPUT_DIR="$CHEAT_DIR"

echo "==========================================="
echo "WARNING!!! This only needs to be done once."
read -p "Are you sure you want to continue? (Y)es/(n)o: " answer
echo "==========================================="

# Convert input to lowercase and check choice
# Convert input to lowercase and check choice
case "${answer,,}" in
    y|yes)
        echo "Proceeding with extraction..."

        # Create the directory if it doesn't exist yet
        mkdir -p "$OUTPUT_DIR"
        
        # Safely empty old files from the library folder before scanning
        if [ -d "$OUTPUT_DIR" ]; then
            rm -f "$OUTPUT_DIR"/* 2>/dev/null
            echo "🧹 Cleaned out old data from library folder to prevent duplicates."
        fi
        ;;
    *)
        echo "Operation cancelled."
        exit 0
        ;;
esac


echo "Extracting installed executables from PATH..."

# Get unique installed binaries available in PATH
compgen -c | sort -u | while read -r cmd; do
    # Skip shell keywords/aliases that don't have man pages
    if ! man -w "$cmd" >/dev/null 2>&1; then
        continue
    fi

    # Extract short description line from whatis/man
   DESC_LINE=$(whatis "$cmd" 2>/dev/null | head -n 1)
    
    if [ -z "$DESC_LINE" ]; then
        continue
    fi

    # Parse out what it stands for / short description
   WHAT_IT_DOES=$(echo "$DESC_LINE" | sed -E 's/^[^-]+-\s*//')

    # Try to extract an example command from the EXAMPLES section of the man page
   MAN_TEXT=$(man "$cmd" 2>/dev/null | col -b)
   EXAMPLE=$(echo "$MAN_TEXT" | awk -v IGNORECASE=1 '
    /^EXAMPLES|^EXAMPLE|^USAGE/ { start_saving=1; next }
    /^[A-Z]/                   { if (start_saving) exit }
    start_saving               { print }
')

    
    # Fallback if no explicit EXAMPLES section exists in the man page
    if [ -z "$EXAMPLE" ]; then
        EXAMPLE="$cmd --help"
    fi

    # Sanitize command name for safe file naming (replace / with _)
   SAFE_NAME=$(echo "$cmd" | tr '/' '_')
   FILE_PATH="${OUTPUT_DIR}/${SAFE_NAME}.txt"

    # Write the individual .txt file directly into existing directory
    cat << TXT > "$FILE_PATH"
COMMAND: $cmd
STANDS FOR: $cmd
WHAT IT DOES: $WHAT_IT_DOES
EXAMPLE: $EXAMPLE
TXT

done

echo "Done! Generated individual .txt files in ${OUTPUT_DIR}/"
