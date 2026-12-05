#Requires -RunAsAdministrator
<#
.SYNOPSIS
  Share a Windows USB camera with WSL (Debian13 by default) via usbipd-win.

.DESCRIPTION
  Temporary mechanism for WSL camera tests. While attached, Windows apps lose
  the camera. Use camera_wsl_disable.ps1 to return it to Windows.

.PARAMETER BusId
  usbipd BUSID (e.g. 9-2). If omitted, lists cameras and uses -Interactive.

.PARAMETER Distribution
  WSL distro name (default: Debian13).

.PARAMETER Interactive
  Prompt to pick a camera when BusId is not set.
#>
param(
  [string]$BusId = "",
  [string]$Distribution = "Debian13",
  [switch]$Interactive
)

$ErrorActionPreference = "Stop"

function Get-Usbipd {
  $cmd = Get-Command usbipd -ErrorAction SilentlyContinue
  if (-not $cmd) {
    throw "usbipd not found. Install with: winget install --exact --id dorssel.usbipd-win"
  }
  return $cmd.Source
}

function Get-CameraCandidates {
  $lines = & usbipd list 2>&1 | Out-String
  $cams = @()
  foreach ($line in ($lines -split "`r?`n")) {
    # Capture groups immediately: a later -match overwrites $Matches.
    if ($line -match '^\s*(\d+-\d+)\s+(\S+)\s+(.+?)\s+(Not shared|Shared|Attached)\s*$') {
      $bus  = $Matches[1]
      $vid  = $Matches[2]
      $name = $Matches[3].Trim()
      $st   = $Matches[4]
      if ($name -match '(?i)camera|webcam|c920|uvc') {
        $cams += [pscustomobject]@{
          BusId  = $bus
          VidPid = $vid
          Name   = $name
          State  = $st
        }
      }
    }
  }
  return $cams
}

Get-Usbipd | Out-Null

# Ensure WSL is running
wsl -d $Distribution -e true | Out-Null

if (-not $BusId) {
  $cams = @(Get-CameraCandidates)
  if ($cams.Count -eq 0) {
    Write-Host "No camera-like USB devices found. Full list:"
    usbipd list
    throw "Pass -BusId explicitly (from 'usbipd list')."
  }
  if ($cams.Count -eq 1 -and -not $Interactive) {
    $BusId = $cams[0].BusId
    Write-Host "Auto-selected camera: $($cams[0].BusId)  $($cams[0].Name)"
  }
  else {
    Write-Host "Cameras:"
    for ($i = 0; $i -lt $cams.Count; $i++) {
      Write-Host ("  [{0}] {1}  {2}  ({3})" -f $i, $cams[$i].BusId, $cams[$i].Name, $cams[$i].State)
    }
    $idx = Read-Host "Select index"
    $BusId = $cams[[int]$idx].BusId
  }
}

if ([string]::IsNullOrWhiteSpace($BusId)) {
  throw "Empty BUSID. Pass -BusId explicitly (from 'usbipd list'), e.g. -BusId 9-2"
}

Write-Host "Binding $BusId ..."
& usbipd bind --busid $BusId
if ($LASTEXITCODE -ne 0) { throw "usbipd bind failed (exit $LASTEXITCODE)" }

# usbipd-win 5.x: distribution is an optional argument to --wsl (not --distribution)
Write-Host "Attaching $BusId to WSL ($Distribution) ..."
& usbipd attach --wsl $Distribution --busid $BusId
if ($LASTEXITCODE -ne 0) { throw "usbipd attach failed (exit $LASTEXITCODE)" }

Start-Sleep -Seconds 1
Write-Host ""
Write-Host "Windows side:"
usbipd list
Write-Host ""
Write-Host "WSL devices:"
wsl -d $Distribution -u root -- bash -lc 'modprobe uvcvideo 2>/dev/null; lsusb; echo ---; ls -l /dev/video* 2>/dev/null || echo "no /dev/video*"; echo ---; v4l2-ctl --list-devices 2>/dev/null || true'

Write-Host ""
Write-Host "Camera is now owned by WSL. Windows apps cannot use it until you run camera_wsl_disable.ps1."
