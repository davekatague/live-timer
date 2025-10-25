; Text Chunker AutoHotkey Script
; Automates text chunking workflow: split → load → cycle through paste operations
;
; Requirements:
;   - Python 3 installed and in PATH
;   - chunker.py in the same directory as this script
;
; Hotkeys:
;   Ctrl+Shift+S = Split clipboard content into chunks
;   Ctrl+Shift+N = Get next chunk and paste
;   Ctrl+Shift+C = Get next chunk to clipboard (no paste)
;   Ctrl+Shift+R = Reset to first chunk
;   Ctrl+Shift+I = Show status info

#NoEnv
#SingleInstance Force
SetWorkingDir %A_ScriptDir%

; Configuration
global PythonCmd := "python"
global ChunkerScript := "chunker.py"
global MaxChars := 4000
global Overlap := 100

; ========================================
; Hotkey: Ctrl+Shift+S - Split clipboard into chunks
; ========================================
^+s::
    clipboard_text := Clipboard
    if (clipboard_text = "") {
        MsgBox, 48, Text Chunker, Clipboard is empty!`n`nCopy some text first.
        return
    }

    ; Save clipboard to temp file
    temp_file := A_ScriptDir . "\temp_input.txt"
    FileDelete, %temp_file%
    FileAppend, %clipboard_text%, %temp_file%, UTF-8

    ; Run chunker split command
    RunWait, %ComSpec% /c %PythonCmd% "%ChunkerScript%" split "%temp_file%" %MaxChars% %Overlap% > split_output.txt 2>&1, , Hide
    FileRead, output, split_output.txt

    ; Clean up temp file
    FileDelete, %temp_file%
    FileDelete, split_output.txt

    if (ErrorLevel = 0) {
        MsgBox, 64, Text Chunker, %output%`n`nPress Ctrl+Shift+N to paste next chunk`nPress Ctrl+Shift+C to copy next chunk only
    } else {
        MsgBox, 16, Text Chunker Error, Failed to split text.`n`n%output%
    }
return

; ========================================
; Hotkey: Ctrl+Shift+N - Get next chunk and paste
; ========================================
^+n::
    RunWait, %ComSpec% /c %PythonCmd% "%ChunkerScript%" next > next_chunk.txt 2>&1, , Hide

    if (ErrorLevel = 0) {
        FileRead, chunk, next_chunk.txt
        FileDelete, next_chunk.txt

        if (chunk != "") {
            Clipboard := chunk
            Sleep, 100
            Send, ^v
            ToolTip, Chunk pasted!
            SetTimer, RemoveToolTip, 1500
        } else {
            MsgBox, 48, Text Chunker, No more chunks available.
        }
    } else {
        FileRead, error_msg, next_chunk.txt
        FileDelete, next_chunk.txt
        MsgBox, 16, Text Chunker Error, %error_msg%
    }
return

; ========================================
; Hotkey: Ctrl+Shift+C - Get next chunk to clipboard only
; ========================================
^+c::
    RunWait, %ComSpec% /c %PythonCmd% "%ChunkerScript%" next > next_chunk.txt 2>&1, , Hide

    if (ErrorLevel = 0) {
        FileRead, chunk, next_chunk.txt
        FileDelete, next_chunk.txt

        if (chunk != "") {
            Clipboard := chunk
            ToolTip, Chunk copied to clipboard!
            SetTimer, RemoveToolTip, 1500
        } else {
            MsgBox, 48, Text Chunker, No more chunks available.
        }
    } else {
        FileRead, error_msg, next_chunk.txt
        FileDelete, next_chunk.txt
        MsgBox, 16, Text Chunker Error, %error_msg%
    }
return

; ========================================
; Hotkey: Ctrl+Shift+R - Reset to first chunk
; ========================================
^+r::
    RunWait, %ComSpec% /c %PythonCmd% "%ChunkerScript%" reset > reset_output.txt 2>&1, , Hide
    FileRead, output, reset_output.txt
    FileDelete, reset_output.txt

    if (ErrorLevel = 0) {
        ToolTip, Reset to first chunk!
        SetTimer, RemoveToolTip, 1500
    } else {
        MsgBox, 16, Text Chunker Error, %output%
    }
return

; ========================================
; Hotkey: Ctrl+Shift+I - Show status info
; ========================================
^+i::
    RunWait, %ComSpec% /c %PythonCmd% "%ChunkerScript%" status > status_output.txt 2>&1, , Hide
    FileRead, output, status_output.txt
    FileDelete, status_output.txt

    if (ErrorLevel = 0) {
        MsgBox, 64, Text Chunker Status, %output%
    } else {
        MsgBox, 16, Text Chunker Error, %output%
    }
return

; ========================================
; Helper function to remove tooltip
; ========================================
RemoveToolTip:
    SetTimer, RemoveToolTip, Off
    ToolTip
return

; ========================================
; Show help on startup
; ========================================
MsgBox, 64, Text Chunker Loaded,
(
Text Chunker is now active!

Hotkeys:
Ctrl+Shift+S = Split clipboard into chunks
Ctrl+Shift+N = Next chunk → paste
Ctrl+Shift+C = Next chunk → clipboard only
Ctrl+Shift+R = Reset to first chunk
Ctrl+Shift+I = Show status

Workflow:
1. Copy text to clipboard
2. Press Ctrl+Shift+S to split
3. Press Ctrl+Shift+N repeatedly to paste chunks
)
