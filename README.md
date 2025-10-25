# Text Chunker

Automated text chunking solution for splitting large text into manageable chunks and cycling through paste operations. Perfect for:

- Pasting long documents into chat applications with character limits
- Breaking up large texts for AI assistants (ChatGPT, Claude, etc.)
- Splitting content for social media posts
- Any scenario where you need to break text into smaller pieces

## Features

- **Smart Chunking:** Splits text at natural boundaries (paragraphs, sentences, words)
- **Configurable Size:** Set custom chunk size and overlap
- **State Management:** Automatically tracks your position through chunks
- **Cross-Platform:** Works on Windows (AutoHotkey) and Mac (Keyboard Maestro/AppleScript)
- **Hotkey-Driven:** Fast keyboard shortcuts for split → paste workflow
- **Visual Feedback:** Notifications and status indicators

## Quick Start

### Windows (AutoHotkey)

1. **Install Requirements:**
   - Python 3: https://www.python.org/downloads/
   - AutoHotkey: https://www.autohotkey.com/

2. **Setup:**
   ```bash
   # Clone/download this repository
   cd text-chunker
   ```

3. **Run:**
   - Double-click `text-chunker.ahk`
   - Script will show hotkey guide on startup

4. **Use:**
   - Copy text to clipboard
   - Press `Ctrl+Shift+S` to split
   - Press `Ctrl+Shift+N` to paste next chunk
   - Repeat until done!

### Mac (Keyboard Maestro)

1. **Install Requirements:**
   - Python 3 (usually pre-installed)
   - Keyboard Maestro: https://www.keyboardmaestro.com/

2. **Setup:**
   ```bash
   # Clone/download this repository
   cd text-chunker
   chmod +x text-chunker-mac.sh
   ```

3. **Configure Keyboard Maestro:**
   - See [KEYBOARD-MAESTRO-SETUP.md](KEYBOARD-MAESTRO-SETUP.md) for detailed instructions

4. **Use:**
   - Copy text to clipboard
   - Press `Ctrl+Shift+S` to split
   - Press `Ctrl+Shift+N` to paste next chunk
   - Repeat until done!

### Mac (Shell Script - No Keyboard Maestro)

```bash
# Make executable
chmod +x text-chunker-mac.sh

# Interactive menu
./text-chunker-mac.sh

# Or use directly
./text-chunker-mac.sh split   # Split clipboard
./text-chunker-mac.sh next    # Paste next chunk
./text-chunker-mac.sh status  # Show progress
```

## Keyboard Shortcuts

| Action | Windows | Mac | Description |
|--------|---------|-----|-------------|
| Split clipboard | `Ctrl+Shift+S` | `⌃⇧S` | Split clipboard text into chunks |
| Paste next | `Ctrl+Shift+N` | `⌃⇧N` | Get next chunk and paste |
| Copy only | `Ctrl+Shift+C` | `⌃⇧C` | Copy next chunk (no paste) |
| Reset | `Ctrl+Shift+R` | `⌃⇧R` | Reset to first chunk |
| Status | `Ctrl+Shift+I` | `⌃⇧I` | Show current progress |

## Python CLI Reference

The core `chunker.py` can also be used standalone:

### Split Text File

```bash
python chunker.py split input.txt [max_chars] [overlap]

# Examples:
python chunker.py split document.txt          # Use defaults (4000 chars, 100 overlap)
python chunker.py split document.txt 3000     # 3000 char chunks
python chunker.py split document.txt 5000 200 # 5000 chars, 200 char overlap
```

### Get Next Chunk

```bash
python chunker.py next
# Outputs the next chunk to stdout (perfect for piping)
```

### Show Status

```bash
python chunker.py status
# Shows: progress, total chunks, current position, remaining
```

### Reset to First

```bash
python chunker.py reset
```

### List All Chunks

```bash
python chunker.py list
# Shows all chunks with preview and current position indicator
```

## Configuration

### Chunk Size

Default: 4000 characters

Adjust in automation scripts:
- **AutoHotkey:** Edit `MaxChars` variable in `text-chunker.ahk`
- **Mac:** Edit `maxChars` in `text-chunker.applescript` or pass as parameter to shell script
- **Python:** Pass as argument: `python chunker.py split file.txt 5000`

### Overlap

Default: 100 characters

Overlap ensures context continuity between chunks. Adjust similarly to chunk size.

## How It Works

1. **Split Phase:**
   - Takes input text (from file or clipboard)
   - Splits into chunks at natural boundaries
   - Saves chunks to `chunks.json` with state tracking

