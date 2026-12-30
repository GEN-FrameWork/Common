@echo off
setlocal EnableExtensions

rem -----------------------------------------------------------------------------
rem GEN Framework - microcontroler library installer for Windows
rem
rem Usage:
rem   microcontroler.bat INSTALL|UPDATE|CHECK STM32|ESP32|STM32_F0 <absolute_path>
rem
rem Installs the selected libraries into:
rem   ThirdPartyLibraries\STM32\STM32Cube*
rem   ThirdPartyLibraries\esp-idf
rem
rem The package list is shared with microcontroler.bash through microcontroler.cfg.
rem The work is done by microcontroler.py.
rem -----------------------------------------------------------------------------

set "SCRIPT_DIR=%~dp0"

where python >nul 2>&1
if errorlevel 1 (
  echo [GEN MCU] ERROR: Python is required.
  exit /b 1
)

python "%SCRIPT_DIR%microcontroler.py" %*
exit /b %ERRORLEVEL%
