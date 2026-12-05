& usbipd detach --busid 7-2 2>&1 | Out-Null
Start-Sleep 2
wsl -d Debian13 -e true | Out-Null
& usbipd attach --wsl Debian13 --busid 7-2 2>&1 | Out-Null
Start-Sleep 2
& usbipd list 2>&1 | Select-String "7-2|9-2"