2. **Paste Phase:**
   - Reads current chunk from `chunks.json`
   - Copies to clipboard
   - Optionally pastes automatically
   - Increments position counter
   - Saves state

3. **Smart Boundaries:**
   - Prefers to break at paragraph breaks (`\n\n`)
   - Falls back to sentence endings (`. `, `! `, `? `)
   - Finally breaks at word boundaries (spaces)
   - Never breaks mid-word

## Use Cases

### Example 1: Chat with Character Limits

```
1. Copy your long document
2. Ctrl+Shift+S to split
3. Open chat application
4. Ctrl+Shift+N (paste)
5. Send message
6. Ctrl+Shift+N (next chunk)
7. Send message
8. Repeat until done
```

### Example 2: AI Assistant Prompts

```
1. Prepare long context/document
2. Copy and split
3. In ChatGPT/Claude:
   - Paste chunk 1: "I'm sending a long document in parts. Part 1:"
   - Paste chunk 2: "Part 2:"
   - Continue...
   - Final chunk: "This is the last part. [Your question]"
```

### Example 3: Email Composition

```
1. Write long email draft
2. Split into sections
3. Paste sections into different email fields or messages
```

## Workflow Integration

### With Alfred (Mac)

Create Alfred workflow that triggers shell script:

```bash
/path/to/text-chunker-mac.sh {query}
```

### With Raycast (Mac)

Create script command:

```bash
#!/bin/bash
# @raycast.title Next Chunk
# @raycast.mode silent
cd /path/to/text-chunker && ./text-chunker-mac.sh next
```

### With Hammerspoon (Mac)

```lua
hs.hotkey.bind({"ctrl", "shift"}, "N", function()
  os.execute("cd /path/to/text-chunker && ./text-chunker-mac.sh next")
end)
```

## Files

- `chunker.py` - Core Python script for text chunking logic
- `text-chunker.ahk` - AutoHotkey automation for Windows
- `text-chunker.applescript` - AppleScript automation for Mac
- `text-chunker-mac.sh` - Shell script wrapper for Mac
- `chunks.json` - Auto-generated state file (don't edit manually)
- `KEYBOARD-MAESTRO-SETUP.md` - Detailed Keyboard Maestro setup guide

## Troubleshooting

### "Python not found" error

**Windows:**
- Install Python from python.org
- Check "Add Python to PATH" during installation
- Restart AutoHotkey script

**Mac:**
```bash
# Check Python installation
which python3
python3 --version

# If not found, install via Homebrew
brew install python3
```

### Chunks not pasting

**Windows:**
- Ensure AutoHotkey is running (check system tray)
- Try `Ctrl+Shift+C` (copy only) then paste manually

**Mac:**
- Check System Preferences → Security & Privacy → Accessibility
- Grant permissions to Keyboard Maestro or Terminal
- Try using `copy` instead of `next` action

### Chunk size issues

- Adjust `max_chars` parameter when splitting
- For chat apps, check their character limit and set chunk size slightly below
- Common limits: Discord (2000), Slack (4000), Twitter (280)

### Lost position in chunks

```bash
# Check current status
python chunker.py status

# Reset if needed
python chunker.py reset

# List all chunks to see position
python chunker.py list
```

## Advanced Usage

### Custom Chunking Strategy

Edit `chunker.py` to modify chunking logic:

```python
def chunk_text(self, text):
    # Modify boundary detection logic here
    # Current: paragraph → sentence → word
```

### Integration with Other Tools

Pipe output to other commands:

```bash
# Copy next chunk to system clipboard (Linux)
python chunker.py next | xclip -selection clipboard

# Save next chunk to file
python chunker.py next > current_chunk.txt

# Count words in next chunk
python chunker.py next | wc -w
```

### Batch Processing

```python
from chunker import TextChunker

chunker = TextChunker(max_chars=3000, overlap=50)
chunks = chunker.chunk_text(long_text)

for i, chunk in enumerate(chunks):
    print(f"Chunk {i+1}:")
    print(chunk)
    print("-" * 80)
```

## Contributing

Suggestions and improvements welcome! Common enhancement ideas:

- Support for other platforms (Linux with xdotool)
- Web interface for chunking
- Browser extension version
- Chunk by token count (for AI models)
- Support for markdown/code-aware chunking

## License

MIT License - feel free to use and modify as needed.

## Credits

Created to solve the common problem of pasting long content into applications with character limits. Inspired by the need to efficiently interact with AI assistants and chat platforms.
