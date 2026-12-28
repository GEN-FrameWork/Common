<#
.SYNOPSIS
  Activa el cable MPSSE para GEN, en Windows o en WSL, para I2C o SPI.

.DESCRIPTION
  Se ejecuta desde PowerShell en Windows.

  WINDOWS deja el cable en Windows y comprueba que el driver sea WinUSB.
  Si el cable esta en el driver FTDI, instala WinUSB con wdi-simple.

  LINUX comparte el cable con usbipd y lo adjunta a la distribucion WSL.
  GEN en Linux abre /dev/bus/usb, no WinUSB y no /dev/ttyUSB.

  I2C y SPI usan el mismo cable. El parametro de protocolo solo elige el
  cableado que el script muestra al terminar. Un cable no puede estar en
  I2C y SPI a la vez.

.PARAMETER Platform
  WINDOWS o LINUX.

.PARAMETER Protocol
  I2C o SPI.

.PARAMETER Distribution
  Distribucion WSL. Por defecto Debian13.

.PARAMETER BusId
  BUSID de usbipd, por ejemplo 7-3. Si se omite, se busca el FT232H.

.PARAMETER Serial
  Numero de serie USB. Si se omite, vale cualquier C232HM / FT232H conectado,
  siempre que haya uno solo.

.EXAMPLE
  .\mpsse_enable.ps1 WINDOWS SPI

.EXAMPLE
  .\mpsse_enable.ps1 LINUX I2C

.EXAMPLE
  .\mpsse_enable.ps1 -Platform LINUX -Protocol SPI -Distribution Debian13 -BusId 7-3
#>
param(
  [Parameter(Mandatory = $true, Position = 0)]
  [ValidateSet('WINDOWS', 'LINUX')]
  [string]$Platform,

  [Parameter(Mandatory = $true, Position = 1)]
  [ValidateSet('I2C', 'SPI')]
  [string]$Protocol,

  [string]$Distribution = 'Debian13',
  [string]$BusId = '',
  [string]$Serial = ''
)

$ErrorActionPreference = 'Stop'

$script:VendorId = '0403'
$script:ProductId = '6014'
$script:WdiSimple = 'C:\Program Files (x86)\Raspberry Pi\redist\wdi-simple.exe'

function Stop-Script([string]$Message) {
  Write-Host $Message
  exit 1
}

function Test-Administrator {
  $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
  $principal = New-Object Security.Principal.WindowsPrincipal($identity)
  return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-UsbipdPath {
  $cmd = Get-Command usbipd -ErrorAction SilentlyContinue
  if (-not $cmd) {
    Stop-Script 'No esta usbipd. Instalalo con: winget install --exact --id dorssel.usbipd-win'
  }
  return $cmd.Source
}

function Get-MpsseCandidates {
  $lines = & usbipd list 2>&1 | Out-String
  $devices = @()

  foreach ($line in ($lines -split "`r?`n")) {
    if ($line -match '^\s*(\d+-\d+)\s+([0-9A-Fa-f]{4}):([0-9A-Fa-f]{4})\s+(.+?)\s+(Not shared|Shared|Attached)\s*$') {
      $bus = $Matches[1]
      $vid = $Matches[2].ToLowerInvariant()
      $product = $Matches[3].ToLowerInvariant()
      $name = $Matches[4].Trim()
      $state = $Matches[5]

      if (($vid -eq $script:VendorId -and $product -eq $script:ProductId) -or ($name -match 'C232HM|FT232H')) {
        $devices += [pscustomobject]@{
          BusId = $bus
          VidPid = "$vid`:$product"
          Name = $name
          State = $state
        }
      }
    }
  }

  return $devices
}

function Get-SelectedDevice {
  $devices = @(Get-MpsseCandidates)

  if ($BusId) {
    $selected = @($devices | Where-Object { $_.BusId -eq $BusId })
    if ($selected.Count -eq 0) {
      Write-Host 'Dispositivos MPSSE vistos por usbipd:'
      if ($devices.Count -eq 0) { Write-Host '  ninguno' }
      foreach ($device in $devices) {
        Write-Host ("  {0}  {1}  {2}  {3}" -f $device.BusId, $device.VidPid, $device.Name, $device.State)
      }
      Stop-Script "No hay un cable MPSSE en el BUSID $BusId. Conectalo y vuelve a mirar usbipd list."
    }
    return $selected[0]
  }

  if ($devices.Count -eq 0) {
    Stop-Script 'No hay ningun C232HM / FT232H conectado. Enchufa el cable y repite el comando.'
  }

  if ($devices.Count -gt 1) {
    Write-Host 'Hay mas de un cable MPSSE. Indica -BusId:'
    foreach ($device in $devices) {
      Write-Host ("  {0}  {1}  {2}  {3}" -f $device.BusId, $device.VidPid, $device.Name, $device.State)
    }
    Stop-Script 'Falta -BusId.'
  }

  return $devices[0]
}

function Get-WindowsCable {
  $devices = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {
    $_.InstanceId -match "VID_$($script:VendorId)&PID_$($script:ProductId)"
  })

  if ($Serial) {
    $devices = @($devices | Where-Object { $_.InstanceId -match [regex]::Escape($Serial) })
  }

  $usbDevices = @($devices | Where-Object { $_.InstanceId -match '^USB\\' })
  if ($usbDevices.Count -gt 0) { return $usbDevices }
  return $devices
}

