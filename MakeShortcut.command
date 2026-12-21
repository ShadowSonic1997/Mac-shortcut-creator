#!/bin/bash

echo "========================================"
echo "       Launchpad Shortcut Creator       "
echo "========================================"
echo ""
echo "Drag and drop any file or script into this window, then press [Enter]:"
read -r FILE_PATH

# Clean up quotes and escaped spaces from drag-and-drop
FILE_PATH=$(echo "$FILE_PATH" | sed -e 's/\\ / /g' -e "s/^'//" -e "s/'$//" -e 's/^"//' -e 's/"$//')
# Remove trailing whitespace
FILE_PATH="${FILE_PATH%"${FILE_PATH##*[![:space:]]}"}"

# Verify the file exists
if [ ! -e "$FILE_PATH" ]; then
    echo ""
    echo "Error: File not found at '$FILE_PATH'."
    read -p "Press [Enter] to exit..."
    exit 1
fi

# Extract filename and remove extension for the app name
FILENAME=$(basename "$FILE_PATH")
APP_NAME="${FILENAME%.*}"
EXT="${FILENAME##*.}"

# Auto-fix execute permissions & quarantine for scripts
if [[ "$EXT" == "command" || "$EXT" == "sh" || "$EXT" == "tool" ]]; then
    echo ""
    echo "Script detected (.$EXT). Setting executable permissions..."
    chmod +x "$FILE_PATH"
    xattr -d com.apple.quarantine "$FILE_PATH" 2>/dev/null
fi

echo ""
read -p "Name for Launchpad app (press Enter for '$APP_NAME'): " CUSTOM_NAME
if [ -n "$CUSTOM_NAME" ]; then
    APP_NAME="$CUSTOM_NAME"
fi

APP_PATH="/Applications/${APP_NAME}.app"

# Check if an app with that name already exists
if [ -e "$APP_PATH" ]; then
    echo "Warning: '$APP_PATH' already exists. Overwriting..."
    rm -rf "$APP_PATH"
fi

# Create the AppleScript wrapper and compile it as an app in /Applications
osacompile -o "$APP_PATH" -e "do shell script \"open \" & quoted form of \"$FILE_PATH\""

echo ""
echo "Success! '$APP_NAME.app' has been created in /Applications."
echo "It will now appear in your Launchpad."
echo ""
read -p "Press [Enter] to close..."
