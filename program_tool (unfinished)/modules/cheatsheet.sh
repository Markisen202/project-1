#!/usr/bin/env bash
#this is a programming library tool to help with programming(dependent on the /cheats/ folder)
# 1. Get the folder where the_file.sh lives (.../program_tool/modules)
MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# 2. Step up one level to the main program_tool folder
SCRIPT_DIR="$(dirname "$MODULE_DIR")"
# 3. Point to cheats folder cleanly!
CHEAT_DIR="$SCRIPT_DIR/cheats"
#color variables
LIGHT_BLUE='\033[1;36m'
RESET='\033[0m'

# Sets grep match highlight to bold light blue/cyan (01;36)
export GREP_COLORS='ms=01;36'

# Start the continuous search loop
while true; do
    clear
    #Print welcome message
    echo "=== Cheatsheet Tool ==="
    echo "Please type your searched command:"
    echo "(command name or explanation) [or 'q' to quit]"
    echo "=============================="

    #Wait for user input and save it in a variable
    read -r SEARCH_TERM

    # Check if the user wants to exit or go back to the main menu
    if [ "$SEARCH_TERM" = "q" ] || [ "$SEARCH_TERM" = "Q" ]; then
        echo "Exiting Cheatsheet Tool..."
        break
    fi

    # Skip processing if the input is completely empty
    if [ -z "$SEARCH_TERM" ]; then
        continue
    fi

    #Print back what they typed
    echo ""
    echo "You searched for: $SEARCH_TERM"
    echo ""

    #search command in /program_tool/cheats
    OUTPUT=$(grep -rn -i --color=always "$SEARCH_TERM" "$CHEAT_DIR")

    if [ -n "$OUTPUT" ]; then
        echo "=== Search Results ==="
        echo ""
        echo "$OUTPUT"
    else
        echo "No cheat sheet found for '$SEARCH_TERM'."
    fi

    # Pause execution so you can read results before the screen clears
    echo ""
   read -r -p "Press [Enter] to search again or 'q' to quit: " NEXT_ACTION

    # Check if the user just pressed Enter (input is empty)
    if [ "$NEXT_ACTION" = "" ]; then
        continue   # Jump straight back to the top for a new search
    else
	break      # break the loop
    # (No 'continue' is written here, so it naturally moves past the 'fi')
fi

done

