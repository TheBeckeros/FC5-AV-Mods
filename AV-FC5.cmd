@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"
if errorlevel 1 (
  echo Priprava se nezdarila. Zkontroluj chybu vyse.
  pause
  exit /b 1
)
