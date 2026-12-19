@echo off
rem Double-click to turn new Echo Log rides (in .\inbox) into JSON + PDF reports.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make-reports.ps1" %*
pause
