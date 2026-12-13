# Makes the macOS Tahoe installer USB for the Alienware 16 Aurora (AC16250) on Windows.
#
# Before running: format a USB stick (16 GB or more) as FAT32 (see README, "Step 2").
# Run from the repo folder in PowerShell:
#     powershell -ExecutionPolicy Bypass -File scripts\make-usb-windows.ps1
#
# It copies the OpenCore EFI to the stick, gives it a new Mac identity, downloads macOS Tahoe recovery from Apple
# (about 1 GB) and copies this repo to the stick for the steps after installing. Nothing on the stick is erased.

param([string]$Drive)
$ErrorActionPreference = "Stop"
$Repo = Split-Path -Parent $PSScriptRoot

# Python 3 runs OpenCore's macserial wrapper and Apple's recovery download (macrecovery.py)
$Py = $null
foreach ($c in @("py", "python", "python3")) {
    try { & $c -c "import sys; assert sys.version_info >= (3, 6)" 2>$null; if ($LASTEXITCODE -eq 0) { $Py = $c; break } } catch {}
}
if (-not $Py) { Write-Host "Python 3 is needed. Install it from https://www.python.org/downloads/ (tick 'Add python.exe to PATH') and run this again." -ForegroundColor Red; exit 1 }

if (-not $Drive) {
    Write-Host "USB drives:"
    Get-Volume | Where-Object { $_.DriveType -eq "Removable" -and $_.DriveLetter } |
        Format-Table DriveLetter, FileSystemLabel, FileSystem, @{n="Size(GB)";e={[math]::Round($_.Size/1GB,1)}} -AutoSize
    $Drive = Read-Host "Type the drive letter of the USB stick (for example E)"
}
$Drive = $Drive.TrimEnd(":").ToUpper()
$Vol = Get-Volume -DriveLetter $Drive
if ($Vol.FileSystem -ne "FAT32") { Write-Host "$($Drive): is $($Vol.FileSystem), not FAT32. Format it as FAT32 first (README, Step 2)." -ForegroundColor Red; exit 1 }
$Usb = "$($Drive):\"

if (Test-Path "$Usb\EFI") {
    $a = Read-Host "$($Drive):\EFI already exists. Replace it? (y/n)"
    if ($a -ne "y") { exit 1 }
    Remove-Item -Recurse -Force "$Usb\EFI"
}
Write-Host "1/4 Copying OpenCore EFI..."
Copy-Item -Recurse "$Repo\EFI" "$Usb\EFI"

Write-Host "2/4 Creating this laptop's Mac identity (serial number)..."
& $Py "$Repo\scripts\generate_smbios.py" "$Usb\EFI\OC\config.plist"
if ($LASTEXITCODE -ne 0) { throw "generate_smbios.py failed" }

Write-Host "3/4 Downloading macOS Tahoe recovery from Apple (about 1 GB)..."
& $Py "$Repo\tools\macrecovery\macrecovery.py" -b Mac-CFF7D910A743CAAF -m 00000000000000000 -os latest -o "$Usb\com.apple.recovery.boot" download
if ($LASTEXITCODE -ne 0) { throw "recovery download failed - check the internet connection and run again" }

Write-Host "4/4 Copying this repo to the stick (needed after installing)..."
if (Test-Path "$Usb\AC16250-macOS") { Remove-Item -Recurse -Force "$Usb\AC16250-macOS" }
New-Item -ItemType Directory "$Usb\AC16250-macOS" | Out-Null
Get-ChildItem -Force $Repo | Where-Object { $_.Name -ne ".git" } | ForEach-Object { Copy-Item -Recurse $_.FullName "$Usb\AC16250-macOS\" }

Write-Host ""
Write-Host "Done. The USB stick is ready. Next: README, Step 3 (BIOS settings) and Step 4 (boot and install)." -ForegroundColor Green
