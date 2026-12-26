@echo off
cd /d "%~dp0"
node make-upload.mjs || (pause & exit /b 1)
start "" explorer "%~dp0upload"
pause
