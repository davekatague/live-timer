-- Text Chunker AppleScript
-- Automates text chunking workflow: split → load → cycle through paste operations
--
-- This script provides the same functionality as the AutoHotkey version for Mac users
-- Can be used standalone or integrated with Keyboard Maestro
--
-- Functions:
--   - splitClipboard(): Split clipboard content into chunks
--   - pasteNextChunk(): Get next chunk and paste
--   - copyNextChunk(): Get next chunk to clipboard only
--   - resetChunks(): Reset to first chunk
--   - showStatus(): Display current status

-- Configuration
property scriptPath : POSIX path of (path to me)
property scriptDir : do shell script "dirname " & quoted form of scriptPath
property pythonCmd : "python3"
property chunkerScript : scriptDir & "/chunker.py"
property maxChars : 4000
property overlap : 100

-- Main handler - can be called with different actions
on run {action}
	if action is {} then
		set action to "menu"
	else
		set action to item 1 of action
	end if

	if action is "split" then
		splitClipboard()
	else if action is "next" then
		pasteNextChunk()
	else if action is "copy" then
		copyNextChunk()
	else if action is "reset" then
		resetChunks()
	else if action is "status" then
		showStatus()
	else
		showMenu()
	end if
end run

-- Show interactive menu
on showMenu()
	set actionChoice to choose from list {"Split Clipboard", "Paste Next Chunk", "Copy Next Chunk", "Reset to First", "Show Status"} with prompt "Text Chunker - Select Action:" default items {"Paste Next Chunk"}

	if actionChoice is false then return

	set selectedAction to item 1 of actionChoice

	if selectedAction is "Split Clipboard" then
		splitClipboard()
	else if selectedAction is "Paste Next Chunk" then
		pasteNextChunk()
	else if selectedAction is "Copy Next Chunk" then
		copyNextChunk()
	else if selectedAction is "Reset to First" then
		resetChunks()
	else if selectedAction is "Show Status" then
		showStatus()
	end if
end showMenu

-- Split clipboard content into chunks
on splitClipboard()
	try
		set clipboardText to the clipboard as text
	on error
		display dialog "Clipboard is empty or doesn't contain text!" buttons {"OK"} default button "OK" with icon stop
		return
	end try

	-- Save clipboard to temp file
	set tempFile to scriptDir & "/temp_input.txt"
	do shell script "echo " & quoted form of clipboardText & " > " & quoted form of tempFile

	-- Run chunker split command
	set splitCmd to pythonCmd & " " & quoted form of chunkerScript & " split " & quoted form of tempFile & " " & maxChars & " " & overlap & " 2>&1"

	try
		set output to do shell script "cd " & quoted form of scriptDir & " && " & splitCmd
		do shell script "rm -f " & quoted form of tempFile

		display dialog output buttons {"OK"} default button "OK" with icon note with title "Text Chunker"
	on error errMsg
		do shell script "rm -f " & quoted form of tempFile
		display dialog "Error splitting text:" & return & return & errMsg buttons {"OK"} default button "OK" with icon stop
	end try
end splitClipboard

-- Get next chunk and paste
on pasteNextChunk()
	set chunk to getNextChunk()

	if chunk is not "" then
		set the clipboard to chunk
		delay 0.1

		-- Simulate Cmd+V paste
		tell application "System Events"
			keystroke "v" using command down
		end tell

		display notification "Chunk pasted!" with title "Text Chunker"
	else
		display dialog "No chunks available. Split some text first!" buttons {"OK"} default button "OK" with icon note
	end if
end pasteNextChunk

-- Get next chunk to clipboard only
on copyNextChunk()
	set chunk to getNextChunk()

	if chunk is not "" then
		set the clipboard to chunk
		display notification "Chunk copied to clipboard!" with title "Text Chunker"
	else
		display dialog "No chunks available. Split some text first!" buttons {"OK"} default button "OK" with icon note
	end if
end copyNextChunk

-- Reset to first chunk
on resetChunks()
	set resetCmd to pythonCmd & " " & quoted form of chunkerScript & " reset 2>&1"

	try
		do shell script "cd " & quoted form of scriptDir & " && " & resetCmd
		display notification "Reset to first chunk!" with title "Text Chunker"
	on error errMsg
		display dialog "Error resetting chunks:" & return & return & errMsg buttons {"OK"} default button "OK" with icon stop
	end try
end resetChunks

-- Show current status
on showStatus()
	set statusCmd to pythonCmd & " " & quoted form of chunkerScript & " status 2>&1"

	try
		set output to do shell script "cd " & quoted form of scriptDir & " && " & statusCmd
		display dialog output buttons {"OK"} default button "OK" with icon note with title "Text Chunker Status"
	on error errMsg
		display dialog "Error getting status:" & return & return & errMsg buttons {"OK"} default button "OK" with icon stop
	end try
end showStatus

-- Helper: Get next chunk
on getNextChunk()
	set nextCmd to pythonCmd & " " & quoted form of chunkerScript & " next 2>&1"

	try
		set chunk to do shell script "cd " & quoted form of scriptDir & " && " & nextCmd
		return chunk
	on error errMsg
		return ""
	end try
end getNextChunk
