# Keyboard Maestro Setup for Text Chunker

This guide explains how to set up Keyboard Maestro macros for the Text Chunker automation.

## Prerequisites

- Keyboard Maestro installed on macOS
- Python 3 installed
- Text Chunker scripts in a known directory

## Setup Instructions

### 1. Create a New Macro Group

1. Open Keyboard Maestro Editor
2. Click the `+` button to create a new group
3. Name it "Text Chunker"
4. Set it to be available in "All Applications" or specific apps where you'll use it

### 2. Create the Following Macros

#### Macro 1: Split Clipboard into Chunks

**Trigger:** ⌃⇧S (Control + Shift + S)

**Actions:**
1. **Execute Shell Script**
   - Shell: `/bin/bash`
   - Script:
     ```bash
     cd /path/to/text-chunker
     ./text-chunker-mac.sh split
     ```
   - Display results in a window: ☑ (checked)

#### Macro 2: Paste Next Chunk

**Trigger:** ⌃⇧N (Control + Shift + N)

**Actions:**
1. **Execute Shell Script**
   - Shell: `/bin/bash`
   - Script:
     ```bash
     cd /path/to/text-chunker
     ./text-chunker-mac.sh next
     ```
   - Execute script in background: ☑ (checked)

#### Macro 3: Copy Next Chunk (No Paste)

**Trigger:** ⌃⇧C (Control + Shift + C)

**Actions:**
1. **Execute Shell Script**
   - Shell: `/bin/bash`
   - Script:
     ```bash
     cd /path/to/text-chunker
     ./text-chunker-mac.sh copy
     ```
   - Execute script in background: ☑ (checked)

#### Macro 4: Reset to First Chunk

**Trigger:** ⌃⇧R (Control + Shift + R)

**Actions:**
1. **Execute Shell Script**
   - Shell: `/bin/bash`
   - Script:
     ```bash
     cd /path/to/text-chunker
     ./text-chunker-mac.sh reset
     ```
   - Display results in a window: ☑ (checked)

#### Macro 5: Show Status

**Trigger:** ⌃⇧I (Control + Shift + I)

**Actions:**
1. **Execute Shell Script**
   - Shell: `/bin/bash`
   - Script:
     ```bash
     cd /path/to/text-chunker
     ./text-chunker-mac.sh status
     ```
   - Display results in a window: ☑ (checked)

## Important Notes

1. **Update Path:** Replace `/path/to/text-chunker` with the actual path where you've cloned/saved the text-chunker scripts.

2. **Make Script Executable:**
   ```bash
   chmod +x /path/to/text-chunker/text-chunker-mac.sh
   ```

3. **Test Python:** Ensure Python 3 is accessible:
   ```bash
   which python3
   python3 --version
   ```

## Alternative: Using AppleScript Actions

If you prefer, you can use the AppleScript version instead:

**Action:** Execute AppleScript
```applescript
set scriptPath to "/path/to/text-chunker/text-chunker.applescript"
run script alias (POSIX file scriptPath) with parameters {"split"}
```

Replace `"split"` with:
- `"split"` - Split clipboard
- `"next"` - Paste next chunk
- `"copy"` - Copy next chunk
- `"reset"` - Reset to first
- `"status"` - Show status

## Workflow Example

1. **Copy** a long document or text
2. Press **⌃⇧S** to split into chunks
3. Navigate to your destination (chat, email, etc.)
4. Press **⌃⇧N** repeatedly to paste each chunk
5. Press **⌃⇧I** to check progress
6. Press **⌃⇧R** to reset if needed

## Troubleshooting

### Macro doesn't work
- Check the script path is correct
- Verify the shell script has execute permissions
- Check Python 3 is installed and in PATH

### Python not found
- Update the script to use full Python path:
  ```bash
  /usr/local/bin/python3 chunker.py ...
  ```

### Permission errors
- Give Keyboard Maestro accessibility permissions in System Preferences → Security & Privacy → Privacy → Accessibility
