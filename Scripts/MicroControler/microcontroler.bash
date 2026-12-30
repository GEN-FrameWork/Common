#!/usr/bin/env bash
set -euo pipefail

# GEN Framework - microcontroler library installer for Linux / WSL
# Usage:
#   microcontroler.bash INSTALL|UPDATE|CHECK STM32|ESP32|STM32_F0 <absolute_path>
# Installs the selected packages into:
#   ThirdPartyLibraries/STM32/STM32Cube*
#   ThirdPartyLibraries/esp-idf
# The package list is shared with microcontroler.bat through microcontroler.cfg.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if command -v python3 >/dev/null 2>&1; then
  PYTHON_BIN=python3
elif command -v python >/dev/null 2>&1; then
  PYTHON_BIN=python
else
  echo "[GEN MCU] ERROR: Python is required." >&2
  exit 1
fi

exec "$PYTHON_BIN" "$SCRIPT_DIR/microcontroler.py" "$@"