function Get-DeviceService($device) {
  if ($device.Service) { return [string]$device.Service }

  $property = Get-PnpDeviceProperty -InstanceId $device.InstanceId -KeyName 'DEVPKEY_Device_Service' -ErrorAction SilentlyContinue
  if ($property) { return [string]$property.Data }
  return ''
}

function Wait-WindowsCable {
  for ($i = 0; $i -lt 15; $i++) {
    $cables = @(Get-WindowsCable)
    if ($cables.Count -gt 0) { return $cables }
    Start-Sleep -Seconds 1
  }
  return @()
}

function Install-WinUsb {
  if (-not (Test-Path $script:WdiSimple)) {
    Stop-Script "El cable no esta en WinUSB y no encuentro wdi-simple en $($script:WdiSimple)."
  }

  $folder = Join-Path $env:TEMP 'gen-mpsse-winusb'
  New-Item -ItemType Directory -Force -Path $folder | Out-Null

  Write-Host 'Instalando WinUSB solo para VID 0403 PID 6014...'
  & $script:WdiSimple -v 0x0403 -p 0x6014 -t 0 -n 'C232HM-EDHSL-0' -f 'c232hm_winusb.inf' -d $folder -l 0 -o 30000 -s
  if ($LASTEXITCODE -ne 0) {
    Stop-Script "wdi-simple fallo con codigo $LASTEXITCODE."
  }
}

function Show-Wiring {
  Write-Host ''
  Write-Host "Protocolo: $Protocol"
  Write-Host 'Las senales del cable son 3,3 V. El rojo etiquetado 5,0 V es solo alimentacion.'
  Write-Host 'Nombre local GEN: C232HM-EDHSL-0'
  Write-Host ''

  if ($Protocol -eq 'I2C') {
    Write-Host 'Cableado I2C:'
    Write-Host '  Naranja  SCL'
    Write-Host '  Amarillo y verde unidos  SDA'
    Write-Host '  Negro    GND'
    Write-Host '  Pull-ups de SDA y SCL a la alimentacion del sensor.'
  }
  else {
    Write-Host 'Cableado SPI:'
    Write-Host '  Naranja  SCK'
    Write-Host '  Amarillo MOSI'
    Write-Host '  Verde    MISO'
    Write-Host '  Marron   CS'
    Write-Host '  Negro    GND'
    Write-Host '  No unas amarillo y verde.'
    Write-Host '  En el SSD1331: gris D/C en ADBUS4 y morado RES en ADBUS5.'
  }
}

function Start-ElevatedCopy {
  $scriptPath = $PSCommandPath
  $argumentList = @(
    '-NoProfile',
    '-ExecutionPolicy', 'Bypass',
    '-File', $scriptPath,
    '-Platform', $Platform,
    '-Protocol', $Protocol,
    '-Distribution', $Distribution
  )
  if ($BusId) { $argumentList += @('-BusId', $BusId) }
  if ($Serial) { $argumentList += @('-Serial', $Serial) }

  Write-Host 'Hace falta administrador. Se abre una ventana elevada.'
  $process = Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList $argumentList -Wait -PassThru
  exit $process.ExitCode
}

Get-UsbipdPath | Out-Null

$device = Get-SelectedDevice
Write-Host ("Cable: {0}  {1}  {2}  {3}" -f $device.BusId, $device.VidPid, $device.Name, $device.State)

$needsAdmin = $false
if ($Platform -eq 'LINUX' -and $device.State -ne 'Attached') { $needsAdmin = $true }
if ($Platform -eq 'WINDOWS' -and $device.State -eq 'Attached') { $needsAdmin = $true }

