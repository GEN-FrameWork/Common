#Requires -RunAsAdministrator
<#
.SYNOPSIS
  Detach a USB camera from WSL and return it to Windows.

.PARAMETER BusId
  usbipd BUSID. If omitted, detaches all devices currently Attached to WSL
  that look like cameras; with -AllAttached detaches every Attached device.

.PARAMETER Unbind
  Also unbind (stop sharing). Default is detach only so re-enable is faster.

.PARAMETER AllAttached
  Detach every Attached device (not only camera-like names).
#>
param(
  [string]$BusId = "",
  [switch]$Unbind,
  [switch]$AllAttached
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command usbipd -ErrorAction SilentlyContinue)) {
  throw "usbipd not found. Install with: winget install --exact --id dorssel.usbipd-win"
}

function Get-AttachedBusIds {
  $lines = & usbipd list 2>&1 | Out-String
  $ids = @()
  foreach ($line in ($lines -split "`r?`n")) {
    # Capture groups immediately: a later -match overwrites $Matches.
    if ($line -match '^\s*(\d+-\d+)\s+\S+\s+(.+?)\s+(Attached)\s*$') {
      $bus  = $Matches[1]
      $name = $Matches[2].Trim()
      if ($AllAttached -or $name -match '(?i)camera|webcam|c920|uvc') {
        $ids += $bus
      }
    }
  }
  return $ids | Select-Object -Unique
}

$targets = @()
if ($BusId) {
  $targets = @($BusId)
}
else {
  $targets = @(Get-AttachedBusIds)
  if ($targets.Count -eq 0) {
    Write-Host "No Attached camera found. Current list:"
    usbipd list
    return
  }
}

foreach ($id in $targets) {
  Write-Host "Detaching $id from WSL ..."
  & usbipd detach --busid $id
  if ($Unbind) {
    Write-Host "Unbinding $id ..."
    & usbipd unbind --busid $id
  }
}

Write-Host ""
usbipd list
Write-Host ""
Write-Host "Camera returned to Windows (usable by Windows apps / UI_CameraMonitor Win32)."
if (-not $Unbind) {
  Write-Host "Still Shared: next enable only needs attach (or re-run camera_wsl_enable.ps1)."
}
