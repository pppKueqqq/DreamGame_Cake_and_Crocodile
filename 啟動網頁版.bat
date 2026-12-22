@echo off
REM Cake and Crocodile - start the local web server (127.0.0.1 only)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\serve.ps1" %*
pause
