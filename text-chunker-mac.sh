#!/bin/bash
# Text Chunker Shell Script for Mac
# Provides easy command-line access to text chunking functionality

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
CHUNKER_PY="$SCRIPT_DIR/chunker.py"

# Function to get clipboard content
get_clipboard() {
    pbpaste
}

# Function to set clipboard content
set_clipboard() {
    echo -n "$1" | pbcopy
}

# Function to paste (simulate Cmd+V)
paste_clipboard() {
    osascript -e 'tell application "System Events" to keystroke "v" using command down'
}

# Main action handler
case "${1:-menu}" in
    split)
        # Split clipboard into chunks
        TEMP_FILE="$SCRIPT_DIR/temp_input.txt"
        get_clipboard > "$TEMP_FILE"

        if [ ! -s "$TEMP_FILE" ]; then
            osascript -e 'display dialog "Clipboard is empty!" buttons {"OK"} default button "OK" with icon stop'
            rm -f "$TEMP_FILE"
            exit 1
        fi

        OUTPUT=$(python3 "$CHUNKER_PY" split "$TEMP_FILE" ${2:-4000} ${3:-100} 2>&1)
        rm -f "$TEMP_FILE"

        if [ $? -eq 0 ]; then
            osascript -e "display notification \"$OUTPUT\" with title \"Text Chunker\""
            echo "$OUTPUT"
        else
            osascript -e "display dialog \"Error: $OUTPUT\" buttons {\"OK\"} default button \"OK\" with icon stop"
            exit 1
        fi
        ;;

    next)
        # Get next chunk and paste
        CHUNK=$(cd "$SCRIPT_DIR" && python3 "$CHUNKER_PY" next 2>&1)

        if [ $? -eq 0 ] && [ -n "$CHUNK" ]; then
            set_clipboard "$CHUNK"
            sleep 0.1
            paste_clipboard
            osascript -e 'display notification "Chunk pasted!" with title "Text Chunker"'
        else
            osascript -e 'display dialog "No chunks available. Split text first!" buttons {"OK"} default button "OK" with icon note'
            exit 1
        fi
        ;;

    copy)
        # Get next chunk to clipboard only
        CHUNK=$(cd "$SCRIPT_DIR" && python3 "$CHUNKER_PY" next 2>&1)

        if [ $? -eq 0 ] && [ -n "$CHUNK" ]; then
            set_clipboard "$CHUNK"
            osascript -e 'display notification "Chunk copied to clipboard!" with title "Text Chunker"'
        else
            osascript -e 'display dialog "No chunks available. Split text first!" buttons {"OK"} default button "OK" with icon note'
            exit 1
        fi
        ;;

    reset)
        # Reset to first chunk
        OUTPUT=$(cd "$SCRIPT_DIR" && python3 "$CHUNKER_PY" reset 2>&1)

        if [ $? -eq 0 ]; then
            osascript -e 'display notification "Reset to first chunk!" with title "Text Chunker"'
            echo "$OUTPUT"
        else
            osascript -e "display dialog \"Error: $OUTPUT\" buttons {\"OK\"} default button \"OK\" with icon stop"
            exit 1
        fi
        ;;

    status)
        # Show status
        OUTPUT=$(cd "$SCRIPT_DIR" && python3 "$CHUNKER_PY" status 2>&1)

        if [ $? -eq 0 ]; then
            osascript -e "display dialog \"$OUTPUT\" buttons {\"OK\"} default button \"OK\" with icon note with title \"Text Chunker Status\""
            echo "$OUTPUT"
        else
            osascript -e "display dialog \"Error: $OUTPUT\" buttons {\"OK\"} default button \"OK\" with icon stop"
            exit 1
        fi
        ;;

    menu|*)
        # Interactive menu
        CHOICE=$(osascript -e 'choose from list {"Split Clipboard", "Paste Next Chunk", "Copy Next Chunk", "Reset to First", "Show Status"} with prompt "Text Chunker - Select Action:" default items {"Paste Next Chunk"}')

        if [ "$CHOICE" != "false" ]; then
            case "$CHOICE" in
                "Split Clipboard")
                    "$0" split
                    ;;
                "Paste Next Chunk")
                    "$0" next
                    ;;
                "Copy Next Chunk")
                    "$0" copy
                    ;;
                "Reset to First")
                    "$0" reset
                    ;;
                "Show Status")
                    "$0" status
                    ;;
            esac
        fi
        ;;
esac
