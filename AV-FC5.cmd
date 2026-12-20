@echo off
setlocal
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0launcher.ps1"
if errorlevel 1 (
  echo Priprava se nezdarila. Zkontroluj chybu vyse.
  pause
  exit /b 1
)
