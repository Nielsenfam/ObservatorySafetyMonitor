@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\ObservatoryScripts\ObservatoryCloseRoof.ps1"
exit /b %ERRORLEVEL%