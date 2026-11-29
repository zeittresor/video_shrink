@echo off
setlocal
cd /d "%~dp0"
title Video Shrink for WhatsApp - Setup v1.0.2
call "%~dp0Build.cmd"
if errorlevel 1 goto failed
color 0B
echo [STEP] Checking FFmpeg and FFprobe...
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-FFmpeg.ps1"
if errorlevel 1 goto failed
color 0A
echo [OK] Setup complete. Starting the app in 10 seconds.
echo Press any key to start immediately, or Ctrl+C to cancel.
timeout /t 10 >nul
start "" "%~dp0VideoShrink.exe"
exit /b 0
:failed
color 0C
echo [ERROR] Setup did not complete. See the messages above.
pause
exit /b 1
