@echo off
:: Run disable script elevated with a one-shot ExecutionPolicy Bypass (no permanent policy change).
net session >nul 2>&1
if %errorlevel% neq 0 (
  echo Requesting Administrator privileges...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0camera_wsl_disable.ps1" %*
pause