if ($Platform -eq 'WINDOWS' -and $device.State -ne 'Attached') {
  $cables = @(Get-WindowsCable)
  $winusbReady = $false
  foreach ($cable in $cables) {
    if ((Get-DeviceService $cable) -eq 'WinUSB') { $winusbReady = $true }
  }
  if (-not $winusbReady) { $needsAdmin = $true }
}

if ($needsAdmin -and -not (Test-Administrator)) {
  Start-ElevatedCopy
}

if ($Platform -eq 'WINDOWS') {
  if ($device.State -eq 'Attached') {
    Write-Host "Devolviendo $($device.BusId) a Windows..."
    & usbipd detach --busid $device.BusId
    if ($LASTEXITCODE -ne 0) { Stop-Script "usbipd detach fallo con codigo $LASTEXITCODE." }
  }

  $cables = @(Wait-WindowsCable)
  if ($cables.Count -eq 0) {
    Stop-Script 'Windows no ve el cable despues de recuperarlo. Comprueba que sigue enchufado.'
  }
  if ($cables.Count -gt 1) {
    Stop-Script 'Windows ve mas de un FT232H. Deja conectado solo el cable de la prueba, o pasa -Serial.'
  }

  $cable = $cables[0]
  $service = Get-DeviceService $cable
  Write-Host ("Windows: {0}  servicio {1}" -f $cable.InstanceId, $service)

  if ($service -ne 'WinUSB') {
    Install-WinUsb
    Start-Sleep -Seconds 2
    $cables = @(Wait-WindowsCable)
    if ($cables.Count -ne 1) { Stop-Script 'Despues de instalar WinUSB no queda un unico cable visible.' }
    $cable = $cables[0]
    $service = Get-DeviceService $cable
    Write-Host ("Windows: {0}  servicio {1}" -f $cable.InstanceId, $service)
  }

  if ($service -ne 'WinUSB') {
    Stop-Script 'El cable sigue sin WinUSB. GEN no puede abrir MPSSE en Windows.'
  }

  $comPorts = @(Get-PnpDevice -PresentOnly -Class Ports -ErrorAction SilentlyContinue | Where-Object {
    $_.InstanceId -match "VID_$($script:VendorId)\+PID_$($script:ProductId)"
  })
  if ($comPorts.Count -gt 0) {
    Stop-Script 'El cable sigue mostrando un puerto COM. WinUSB no esta activo.'
  }

  Write-Host ''
  Write-Host 'MPSSE listo en Windows.'
  Show-Wiring
  exit 0
}

Write-Host "Arrancando WSL $Distribution..."
& wsl -d $Distribution -e true
if ($LASTEXITCODE -ne 0) { Stop-Script "No se pudo arrancar la distribucion $Distribution." }

$device = Get-SelectedDevice

if ($device.State -eq 'Not shared') {
  Write-Host "Compartiendo $($device.BusId)..."
  & usbipd bind --busid $device.BusId
  if ($LASTEXITCODE -ne 0) { Stop-Script "usbipd bind fallo con codigo $LASTEXITCODE." }
}

$device = Get-SelectedDevice
if ($device.State -ne 'Attached') {
  Write-Host "Adjuntando $($device.BusId) a WSL $Distribution..."
  & usbipd attach --wsl $Distribution --busid $device.BusId
  if ($LASTEXITCODE -ne 0) { Stop-Script "usbipd attach fallo con codigo $LASTEXITCODE." }
}

Start-Sleep -Seconds 1

Write-Host ''
Write-Host 'Windows:'
usbipd list | Select-String -Pattern "$($script:VendorId):$($script:ProductId)|C232HM|BUSID"

Write-Host ''
Write-Host "WSL ${Distribution}:"
$wslCheck = & wsl -d $Distribution -u root -- bash -lc 'lsusb; echo ---; ls -l /dev/bus/usb/*/* 2>/dev/null || true'
$wslCheck | ForEach-Object { Write-Host $_ }

if (($wslCheck | Out-String) -notmatch '0403:6014') {
  Stop-Script 'WSL no ve el FT232H despues del attach.'
}

Write-Host ''
Write-Host 'MPSSE listo en WSL. GEN abre /dev/bus/usb, no /dev/ttyUSB.'
Write-Host 'Mientras el cable siga adjunto, Windows no puede usarlo.'
Write-Host "Para devolverlo: usbipd detach --busid $($device.BusId)"
Show-Wiring
exit 0
