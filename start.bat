@echo off
cd /d "%~dp0"
call get-splat.bat || exit /b 1
start "" http://localhost:8081/
node serve.mjs
