# Ollama Chat History Cleaner

A Windows batch script to safely back up, delete, and restore your local Ollama Desktop and CLI chat history without touching your downloaded AI models.

## Features

- Safe Deletion: Stops Ollama processes before modifying files so databases do not get corrupted.
- Timestamped Backups: Saves chat databases and CLI history into folders named `Ollama_Backup_YYYY-MM-DD_HH-MM-SS`.
- Interactive Restore: Lists available backups so you can restore any snapshot by typing its number.
- Backup Management: Lets you delete individual old backups or wipe all backups at once.
- Persistent Settings: Remembers your custom backup folder path across runs using a small `ollama_cleaner.cfg` file.
- Model Safe: Only targets chat history files. Your installed AI models are never touched.

## Menu Items Explained

### [1] Backup files first, then delete (No restart)
Stops Ollama, saves a timestamped copy of your current chat history to your backup folder, and deletes the active chat files. Leaves Ollama closed when finished.

### [2] Delete immediately (no backup)
Stops Ollama, permanently deletes your active chat history without making a backup, and immediately restarts Ollama.

### [3] Restart Ollama only
Starts the Ollama Desktop app. If the desktop app is not found, it falls back to running `ollama serve`.

### [4] Set backup folder
Prompts you to enter a custom folder path where backups will be stored (defaults to your Desktop). Saves your choice to `ollama_cleaner.cfg` so it stays set next time you open the script.

### [5] Backup files only (No delete, no restart)
Stops Ollama and saves a timestamped copy of your chat history without deleting your active chats. Leaves Ollama closed when finished.

### [6] Restore from backup
Scans your backup folder and lists all saved backups with numbers (1, 2, 3, etc.). Enter a number to stop Ollama, clear current active chats, copy the backup files back into place, and restart Ollama.

### [7] Delete old backups
Scans your backup folder and lists all saved backups with numbers. Enter a number to delete a single backup folder, or type `A` (and confirm with `Y`) to delete every backup folder at once.

### [8] Exit
Closes the script window.

## Files Managed

Ollama Desktop Chat Databases:
- `%LOCALAPPDATA%\Ollama\db.sqlite` (plus `-wal` and `-shm` files)
- `%APPDATA%\Ollama\db.sqlite` (plus `-wal` and `-shm` files)

Ollama CLI History:
- `%USERPROFILE%\.ollama\history`

Script Configuration:
- `ollama_cleaner.cfg` (created automatically in the same folder as the `.bat` file after setting a custom backup path)

## How to Use

1. Save the batch script as `ollama_history_cleaner.bat`.
2. Double-click `ollama_history_cleaner.bat` to launch the menu.
3. Press a number key (`1` through `8`) to run an option.
