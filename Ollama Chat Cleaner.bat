@echo off
setlocal EnableDelayedExpansion
set "CONFIG_FILE=%~dp0ollama_cleaner.cfg"
set "BASE_BACKUP_DIR=%USERPROFILE%\Desktop"
if exist "%CONFIG_FILE%" set /p "BASE_BACKUP_DIR="<"%CONFIG_FILE%"
set "LAST_BACKUP="

:MENU
cls
echo ============================================
echo   Ollama Chat History Cleaner
echo ============================================
echo [1] Backup files first, then delete (No restart)
echo [2] Delete immediately (no backup)
echo [3] Restart Ollama only
echo [4] Set backup folder (Current: %BASE_BACKUP_DIR%)
echo [5] Backup files only (No delete, no restart)
echo [6] Restore from backup
echo [7] Delete old backups
echo [8] Exit
echo ============================================
if defined LAST_BACKUP (
    echo Last backup saved to: %LAST_BACKUP%
    echo ============================================
)
choice /C 12345678 /N /M "Select an option (1-8): "

if errorlevel 8 goto :EOF
if errorlevel 7 goto :DELETE_BACKUPS
if errorlevel 6 goto :RESTORE_BACKUP
if errorlevel 5 goto :BACKUP_ONLY
if errorlevel 4 goto :SET_DIR
if errorlevel 3 goto :RESTART
if errorlevel 2 goto :STOP_DELETE
if errorlevel 1 goto :STOP_BACKUP

