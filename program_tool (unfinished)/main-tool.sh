#!/usr/bin/env bash
#main tool/toolbox for upcomming tools i make for this package
# Auto-prompt for sudo if not running as root
if [ "$EUID" -ne 0 ]; then
  exec sudo "$0" "$@"
fi

# Get the folder where this main script resides
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Interactive Menu
echo "=== Main Tool Menu ==="
echo "Select a tool to run:"

PS3="Enter your choice: "
options=("initial terminal command maker" "SDX Wiper" "Cheatsheet" "Quit")

select opt in "${options[@]}"; do
    case $opt in
        "SDX Wiper")
            "$SCRIPT_DIR/modules/sdxwiper.sh"
            break
            ;;
            
#example block for new programs
#	"Program name")
#           "$SCRIPT_DIR/modules/filename.progrlanguage"
#           break
#           ;;

	"initial terminal command maker")
            "$SCRIPT_DIR/modules/autocommandcode.sh"
            break
            ;;

	"Cheatsheet")
            "$SCRIPT_DIR/modules/cheatsheet.sh"
            break
            ;;
            
        "Quit")
            echo "Exiting..."
            break
            ;;
            
        *) 
            echo "Invalid option. Try again."
            ;;
    esac
done