:SET_DIR
echo.
set "NEW_DIR="
set /p "NEW_DIR=Enter full backup folder path (or press Enter to keep current): "
if defined NEW_DIR (
    set "NEW_DIR=%NEW_DIR:"=%"
)
if defined NEW_DIR (
    set "BASE_BACKUP_DIR=%NEW_DIR%"
    >"%CONFIG_FILE%" echo(!BASE_BACKUP_DIR!
)
goto :MENU

:RESTORE_BACKUP
for /f "delims==" %%V in ('set BKP_ 2^>nul') do set "%%V="

echo.
echo Searching for backups in: %BASE_BACKUP_DIR%
echo ============================================
set "COUNT=0"
for /f "delims=" %%D in ('dir /b /ad /o-n "%BASE_BACKUP_DIR%\Ollama_Backup_*" 2^>nul') do (
    set /a COUNT+=1
    set "BKP_!COUNT!=%BASE_BACKUP_DIR%\%%D"
    echo [!COUNT!] %%D
)

if !COUNT! equ 0 (
    echo No backups found in %BASE_BACKUP_DIR%.
    echo ============================================
    timeout /t 2 /nobreak >nul
    goto :MENU
)

echo ============================================
set "RESTORE_CHOICE="
set /p "RESTORE_CHOICE=Select backup number (1-!COUNT!), or press Enter to cancel: "
if not defined RESTORE_CHOICE goto :MENU

if not defined BKP_%RESTORE_CHOICE% (
    echo Invalid selection.
    timeout /t 2 /nobreak >nul
    goto :MENU
)

set "RESTORE_DIR=!BKP_%RESTORE_CHOICE%!"

if not exist "%RESTORE_DIR%" (
    echo Folder not found.
    timeout /t 2 /nobreak >nul
    goto :MENU
)

call :STOP_OLLAMA
call :DELETE_FILES

echo Restoring files from %RESTORE_DIR%...
if exist "%LOCALAPPDATA%\Ollama" (
    copy /Y "%RESTORE_DIR%\db.sqlite*" "%LOCALAPPDATA%\Ollama\" >nul 2>&1
)
if exist "%APPDATA%\Ollama" (
    copy /Y "%RESTORE_DIR%\db.sqlite*" "%APPDATA%\Ollama\" >nul 2>&1
)
if exist "%RESTORE_DIR%\history" (
    if not exist "%USERPROFILE%\.ollama" mkdir "%USERPROFILE%\.ollama" >nul 2>&1
    copy /Y "%RESTORE_DIR%\history" "%USERPROFILE%\.ollama\" >nul 2>&1
)

echo.
echo Restore complete.
goto :RESTART

:DELETE_BACKUPS
for /f "delims==" %%V in ('set BKP_ 2^>nul') do set "%%V="

echo.
echo Backups in: %BASE_BACKUP_DIR%
echo ============================================
set "COUNT=0"
for /f "delims=" %%D in ('dir /b /ad /o-n "%BASE_BACKUP_DIR%\Ollama_Backup_*" 2^>nul') do (
    set /a COUNT+=1
    set "BKP_!COUNT!=%BASE_BACKUP_DIR%\%%D"
    echo [!COUNT!] %%D
)

if !COUNT! equ 0 (
    echo No backups found in %BASE_BACKUP_DIR%.
    echo ============================================
    timeout /t 2 /nobreak >nul
    goto :MENU
)

echo [A] Delete ALL backups
echo ============================================
set "DEL_CHOICE="
set /p "DEL_CHOICE=Select backup number (1-!COUNT!), A for all, or Enter to cancel: "
if not defined DEL_CHOICE goto :MENU

if /i "%DEL_CHOICE%"=="A" (
    choice /C YN /N /M "Delete ALL !COUNT! backups? (Y/N): "
    if errorlevel 2 goto :MENU
    for /L %%I in (1,1,!COUNT!) do (
        rd /s /q "!BKP_%%I!" >nul 2>&1
    )
    set "LAST_BACKUP="
    echo All backups deleted.
    timeout /t 2 /nobreak >nul
    goto :MENU
)

if not defined BKP_%DEL_CHOICE% (
    echo Invalid selection.
    timeout /t 2 /nobreak >nul
    goto :MENU
)

set "DEL_DIR=!BKP_%DEL_CHOICE%!"
rd /s /q "%DEL_DIR%" >nul 2>&1
if /i "%LAST_BACKUP%"=="%DEL_DIR%" set "LAST_BACKUP="
echo Backup deleted.
timeout /t 2 /nobreak >nul
goto :MENU

:BACKUP_ONLY
call :STOP_OLLAMA
call :CREATE_BACKUP
echo.
echo Done.
goto :MENU

:STOP_BACKUP
call :STOP_OLLAMA
call :CREATE_BACKUP
call :DELETE_FILES
echo.
echo Done.
goto :MENU

:CREATE_BACKUP
set "D=%DATE:~-4%-%DATE:~4,2%-%DATE:~7,2%"
set "T=%TIME: =0%"
set "TIMESTAMP=%D%_%T:~0,2%-%T:~3,2%-%T:~6,2%"
set "BACKUP_DIR=%BASE_BACKUP_DIR%\Ollama_Backup_%TIMESTAMP%"
mkdir "%BACKUP_DIR%" >nul 2>&1

copy /Y "%LOCALAPPDATA%\Ollama\db.sqlite*" "%BACKUP_DIR%\" >nul 2>&1
copy /Y "%APPDATA%\Ollama\db.sqlite*" "%BACKUP_DIR%\" >nul 2>&1
copy /Y "%USERPROFILE%\.ollama\history" "%BACKUP_DIR%\" >nul 2>&1

set "LAST_BACKUP=%BACKUP_DIR%"
echo.
echo Backup saved to:
echo %BACKUP_DIR%
echo.
exit /b

:STOP_DELETE
call :STOP_OLLAMA
call :DELETE_FILES

:RESTART
echo Restarting Ollama...
if exist "%LOCALAPPDATA%\Programs\Ollama\ollama app.exe" (
    start "" "%LOCALAPPDATA%\Programs\Ollama\ollama app.exe"
) else (
    start "" ollama serve
)

echo.
echo Done.
goto :MENU

:DELETE_FILES
echo Deleting Ollama Desktop chat database files...
del /F /Q "%LOCALAPPDATA%\Ollama\db.sqlite" >nul 2>&1
del /F /Q "%LOCALAPPDATA%\Ollama\db.sqlite-wal" >nul 2>&1
del /F /Q "%LOCALAPPDATA%\Ollama\db.sqlite-shm" >nul 2>&1

del /F /Q "%APPDATA%\Ollama\db.sqlite" >nul 2>&1
del /F /Q "%APPDATA%\Ollama\db.sqlite-wal" >nul 2>&1
del /F /Q "%APPDATA%\Ollama\db.sqlite-shm" >nul 2>&1

echo Deleting Ollama CLI history...
del /F /Q "%USERPROFILE%\.ollama\history" >nul 2>&1
exit /b

:STOP_OLLAMA
echo Stopping Ollama...
taskkill /F /IM "ollama.exe" /T >nul 2>&1
taskkill /F /IM "ollama app.exe" /T >nul 2>&1
timeout /t 2 /nobreak >nul
exit /b
